# Clean up any stale state from an unclean shutdown
ip -n "$NETNS_NAME" link delete "$WG_INTERFACE" 2>/dev/null || true
ip link delete "$WG_INTERFACE" 2>/dev/null || true
ip netns delete "$NETNS_NAME" 2>/dev/null || true

# Refresh Mullvad WireGuard relay list, falling back to cached copy if unreachable
tmp_relays=$(mktemp "${RELAYS_CACHE}.XXXXXX")
if curl -fsS --max-time 15 https://api.mullvad.net/www/relays/wireguard/ -o "$tmp_relays" &&
    jq -e 'type == "array" and length > 0' "$tmp_relays" >/dev/null; then
    mv -f "$tmp_relays" "$RELAYS_CACHE"
else
    rm -f "$tmp_relays"
    if [ ! -s "$RELAYS_CACHE" ]; then
        echo "Failed to fetch Mullvad relays and no cached relay list exists" >&2
        exit 1
    fi
    echo "Warning: using cached Mullvad relay list" >&2
fi

relay=$(jq -r --arg city "$RELAY_CITY" '
    .[] | select(.active and .city_name == $city)
    | "\(.hostname) \(.pubkey) \(.ipv4_addr_in):51820"
' "$RELAYS_CACHE" | shuf -n 1)

if [ -z "$relay" ]; then
    echo "No active Mullvad WireGuard relays found for $RELAY_CITY" >&2
    exit 1
fi

read -r peer_host peer_pubkey peer_endpoint <<<"$relay"
echo "Selected Mullvad relay: $peer_host ($peer_endpoint)"

ip netns add "$NETNS_NAME"
ip -n "$NETNS_NAME" link set lo up
ip netns exec "$NETNS_NAME" sysctl -q -w net.ipv6.conf.all.disable_ipv6=1

# Create WireGuard interface in the host netns so its outer UDP socket
# routes via the host, then move it into the isolated namespace.
ip link add "$WG_INTERFACE" type wireguard
ip link set "$WG_INTERFACE" netns "$NETNS_NAME"

ip -n "$NETNS_NAME" addr add "$WG_ADDRESS" dev "$WG_INTERFACE"
ip netns exec "$NETNS_NAME" wg set "$WG_INTERFACE" \
    private-key "$CREDENTIALS_DIRECTORY/mullvad-wg-key" \
    peer "$peer_pubkey" \
    endpoint "$peer_endpoint" \
    allowed-ips 0.0.0.0/0 \
    persistent-keepalive 25
ip -n "$NETNS_NAME" link set "$WG_INTERFACE" mtu 1320 up
ip -n "$NETNS_NAME" route add default dev "$WG_INTERFACE"
