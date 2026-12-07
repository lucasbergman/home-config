{
  config,
  lib,
  mypkgs,
  pkgs,
  ...
}:
let
  postfixDomain = "bergmans.us";
  postfixTLSHost = "smtp.${postfixDomain}";
  dovecotTLSHost = "pop.${postfixDomain}";
  dovecotLegacyTLSHost = "greywind.${postfixDomain}";
  mailDirectory = "/data/mail";
  saslPasswordFile = "/run/sasl_passwd";
  dovecotUserFile = "/run/dovecot_users";
  dovecotUserFileSecret = "projects/bergmans-services/secrets/mail-userdb/versions/3";
  transportFile = "/run/postfix_transport";
  transportSecret = "projects/bergmans-services/secrets/mail-transport/versions/5";
  virtualMailboxFile = "/run/virtual_mailbox";
  virtualMailboxSecret = "projects/bergmans-services/secrets/mail-virtual-mailbox/versions/7";
  virtualAliasFile = "/run/virtual_alias";
  virtualAliasSecret = "projects/bergmans-services/secrets/mail-virtual-alias/versions/9";
  vmail_uid = 2000;
  vmail_gid = 2000;
  arcSelector = "arc202510";
  arcKeyFile = "/run/arc.key";
  arcKeySecret = "projects/bergmans-services/secrets/mail-arc-private-key-202510/versions/1";
  ratsRBLConfigFile = "/run/rspamd-rats-rbl.conf";
  ratsAPIKeySecret = "projects/bergmans-services/secrets/rats-api-key/versions/1";
  opendkimSelector = "dkim202601";
  opendkimKeyFile = "/var/lib/opendkim/keys/${opendkimSelector}.private";
  opendkimKeySecret = "projects/bergmans-services/secrets/mail-dkim-private-key-202601/versions/1";

  # Virtual mailbox domains are for when Postfix does "final delivery for
  # hosted domains where each recipient address can have its own mailbox."
  virtualMailboxDomains = [
    "bergmans.us"
    "mcfarlandsllamafarm.com"
  ];
  # Virtual alias domains are for mail that gets delivered to "hosted
  # domains where each recipient address is aliased to an address in a
  # different domain." Mail for the domains below gets aliased to some
  # address in bergmans.us.
  virtualAliasDomains = [
    "bergman.house"
    "blurt.chat"
    "boozyprofessor.com"
    "smartgirltravel.com"
    "smartmousetravel.com"
  ];
  allMailDomains = virtualMailboxDomains ++ virtualAliasDomains;

  # Known domains that we accept authenticated mail from, even if they discuss spam or
  # link to suspect/phishing domains
  trustedNerdDomains = [
    "dnalounge.com"
    "jwz.org"
  ];

  # Store whitelist domains in a map file because local.d/whitelist.conf merges
  # into upstream's default WHITELIST_DKIM/WHITELIST_SPF map lists, where bare
  # domain strings fail with "invalid map fetching protocol".
  trustedNerdDomainsMap = pkgs.writeText "trusted-nerd-domains.map" (
    lib.concatStringsSep "\n" trustedNerdDomains + "\n"
  );

  # Store multimap regexps in files rather than inline /.../ strings, because
  # rspamd's lua_maps treats map entries starting with "/" as filesystem paths.
  onmicrosoftRegexMap = pkgs.writeText "onmicrosoft.regexp" ''
    /(^|\.)onmicrosoft\.com$/i
  '';
  langCjkRegexMap = pkgs.writeText "lang-cjk.regexp" ''
    /^(ja|zh(-.*)?|ko)$/i
  '';
