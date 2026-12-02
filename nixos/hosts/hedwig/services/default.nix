{ config, ... }:
{
  imports = [
    ./home_assistant.nix
    ./immich.nix
    ./monitoring.nix
    ./mullvad.nix
    ./plex.nix
    ./samba.nix
    ./unbound.nix
    ./unifi_cert.nix
  ];

  users.users.idiotbox = {
    group = "idiotbox";
    uid = 2001;
    home = "/storage/media";
    isSystemUser = true;
  };

  users.groups.idiotbox = {
    gid = 2001;
  };

  slb.idiotbox = {
    enable = true;
    user = "idiotbox";
    group = "idiotbox";
    networkNamespace = "mullvad";
    dependsOn = [ "mullvad-netns.service" ];
    rpcListenAddress = config.slb.nebula.ip;
    mediaDirectory = "/storage/media";
  };
}
