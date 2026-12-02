{
  lib,
  config,
  pkgs,
  ...
}:
{
  imports = [
    ../../common/global
    ../../common/users
    ../../common/users/audrey.nix
    ../../common/users/augie.nix
    ../../common/users/hermes.nix
    ../../common/users/resa.nix
    ./hardware-configuration.nix
    ./services
  ];

  slb.nebula.enable = true;

  fileSystems = {
    "/nix" = {
      device = "rpool/ephemeral/nix";
      fsType = "zfs";
    };
    "/home" = {
      device = "rpool/safe/home";
      fsType = "zfs";
    };
    "/persist" = {
      device = "rpool/safe/persist";
      fsType = "zfs";
    };
  };

  boot.zfs.extraPools = [ "storage" ];
  boot.zfs.forceImportRoot = false;
  services.zfs.autoScrub.enable = true;

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelParams = [
    "elevator=none" # https://grahamc.com/blog/nixos-on-zfs/
    "i915.enable_guc=3" # https://wiki.archlinux.org/title/Intel_graphics
  ];

  networking = {
    hostName = "hedwig";
    domain = "bergman.house";

    wireless.enable = false;

    # Required for ZFS because reasons
    hostId = "f7b88e11";
  };

  systemd.network.networks."10-wan" = {
    matchConfig.Name = "enp3s0";
    address = [ "192.168.101.3/24" ];
    routes = [ { Gateway = "192.168.101.1"; } ];
    linkConfig.RequiredForOnline = "routable";
  };

  networking.nameservers = [ "192.168.101.3" ];
  services.resolved.settings.Resolve.FallbackDNS = [
    "75.75.75.75"
    "75.75.76.76"
  ];

  services.openssh.hostKeys = [
    {
      path = "/persist/etc/ssh/ssh_host_mldsa44_ed25519_key";
      type = "mldsa44-ed25519";
    }
    {
      path = "/persist/etc/ssh/ssh_host_ecdsa_p384_key";
      type = "ecdsa";
      bits = 384;
    }
    {
      path = "/persist/etc/ssh/ssh_host_rsa_key";
      type = "rsa";
      bits = 4096;
    }
  ];

  nixpkgs.config.allowUnfreePredicate =
    pkg: builtins.elem (pkgs.lib.getName pkg) [ "plexmediaserver" ];

  slb.backups = {
    gcsPath = "/hedwig";
    backupPaths = [
      "/persist"
      "/home/lucas"
      "/storage/users/lucas"

      # Department of tragically hard-coded systemd service data directories
      "/var/lib/hass"
      "/var/lib/prometheus2"
    ];
    passwordSecretID = "projects/bergmans-services/secrets/restic-password-hedwig/versions/1";
    exclude = [
      ".terraform"
      "node_modules"
    ];
  };

  slb.nginx.enable = true;

  services.nginx.virtualHosts."bergman.house" = {
    forceSSL = true;
    enableACME = true;
    locations."/" = {
      return = "404";
    };
  };

  slb.gcplogs = {
    enable = true;
    location = "home:chateau";
    included-units = [
      "prometheus.service"
      "sshd.service"
      "systemd-journald.service"
      "systemd-logind.service"
      "systemd-networkd.service"
      "systemd-oomd.service"
      "systemd-resolved.service"
      "systemd-timesyncd.service"
      "systemd-udevd.service"
      "zfs-zed.service"
    ];
  };

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "23.05";
}
