{
  lib,
  pkgs,
  vscode-server,
  ...
}:
{
  imports = [
    vscode-server.homeModules.default
    ./desktop
    ./development
    ./fastmail-backup
  ];

  options.slb = {
    isDesktop = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether this host is a GUI desktop environment";
    };
  };

  config = {
    home = {
      username = "lucas";
      homeDirectory = "/home/lucas";
      stateVersion = "23.05";
    };

    home.packages = [
      pkgs.bitwarden-cli
      pkgs.ghostty.terminfo
      pkgs.inetutils
      pkgs.jq
      pkgs.netcat-gnu
      pkgs.nodejs_22
      pkgs.vim
    ];

    nixpkgs.config.allowUnfree = true;

    programs.home-manager.enable = true;

    programs.bash = {
      enable = true;
      historyFileSize = 200000;
      historyControl = [ "erasedups" ];
    };

    editorconfig = {
      enable = true;
      settings = {
        "*" = {
          "charset" = "utf-8";
          "end_of_line" = "lf";
          "indent_size" = 2;
          "indent_style" = "space";
          "insert_final_newline" = true;
          "trim_trailing_whitespace" = true;
        };
      };
    };

    programs.direnv.enable = true;

    programs.ssh =
      let
        # https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints
        githubKnownHosts = pkgs.writeText "github_known_hosts" ''
          github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl
          github.com ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBEmKSENjQEezOmxkZMy7opKgwFB9nkt5YRrYMjNuG5N87uRgg6CLrbo5wAdT/y6v0mKV0U2w0WZ2YB/++Tpockg=
          github.com ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCj7ndNxQowgcQnjshcLrqPEiiphnt+VTTvDP6mHBL9j1aNUkY4Ue1gvwnGLVlOhGeYrnZaMgRK6+PKCUXaDbC7qtbW8gIkhL7aGCsOr/C56SJMy/BCZfxd1nWzAOxSDPgVsmerOBYfNqltV9/hWCqBywINIR+5dIg6JTJ72pcEpEjcYgXkE2YEFXV1JHnsKgbLWNlhScqb2UmyRkQyytRLtL+38TGxkxCflmO+5Z8CSSNY7GidjMIZ7Q4zMjA2n1nGrlTDkzwDCsw+wqFPGQA179cnfGWOWRVruj16z6XyvxvjJwbz0wQZ75XK5tKSb7FNyeIEs4TT4jk+S4dhPeAUC5y+bDYirYgM4GC7uEnztnZyaVWQ7B381AK4Qdrwt51ZqExKbQpTUNn+EjqoTwvqNj4kqx5QUCI0ThS/YkOxJCXmPUWZbhjpCg56i+2aB6CmK2JGhn57K5mj0MNdBXA4/WnwH6XoPWJzK5Nyu2zB3nAZp+S5hpQs+p1vN1/wsjk=
        '';
      in
      {
        enable = true;
        enableDefaultConfig = false;
        settings."github.com" = {
          UserKnownHostsFile = "~/.ssh/known_hosts ${githubKnownHosts}";
        };
      };

    programs.tmux = {
      enable = true;
      prefix = "C-o";
    };

    programs.git = {
      enable = true;

      settings = {
        user = {
          name = "Lucas Bergman";
          email = "lucas@bergmans.us";
        };

        alias = {
          co = "checkout";
          graph = "log --graph --oneline --decorate";
          st = "status";
          staged = "diff --staged";
        };

        init.defaultBranch = "main";
      };
    };

    programs.jujutsu = {
      enable = true;
      settings = {
        user = {
          email = "lucas@bergmans.us";
          name = "Lucas Bergman";
        };
        ui = {
          pager = "less --quit-if-one-screen";
          diff-formatter = ":git";
        };
        colors = {
          "diff removed token" = {
            fg = "bright red";
            bg = "#500000";
            underline = false;
          };
          "diff added token" = {
            fg = "bright green";
            bg = "#005000";
            underline = false;
          };
        };
      };
    };

    accounts.email.accounts =
      let
        name = "Lucas Bergman";
      in
      {
        bergmans = {
          primary = true;
          address = "lucas@bergmans.us";
          realName = name;
        };
        bergmanhouse = {
          address = "lucas@bergman.house";
          realName = name;
        };
      };
  };
}
