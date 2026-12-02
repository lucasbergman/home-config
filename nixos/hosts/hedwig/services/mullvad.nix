{
  pkgs,
  ...
}:
let
  netnsName = "mullvad";
  wgInterface = "wg-mullvad";
  wgAddress = "10.69.172.88/32";
  mullvadDns = "10.64.0.1";
  relayCity = "Chicago, IL";
  relaysCache = "/var/lib/mullvad-netns/relays.json";

  netnsStartScript = pkgs.writeShellApplication {
    name = "mullvad-netns-start";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.curl
      pkgs.iproute2
      pkgs.jq
      pkgs.procps
      pkgs.wireguard-tools
    ];
    runtimeEnv = {
      NETNS_NAME = netnsName;
      WG_INTERFACE = wgInterface;
      WG_ADDRESS = wgAddress;
      RELAY_CITY = relayCity;
      RELAYS_CACHE = relaysCache;
    };
    text = builtins.readFile ./mullvad-netns-start.sh;
  };

  netnsStopScript = pkgs.writeShellApplication {
    name = "mullvad-netns-stop";
    runtimeInputs = [ pkgs.iproute2 ];
    text = ''
      ip -n ${netnsName} link delete ${wgInterface} 2>/dev/null || true
      ip netns delete ${netnsName} 2>/dev/null || true
    '';
  };
in
{
  slb.security.secrets."mullvad-wg-key" = {
    secretPath = "projects/bergmans-services/secrets/mullvad-wg-key-hedwig/versions/1";
    restartUnits = [ "mullvad-netns.service" ];
  };

  # Used by both `ip netns exec mullvad` and systemd BindReadOnlyPaths
  environment.etc."netns/${netnsName}/resolv.conf".text = ''
    nameserver ${mullvadDns}
  '';

  systemd.services.mullvad-netns = {
    description = "Mullvad WireGuard network namespace";
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      StateDirectory = "mullvad-netns";
      ExecStart = "${netnsStartScript}/bin/mullvad-netns-start";
      ExecStop = "${netnsStopScript}/bin/mullvad-netns-stop";
    };
  };
}
