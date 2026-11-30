{
  config,
  lib,
  pkgs,
  pkgs-unstable,
  mypkgs,
  ...
}:
{
  imports = [
    ./hypridle.nix
    ./hyprlock.nix
    ./waybar.nix
  ];

  config = lib.mkIf config.slb.isDesktop {
    home.sessionVariables = {
      # Pander to Electron on Wayland
      NIXOS_OZONE_WL = "1";

      # Pander to Java/Swing on XWayland
      _JAVA_AWT_WM_NONREPARENTING = "1";
      GDK_SCALE = "2";
    };

    fonts.fontconfig.enable = true;

    home.packages = [
      pkgs.brightnessctl
      pkgs.grim
      pkgs.hyprpicker
      pkgs.libnotify
      pkgs.pavucontrol
      pkgs.playerctl
      pkgs.slurp
      pkgs.wf-recorder
      pkgs.wl-clipboard

      # Adapted from Omarchy's omarchy-hyprland-window-pop: pop a window out
      # (float, resize, center, pin across workspaces) or tile it back in.
      (pkgs.writeShellApplication {
        name = "hypr-window-pop";
        runtimeInputs = [ pkgs.jq ];
        text = ''
          width=''${1:-1300}
          height=''${2:-900}

          read -r pinned addr < <(hyprctl activewindow -j | jq -r '"\(.pinned // false) \(.address // "")"')
          [[ -n $addr ]] || exit 0
          window="address:$addr"

          if [[ $pinned == "true" ]]; then
            hyprctl --batch \
              "dispatch pin $window ; dispatch togglefloating $window ; dispatch tagwindow -pop $window"
          else
            hyprctl --batch \
              "dispatch togglefloating $window ; dispatch resizewindowpixel exact $width $height,$window ; dispatch centerwindow ; dispatch pin $window ; dispatch alterzorder top,$window ; dispatch tagwindow +pop $window"
          fi
        '';
      })

      (mypkgs.moneydance.override {
        clientJdk = pkgs.openjdk21.override { enableJavaFX = true; };
      })
    ];

    wayland.windowManager.hyprland = {
      enable = true;
      configType = "hyprlang";
      settings = import ./hyprland.nix;

      # Installed at the NixOS level
      package = null;
      portalPackage = null;
    };

    programs.alacritty = {
      enable = true;
      settings = {
        font.size = 14;
        window.padding = {
          x = 12;
          y = 12;
        };
      };
    };

    programs.ghostty = {
      enable = true;
      settings = {
        theme = "TokyoNight";
        font-family = "JetBrainsMono NF";
        font-size = 14;
        window-padding-x = 12;
        window-padding-y = 12;
        background-opacity = 0.95;
        cursor-style = "block";
        cursor-style-blink = false;
        confirm-close-surface = false;
        resize-overlay = "never";
        shell-integration-features = "no-cursor,ssh-env";
        async-backend = "epoll";
        keybind = [
          "shift+enter=csi:13;2u"
          "alt+shift+enter=csi:13;4u"
        ];
      };
    };

    programs.wofi = {
      enable = true;
      settings = {
        width = 480;
        height = 360;
        prompt = "Search...";
        show = "drun";
        insensitive = true;
        allow_images = true;
        image_size = 24;
      };
      style = builtins.readFile ./wofi.css;
    };

    services.hyprpolkitagent.enable = true;

    services.swayosd = {
      enable = true;
      stylePath = ./swayosd.css;
      topMargin = 0.85;
    };

    services.mako = {
      enable = true;
      settings = {
        font = "JetBrainsMono Nerd Font 11";
        background-color = "#1a1b26fa";
        text-color = "#c0caf5";
        border-color = "#7aa2f7";
        border-size = 2;
        border-radius = 10;
        padding = "12";
        default-timeout = 5000;
        progress-color = "over #7aa2f7";
      };
    };
  };
}
