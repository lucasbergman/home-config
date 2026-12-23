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
        text = ''
          width=''${1:-1300}
          height=''${2:-900}

          hyprctl eval "
            local win = hl.get_active_window()
            if not win then return end
            if win.pinned then
              hl.dispatch(hl.dsp.window.pin({ window = win, action = 'toggle' }))
              hl.dispatch(hl.dsp.window.float({ window = win, action = 'toggle' }))
              hl.dispatch(hl.dsp.window.tag({ window = win, tag = '-pop' }))
            else
              hl.dispatch(hl.dsp.window.float({ window = win, action = 'toggle' }))
              hl.dispatch(hl.dsp.window.resize({ window = win, x = $width, y = $height, relative = false }))
              hl.dispatch(hl.dsp.window.center())
              hl.dispatch(hl.dsp.window.pin({ window = win, action = 'toggle' }))
              hl.dispatch(hl.dsp.window.alter_zorder({ window = win, mode = 'top' }))
              hl.dispatch(hl.dsp.window.tag({ window = win, tag = '+pop' }))
            end
          "
        '';
      })

      (mypkgs.moneydance.override {
        clientJdk = pkgs.openjdk21.override { enableJavaFX = true; };
      })
    ];

    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua";
      extraConfig = builtins.readFile ./hyprland.lua;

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
        show = "drun,run";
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