in
{
  security.acme.certs.${postfixTLSHost} = {
    keyType = "rsa4096";
    reloadServices = [ "postfix.service" ];
  };

  users = {
    groups.vmail.gid = vmail_gid;
    groups.mailkeys.members = [
      "opendkim"
      "rspamd"
    ];
    users.vmail = {
      uid = vmail_uid;
      group = "vmail";
      createHome = false;
      home = "${mailDirectory}/users";
      isNormalUser = true;
    };
  };

  system.activationScripts."mail-storage" = {
    deps = [
      "users"
      "groups"
    ];
    text =
      let
        dir = lib.escapeShellArg "${mailDirectory}/users";
      in
      ''
        if [[ ! -e ${dir} ]]; then
          install -d -m 750 -o vmail -g vmail ${dir}
        else
          chmod 750 ${dir}
          chown --recursive vmail:vmail ${dir}
        fi
      '';
  };

  slb.security.secrets."postfix-ses-password" = {
    before = [
      "postfix.service"
      "postfix-setup.service"
    ];
    restartUnits = [ "postfix-setup.service" ];
    outPath = saslPasswordFile;
    group = "postfix";
    template = pkgs.writeText "sasl_passwd" ''
      [email-smtp.us-east-2.amazonaws.com]:587 {{gcpSecret "projects/bergmans-services/secrets/mail-ses-password/versions/1"}}
    '';
  };

  slb.security.secrets."postfix-transport" = {
    before = [
      "postfix.service"
      "postfix-setup.service"
    ];
    restartUnits = [ "postfix-setup.service" ];
    outPath = transportFile;
    group = "postfix";
    secretPath = transportSecret;
  };

  slb.security.secrets."postfix-virtual-mailbox" = {
    before = [
      "postfix.service"
      "postfix-setup.service"
    ];
    restartUnits = [ "postfix-setup.service" ];
    outPath = virtualMailboxFile;
    group = "postfix";
    secretPath = virtualMailboxSecret;
  };

  slb.security.secrets."postfix-virtual-alias" = {
    before = [
      "postfix.service"
      "postfix-setup.service"
    ];
    restartUnits = [ "postfix-setup.service" ];
    outPath = virtualAliasFile;
    group = "postfix";
    secretPath = virtualAliasSecret;
  };

  services.postfix = {
    enable = true;

    postmasterAlias = "root";
    rootAlias = "postmaster@bergmans.us";

    enableSubmission = true;
    submissionOptions = {
      smtpd_tls_security_level = "encrypt";
      smtpd_client_restrictions = "permit_mynetworks,permit_sasl_authenticated,reject";
      # Submission uses rspamd for DKIM signing.
      smtpd_milters = "inet:[::1]:11332";
    };

    mapFiles.transport = transportFile;
    mapFiles.virtual_alias = virtualAliasFile;
    mapFiles.virtual_mailbox = virtualMailboxFile;
    mapFiles.sasl_passwd = saslPasswordFile;

    # Custom Postfix delivery agent for SES outbound mail. Strips our local
    # DKIM signature because SES modifies message header, which breaks the
    # signature. (SES adds its own, valid signature.) Direct deliveries bypass
    # this transport and retain the local signature.
    settings.master."ses-smtp" = {
      type = "unix";
      command = "smtp";
      args = [
        "-o"
        "smtp_header_checks=regexp:${pkgs.writeText "strip-local-dkim.regexp" ''
          /^DKIM-Signature:.*s=${opendkimSelector}/ STRIP
        ''}"
      ];
    };

    settings.main = {
      compatibility_level = "3.11";

      myhostname = postfixTLSHost;
      mydomain = postfixDomain;
      myorigin = "$myhostname";

      mynetworks = [
        "127.0.0.0/8"
        "10.7.1.0/24" # Include Nebula mesh in trusted networks
      ];

      smtpd_tls_chain_files = [
        "/var/lib/acme/${postfixTLSHost}/key.pem"
        "/var/lib/acme/${postfixTLSHost}/fullchain.pem"
      ];

      # Allow users to have infinite '+'-separated addresses
      recipient_delimiter = "+";

      # Pretend Amazon SES is the next-hop MX for all non-local mail delivery
      # (overrides the recipient domain)
      relayhost = [ "[email-smtp.us-east-2.amazonaws.com]:587" ];

      # 64 MiB (default is about 10)
      message_size_limit = 67108864;
      mailbox_size_limit = "$message_size_limit";
      virtual_mailbox_limit = "$message_size_limit";

      smtpd_banner = "$myhostname ESMTP";
      smtpd_helo_required = true;
      smtpd_recipient_restrictions = [
        "permit_mynetworks"
        "permit_sasl_authenticated"
        "reject_non_fqdn_recipient"
        "reject_unknown_recipient_domain"
        "reject_unauth_destination"
      ];
      smtpd_relay_restrictions = [
        "permit_mynetworks"
        "permit_sasl_authenticated"
        "reject_unauth_destination"
      ];
      smtpd_sender_restrictions = "reject_unknown_sender_domain";
      smtpd_tls_auth_only = true; # only allow SMTP auth over TLS connection

      # Enable authentication for incoming SMTP; non-local clients can only
      # use us as a relay or skip spam checks if they're SASL-authenticated.
      # (See permit_sasl_authenticated above.)
      smtpd_sasl_auth_enable = true;
      smtpd_sasl_local_domain = "$mydomain";
      smtpd_sasl_path = "private/auth";
      smtpd_sasl_type = "dovecot";

      # Raise the line-folding threshold to avoid breaking DKIM signatures on
      # forwarded mail. Postfix folds lines >990 bytes by default (RFC 5321
      # limit is 998), but this rewrites the body and invalidates the sender's
      # DKIM body hash. Major providers tolerate long lines in practice.
      smtp_line_length_limit = 1998;

      # Use opportunistic TLS for outbound SMTP. Even Gmail servers flunk name
      # verification with smtp_tls_security_level set to "secure".
      smtp_tls_security_level = "may";
      smtp_tls_mandatory_ciphers = "high";
      smtp_tls_mandatory_protocols = ">=TLSv1.2";

      # Enable authentication for outgoing SMTP
      smtp_sasl_auth_enable = true;
      smtp_sasl_password_maps = "hash:/var/lib/postfix/conf/sasl_passwd";
      smtp_sasl_security_options = [ "noanonymous" ];

      virtual_mailbox_domains = virtualMailboxDomains;

      transport_maps = "hash:/var/lib/postfix/conf/transport";
      virtual_mailbox_maps = "hash:/var/lib/postfix/conf/virtual_mailbox";
      virtual_mailbox_base = "${mailDirectory}/users";
      virtual_gid_maps = "static:${builtins.toString vmail_gid}";
      virtual_uid_maps = "static:${builtins.toString vmail_uid}";

      virtual_alias_domains = virtualAliasDomains;
      virtual_alias_maps = "hash:/var/lib/postfix/conf/virtual_alias";

      # Route all milter traffic to rspamd for spam filtering, DKIM, and ARC.
      smtpd_milters = "inet:[::1]:11332";
      non_smtpd_milters = "inet:[::1]:11332";
      milter_default_action = "tempfail";
      internal_mail_filter_classes = [ "bounce" ];

      # Explicitly pass our domain name to rspamd for the authserv-id
      milter_macro_daemon_name = postfixTLSHost;

      # By default, outbound mail goes through Amazon SES
      default_transport = "ses-smtp";

      # Route null-sender mail (bounces/DSNs) directly instead of via SES,
      # which rejects empty sender. "smtp:" = smtp transport with empty nexthop,
      # bypassing relayhost and delivering directly via MX lookup.
      sender_dependent_default_transport_maps = "inline:{<>=smtp:}";

      # Notify postmaster on double bounces, resource issues, and software
      # errors. Omit "bounce" because it CCs postmaster with transcripts of
      # every rejected SMTP session (e.g. unknown user), which is very noisy.
      notify_classes = [
        "2bounce"
        "resource"
        "software"
      ];
    };
  };

  # NixOS's postfix-setup.service recreates /var/lib/postfix/conf from scratch on
  # every start/restart. When postmap runs as root on secrets with mode 0640,
  # it inherits mode 0640 but ownership root:root. Unprivileged Postfix daemons
  # (running as user/group postfix, e.g. postfix/virtual) are then unable to read
  # lookup maps such as virtual_mailbox.db, causing delivery deferrals with
  # "Permission denied". Ensure all generated .db files are readable by the postfix group.
  systemd.services.postfix-setup.postStart = ''
    for db in /var/lib/postfix/conf/*.db; do
      if [ -e "$db" ]; then
        ${pkgs.coreutils}/bin/chgrp postfix "$db"
        ${pkgs.coreutils}/bin/chmod 0640 "$db"
      fi
    done
  '';

  security.acme.certs.${dovecotTLSHost} = {
    reloadServices = [ "dovecot.service" ];
  };

  security.acme.certs.${dovecotLegacyTLSHost} = {
    reloadServices = [ "dovecot.service" ];
  };

  slb.security.secrets.dovecot-userdb = {
    before = [ "dovecot.service" ];
    outPath = dovecotUserFile;
    group = "dovecot2";
    secretPath = dovecotUserFileSecret;
    restartUnits = [ "dovecot.service" ];
  };

  services.dovecot2 = {
    enable = true;
    enablePAM = false;
    createMailUser = false;
    package = pkgs.dovecot;

    settings = {
      dovecot_config_version = "2.4.4";
      dovecot_storage_version = "2.4.0";

      mail_uid = "vmail";
      mail_gid = "vmail";
      mail_driver = "maildir";
      mail_home = "${mailDirectory}/users/%{user | domain}/%{user | username}";
      mail_path = "~/";

      protocols = {
        pop3 = true;
        imap = true;
      };

      ssl_server_cert_file = "/var/lib/acme/${dovecotTLSHost}/cert.pem";
      ssl_server_key_file = "/var/lib/acme/${dovecotTLSHost}/key.pem";
      ssl_min_protocol = "TLSv1.2";

      "service auth" = {
        "unix_listener ${config.services.postfix.settings.main.queue_directory}/private/auth" = {
          mode = "0666";
          user = "dovecot2";
          group = "dovecot2";
        };
      };

      "passdb passwd-file" = {
        passwd_file_path = dovecotUserFile;
        auth_username_format = "%{user}";
        default_password_scheme = "CRYPT";
      };

      "userdb passwd-file" = {
        passwd_file_path = dovecotUserFile;
        auth_username_format = "%{user}";
      };

      "namespace inbox" = {
        inbox = true;
      };

      "local_name ${dovecotLegacyTLSHost}" = {
        ssl_server_cert_file = "/var/lib/acme/${dovecotLegacyTLSHost}/cert.pem";
        ssl_server_key_file = "/var/lib/acme/${dovecotLegacyTLSHost}/key.pem";
      };
    };
  };

  slb.security.secrets.arc-private-key = {
    before = [ "rspamd.service" ];
    outPath = arcKeyFile;
    owner = "root";
    group = "mailkeys";
    secretPath = arcKeySecret;
  };

  slb.security.secrets.opendkim-private-key = {
    before = [
      "opendkim.service"
      "rspamd.service"
    ];
    outPath = opendkimKeyFile;
    owner = "root";
    group = "mailkeys";
    secretPath = opendkimKeySecret;
  };

  slb.security.secrets.rspamd-rats-rbl = {
    before = [ "rspamd.service" ];
    outPath = ratsRBLConfigFile;
    group = "rspamd";
    template = pkgs.writeText "rspamd-rats-rbl-tmpl" ''
      rbls {
        rats_dyna {
          symbol = "RATS_DYNA";
          rbl = "{{gcpSecret "${ratsAPIKeySecret}"}}.dyna.spamrats.com";
          from = true;
          ipv4 = true;
          ipv6 = true;
          returncodes {
            RATS_DYNA = ["127.0.0.36"];
          }
        }
        rats_noptr {
          symbol = "RATS_NOPTR";
          rbl = "{{gcpSecret "${ratsAPIKeySecret}"}}.noptr.spamrats.com";
          from = true;
          ipv4 = true;
          ipv6 = true;
          returncodes {
            RATS_NOPTR = ["127.0.0.37"];
          }
        }
        rats_spam {
          symbol = "RATS_SPAM";
          rbl = "{{gcpSecret "${ratsAPIKeySecret}"}}.spam.spamrats.com";
          from = true;
          ipv4 = true;
          ipv6 = true;
          returncodes {
            RATS_SPAM = ["127.0.0.38"];
          }
        }
      }
    '';
  };

  services.rspamd = {
    enable = true;
    workers = {
      normal = { };
      controller = {
        bindSockets = [ "[::1]:11334" ];
        extraConfig = ''
          password = "$2$zsjqsssfx9bnh5r15eayryk8awtqi1sk$ycqd9jpom1n7enuqnfy77t613rhwb7za4u94gkaeaxn1361zf1qb";
          allow_file_and_shm_inputs = false;
        '';
      };
      rspamd_proxy = {
        type = "rspamd_proxy";
        bindSockets = [
          "[::1]:11332"
          "127.0.0.1:11332"
        ];
        extraConfig = ''
          allow_file_and_shm_inputs = false;
          upstream "local" {
            default = yes;
            self_scan = yes;
          }
        '';
      };
    };
    locals = {
      "actions.conf".text = ''
        add_header = 6;
        reject = 15;
        greylist = null;
      '';

      "greylist.conf".text = ''
        enabled = false;
      '';

      "dkim_signing.conf".text = ''
        path = "${opendkimKeyFile}";
        selector = "${opendkimSelector}";
        use_domain = "bergmans.us";
      '';

      "arc.conf".text = ''
        path = "${arcKeyFile}";
        selector = "${arcSelector}";

        # Sign/seal incoming external mail; that usually gets forwarded
        sign_inbound = true;
        use_domain_sign_inbound = "bergmans.us";

        # No reason to ARC-sign local mail
        sign_authenticated = false;
        sign_local = false;
      '';

      # Just disable the fuzzy_check module. This caused me no end of trouble,
      # catching totally normal ad campaigns and "there was a new sign-in to
      # your blah-blah account."
      "fuzzy_check.conf".text = ''
        enabled = false;
      '';

      "settings.conf".text = ''
        # Whitelist locally generated mail (bounces, cron jobs, etc)
        whitelist_local {
          priority = high;
          ip = ["127.0.0.0/8", "::1/128", "10.7.1.0/24"];
          apply {
            score = -100.0;
          }
        }
      '';

      "force_actions.conf".text = ''
        rules {
          REJECT_DMARC_POLICY_REJECT {
            action = "reject";
            expression = "DMARC_POLICY_REJECT & !ARC_ALLOW";
            message = "DMARC policy requires rejection";
          }
          REJECT_DMARC_POLICY_QUARANTINE {
            action = "reject";
            expression = "DMARC_POLICY_QUARANTINE & !ARC_ALLOW";
            message = "DMARC misaligned";
          }
          REJECT_SEM_URIBL_FRESH15 {
            action = "reject";
            expression = "SEM_URIBL_FRESH15";
            message = "No mail from brand new domains";
          }
          REJECT_PHISHING {
            action = "reject";
            expression = "(DBL_PHISH | PH_SURBL_MULTI) & !(WHITELIST_DKIM | WHITELIST_SPF)";
            message = "Phishing domain";
          }
        }
      '';

      "whitelist.conf".text = ''
        rules {
          "WHITELIST_DKIM" = {
            valid_dkim = true;
            domains = [ "${trustedNerdDomainsMap}" ];
            score = -15.0;
            description = "Mail cryptographically signed by trusted domain";
          }
          "WHITELIST_SPF" = {
            valid_spf = true;
            domains = [ "${trustedNerdDomainsMap}" ];
            score = -10.0;
            description = "Mail from authorized SPF IP of trusted domain";
          }
        }
      '';

      # Override upstream Rspamd's 12.5 cap so multiple domain blocklist hits can
      # combine beyond the 15-point threshold
      "surbl_group.conf".text = ''
        max_score = 25.0;
      '';

      "composites.conf".text = ''
        LANG_CJK_SPAM {
          expression = "LANG_CJK & (RBL_SPAMHAUS_CSS | BAD_REP_POLICIES | g+:surbl | g+:rbl) & !(WHITELIST_DKIM | WHITELIST_SPF | WHITELIST_DMARC | WHITELIST_SPF_DKIM)";
          score = 9.0;
          policy = "leave";
          description = "CJK-language message combined with reputation or blocklist hit";
        }
      '';

      "rbl.conf".text = ''
        .include(priority=5, duplicate=merge) "${ratsRBLConfigFile}"
      '';

      "multimap.conf".text = ''
        ONMICROSOFT_FROM {
          type = "from";
          filter = "email:domain";
          regexp = true;
          map = "${onmicrosoftRegexMap}";
          score = 5.0;
          description = "Sender domain is an onmicrosoft.com tenant domain";
        }

        ONMICROSOFT_REPLYTO {
          type = "header";
          header = "reply-to";
          filter = "email:domain";
          regexp = true;
          map = "${onmicrosoftRegexMap}";
          score = 5.0;
          description = "Reply-To header is an onmicrosoft.com tenant domain";
        }

        LANG_CJK {
          type = "selector";
          selector = "languages";
          regexp = true;
          map = "${langCjkRegexMap}";
          score = 0.0;
          description = "Message has a CJK language part";
        }
      '';

      "redis.conf".text = ''
        servers = "${config.services.redis.servers.rspamd.unixSocket}";
      '';

      "groups.conf".text = ''
        symbols {
          "RATS_SPAM" {
            weight = 0.0;
          }
          "RATS_NOPTR" {
            weight = 7.0;
          }
          "INVALID_MSGID" {
            weight = 4.0;
          }
          "RECEIVED_SPAMHAUS_SBL" {
            weight = 8.0;
          }
          "RBL_SPAMHAUS_CSS" {
            weight = 8.0;
          }
          "RBL_MAILSPIKE_WORST" {
            weight = 8.0;
          }
          "DMARC_POLICY_SOFTFAIL" {
            weight = 3.0;
          }
          "R_DKIM_NA" {
            weight = 3.0;
          }
          "DBL_SPAM" {
            weight = 8.0;
          }
          "DBL_PHISH" {
            weight = 9.0;
          }
          "PH_SURBL_MULTI" {
            weight = 9.0;
          }
          "URIBL_BLACK" {
            weight = 8.0;
          }
          "ABUSE_SURBL" {
            weight = 6.5;
          }
        }
      '';
    };
  };

  services.redis.servers.rspamd = {
    enable = true;
    port = 0; # disable TCP, Unix socket only
    user = config.services.rspamd.user;
  };

  services.opendkim = {
    enable = false;
    selector = opendkimSelector;
    domains = "csl:${lib.concatStringsSep "," allMailDomains}";
    socket = "inet:8892@localhost";
    settings = {
      Syslog = "true";
      SyslogSuccess = "true";
      InternalHosts = "127.0.0.1,::1,10.7.1.0/24";

      # Match ARC authserv-id so Authentication-Results are trusted and
      # included in ARC-Authentication-Results
      AuthservID = "bergmans.us";
    };
  };

  networking.firewall.allowedTCPPorts = [
    25 # SMTP
    587 # SMTP Submission
    143 # IMAP
    993 # IMAPS
    110 # POP3
    995 # POP3S
  ];

  services.nginx.virtualHosts."rspamd.bergmans.us" = {
    forceSSL = true;
    enableACME = true;

    locations."/" = {
      proxyPass = "http://[::1]:11334";
      proxyWebsockets = true;
    };
  };
}
