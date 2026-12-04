#!/usr/bin/env bash
set -euo pipefail

# ssh-sign-host-keys.sh - Fetch SSH host public keys, sign them with the Host CA
# from GCP Secret Manager, and install the resulting *-cert.pub files into
# nixos/hosts/<host>/.
#
# Usage:
#   ./scripts/ssh-sign-host-keys.sh <hostname|all>
#
# Examples:
#   ./scripts/ssh-sign-host-keys.sh hedwig
#   ./scripts/ssh-sign-host-keys.sh all
#
# Environment variables:
#   GCP_PROJECT   GCP project holding ssh-host-ca-key (default: bergmans-services)
#   SSH_HOST      Override SSH target when signing a single host (e.g. an IP)

GCP_PROJECT="${GCP_PROJECT:-bergmans-services}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"

TARGET_HOST="${1:-}"

KEY_FILES=(
    "ssh_host_mldsa44_ed25519_key.pub"
    "ssh_host_ecdsa_p384_key.pub"
    "ssh_host_rsa_key.pub"
)

# Host definitions (matching nixos/common/global/nebula-bergnet-registry.nix
# and nixos/hosts/*/default.nix)
declare -A HOST_PRINCIPALS=(
    ["spot"]="spot.priv.bergman.house,spot.bergmans.us,10.7.1.1"
    ["hedwig"]="hedwig.priv.bergman.house,hedwig.bergman.house,bergman.house,hedwig.bergmans.us,10.7.1.2"
    ["snowball"]="snowball.priv.bergman.house,snowball.bergman.house,10.7.1.3"
    ["cheddar"]="cheddar.priv.bergman.house,cheddar.bergmans.us,mail.bergmans.us,10.7.1.4"
    ["pinchy"]="pinchy.priv.bergman.house,pinchy.bergmans.us,10.7.1.5"
)

declare -A HOST_SSH_DIR=(
    ["hedwig"]="/persist/etc/ssh"
)

declare -A HOST_SSH_TARGET=(
    ["spot"]="spot.bergmans.us"
)

mapfile -t HOSTS < <(printf '%s\n' "${!HOST_PRINCIPALS[@]}" | sort)

if [[ -z $TARGET_HOST ]]; then
    echo "Usage: $0 <hostname|all>"
    echo "Available NixOS hosts:"
    for h in "${HOSTS[@]}"; do
        echo "  $h (${HOST_PRINCIPALS[$h]})"
    done
    exit 1
fi

if [[ $TARGET_HOST != "all" && -z ${HOST_PRINCIPALS[$TARGET_HOST]:-} ]]; then
    echo "Error: Unknown host '$TARGET_HOST'" >&2
    exit 1
fi

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

echo "==> Fetching SSH Host CA private key from GCP Secret Manager ($GCP_PROJECT)..."
install -m 600 /dev/null "$TMPDIR/ssh_host_ca"
gcloud secrets versions access latest \
    --secret="ssh-host-ca-key" \
    --project="$GCP_PROJECT" >"$TMPDIR/ssh_host_ca"

LOCAL_HOST="$(hostname -s)"

sign_host() {
    local host="$1"
    local principals="${HOST_PRINCIPALS[$host]}"
    local ssh_dir="${HOST_SSH_DIR[$host]:-/etc/ssh}"
    local ssh_target="${SSH_HOST:-${HOST_SSH_TARGET[$host]:-${host}.priv.bergman.house}}"
    local workdir="$TMPDIR/$host"
    local dest_dir="${REPO_DIR}/nixos/hosts/${host}"

    mkdir -p "$workdir"

    echo "--------------------------------------------------------"
    echo "==> Fetching public host keys for $host (from $ssh_dir)..."

    local pub_paths=()
    for key in "${KEY_FILES[@]}"; do
        if [[ $host == "$LOCAL_HOST" && -z ${SSH_HOST:-} ]]; then
            if [[ ! -r "${ssh_dir}/${key}" ]]; then
                echo "Error: Missing ${ssh_dir}/${key} on $host (deploy the updated NixOS config first)." >&2
                return 1
            fi
            cp "${ssh_dir}/${key}" "${workdir}/${key}"
        else
            scp -q "${ssh_target}:${ssh_dir}/${key}" "${workdir}/${key}"
        fi
        pub_paths+=("${workdir}/${key}")
    done

    echo "==> Signing host keys for $host (principals: $principals)..."
    ssh-keygen -s "$TMPDIR/ssh_host_ca" \
        -I "$host" \
        -h \
        -n "$principals" \
        "${pub_paths[@]}"

    for key in "${KEY_FILES[@]}"; do
        local cert="${key%.pub}-cert.pub"
        mv "${workdir}/${cert}" "${dest_dir}/${cert}"
    done

    echo "==> Installed certificates in ${dest_dir}/"
}

if [[ $TARGET_HOST == "all" ]]; then
    for host in "${HOSTS[@]}"; do
        sign_host "$host"
    done
else
    sign_host "$TARGET_HOST"
fi

echo "--------------------------------------------------------"
echo "Done. Remember to stage/commit the new *-cert.pub files before deploying."
