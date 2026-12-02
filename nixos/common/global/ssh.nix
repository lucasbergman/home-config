{ config, lib, ... }:
let
  hostCaPub = ./ssh-host-ca.pub;
  hostDir = ../../hosts/${config.networking.hostName};
  hostCertFiles = builtins.filter builtins.pathExists [
    (hostDir + "/ssh_host_mldsa44_ed25519_key-cert.pub")
    (hostDir + "/ssh_host_ecdsa_p384_key-cert.pub")
    (hostDir + "/ssh_host_rsa_key-cert.pub")
  ];
in
{
  programs.ssh.knownHosts = lib.mkIf (builtins.pathExists hostCaPub) {
    "bergman-ssh-host-ca" = {
      certAuthority = true;
      hostNames = [
        "bergman.house"
        "*.bergman.house"
        "*.bergmans.us"
        "10.7.1.*"
      ];
      publicKeyFile = hostCaPub;
    };
  };

  services.openssh = {
    enable = lib.mkDefault true;

    # Align host keys with NSA "Immediate Actions to Push Toward Post-Quantum"
    # (PP-26-4956 / CNSA 2.0 transition): PQ-hybrid, P-384, and RSA-4096.
    hostKeys = lib.mkDefault [
      {
        path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
        type = "mldsa44-ed25519";
      }
      {
        path = "/etc/ssh/ssh_host_ecdsa_p384_key";
        type = "ecdsa";
        bits = 384;
      }
      {
        path = "/etc/ssh/ssh_host_rsa_key";
        type = "rsa";
        bits = 4096;
      }
    ];

    extraConfig = lib.concatMapStringsSep "\n" (cert: "HostCertificate ${cert}") hostCertFiles;

    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = lib.mkDefault config.slb.security.unsafeUnderConstruction;

      # PQ-hybrid KEX first, with P-384/P-521 classical fallback (no P-256 or legacy DH).
      KexAlgorithms = [
        "mlkem768x25519-sha256"
        "sntrup761x25519-sha512"
        "sntrup761x25519-sha512@openssh.com"
        "ecdh-sha2-nistp384"
        "ecdh-sha2-nistp521"
      ];

      # 256-bit symmetric ciphers only (AES-256-GCM preferred per CNSA 2.0).
      Ciphers = [
        "aes256-gcm@openssh.com"
        "chacha20-poly1305@openssh.com"
        "aes256-ctr"
      ];

      # SHA-512 ETM only (used for non-AEAD aes256-ctr).
      Macs = [
        "hmac-sha2-512-etm@openssh.com"
      ];

      HostKeyAlgorithms = lib.concatStringsSep "," [
        "ssh-mldsa44-ed25519-cert-v01@openssh.com"
        "ecdsa-sha2-nistp384-cert-v01@openssh.com"
        "ecdsa-sha2-nistp521-cert-v01@openssh.com"
        "rsa-sha2-512-cert-v01@openssh.com"
        "ssh-mldsa44-ed25519@openssh.com"
        "ecdsa-sha2-nistp384"
        "ecdsa-sha2-nistp521"
        "rsa-sha2-512"
      ];

      # Reject P-256 and weak RSA; prefer PQ-hybrid, P-384/P-521, or RSA-SHA2-512.
      # TODO: Remove ssh-ed25519 once all user keys in nixos/common/users/ are rotated.
      PubkeyAcceptedAlgorithms = lib.concatStringsSep "," [
        "ssh-mldsa44-ed25519@openssh.com"
        "ecdsa-sha2-nistp384"
        "ecdsa-sha2-nistp521"
        "rsa-sha2-512"
        "ssh-ed25519"
      ];
    };
  };
}
