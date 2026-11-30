{
  monitor = ",preferred,auto,auto";
  "$terminal" = "ghostty";
  "$menu" = "pkill -x wofi || wofi --show drun --prompt 'Search...'";

  xwayland.force_zero_scaling = true;

  general = {
    gaps_in = 4;
    gaps_out = 8;
    border_size = 2;

    # Tokyo Night vibrant gradient borders
    "col.active_border" = "rgba(7aa2f7ee) rgba(bb9af7ee) 45deg";
    "col.inactive_border" = "rgba(414868aa)";

    resize_on_border = true;
    extend_border_grab_area = 8;
    hover_icon_on_border = true;
    allow_tearing = false;
    layout = "dwindle";
  };

  decoration = {
    rounding = 10;
    rounding_power = 2;
    active_opacity = 1.0;
    inactive_opacity = 0.96;

    shadow = {
      enabled = true;
      range = 15;
      render_power = 3;
      color = "rgba(00000055)";
      offset = "0 2";
    };

    blur = {
      enabled = true;
      size = 6;
      passes = 3;
      new_optimizations = true;
      xray = false;
      brightness = 0.85;
      noise = 0.01;
      vibrancy = 0.35;
      vibrancy_darkness = 0.35;
      popups = true;
      special = true;
    };
  };

  group = {
    "col.border_active" = "rgba(7aa2f7ee) rgba(bb9af7ee) 45deg";
    "col.border_inactive" = "rgba(414868aa)";
    groupbar = {
      font_size = 11;
      font_family = "JetBrainsMono Nerd Font";
      font_weight_active = "ultraheavy";
      font_weight_inactive = "normal";
      text_color = "rgb(c0caf5)";
      text_color_inactive = "rgba(c0caf590)";
      "col.active" = "rgba(7aa2f7b3)";
      "col.inactive" = "rgba(24283b80)";
      height = 22;
      indicator_height = 2;
      indicator_gap = 5;
      gaps_in = 5;
      gaps_out = 0;
      gradients = true;
      gradient_rounding = 6;
    };
  };

  animations = {
    enabled = true;

    bezier = [
      "easeOutQuint,0.23,1,0.32,1"
      "easeInOutCubic,0.65,0.05,0.36,1"
      "linear,0,0,1,1"
      "almostLinear,0.5,0.5,0.75,1.0"
      "quick,0.15,0,0.1,1"
    ];

    # Snappier Omarchy 4.0 animation timings
    animation = [
      "global, 1, 8, default"
      "border, 1, 4.31, easeOutQuint"
      "windows, 1, 3.03, easeOutQuint"
      "windowsIn, 1, 3.28, easeOutQuint, popin 87%"
      "windowsOut, 1, 1.19, linear, popin 87%"
      "fadeIn, 1, 1.38, almostLinear"
      "fadeOut, 1, 1.17, almostLinear"
      "fade, 1, 2.42, quick"
      "fadeSwitch, 0"
      "layers, 1, 3.05, easeOutQuint"
      "layersIn, 1, 3.2, easeOutQuint, fade"
      "layersOut, 1, 1.2, linear, fade"
      "fadeLayersIn, 1, 1.43, almostLinear"
      "fadeLayersOut, 1, 1.11, almostLinear"
      "workspaces, 1, 2.0, easeOutQuint, slide"
      "specialWorkspace, 1, 2.4, easeOutQuint, slidevert"
      "monitorAdded, 0"
    ];
  };

  dwindle = {
    preserve_split = true;
    force_split = 2;
  };

  master = {
    new_status = "master";
  };

  misc = {
    disable_hyprland_logo = true;
    disable_splash_rendering = true;
    disable_scale_notification = true;
    mouse_move_enables_dpms = true;
    key_press_enables_dpms = true;
    focus_on_activate = true;
    anr_missed_pings = 3;
    on_focus_under_fullscreen = 1;
    allow_session_lock_restore = true;
    initial_workspace_tracking = 0;
  };

  binds = {
    hide_special_on_workspace_change = true;
  };

  cursor = {
    hide_on_key_press = true;
    warp_on_change_workspace = true;
  };

  input = {
    kb_layout = "us";
    follow_mouse = 1;
    sensitivity = 0;
    repeat_rate = 40;
    repeat_delay = 250;

    touchpad = {
      natural_scroll = true;
      tap-to-click = true;
      scroll_factor = 0.4;
    };
  };

  "$mainMod" = "SUPER";

  bind = [
    # Applications & Shell
    "$mainMod, Return, exec, $terminal"
    "$mainMod, Space, exec, $menu"
    "$mainMod, R, exec, $menu"
    "$mainMod, Escape, exec, loginctl lock-session"
    "$mainMod SHIFT, Q, exit,"

    # Window Management
    "$mainMod, Q, killactive,"
    "$mainMod, C, killactive,"
    "$mainMod, F, fullscreen, 0"
    "$mainMod, M, fullscreen, 1"
    "$mainMod ALT, F, fullscreen, 1"
    "$mainMod, V, togglefloating,"
    "$mainMod, T, togglefloating,"
    "$mainMod, O, exec, hypr-window-pop"
    "$mainMod, Backspace, setprop, active opaque toggle"
    "$mainMod, P, pseudo,"
    "$mainMod, Backslash, layoutmsg, togglesplit"

    # Groups / Tabs
    "$mainMod, G, togglegroup,"
    "$mainMod ALT, G, moveoutofgroup,"
    "$mainMod ALT, H, moveintogroup, l"
    "$mainMod ALT, L, moveintogroup, r"
    "$mainMod ALT, K, moveintogroup, u"
    "$mainMod ALT, J, moveintogroup, d"
    "$mainMod ALT, Left, moveintogroup, l"
    "$mainMod ALT, Right, moveintogroup, r"
    "$mainMod ALT, Up, moveintogroup, u"
    "$mainMod ALT, Down, moveintogroup, d"
    "$mainMod ALT, Tab, changegroupactive, f"
    "$mainMod ALT SHIFT, Tab, changegroupactive, b"

    # Window Focus (Vi-keys & Arrows)
    "$mainMod, H, movefocus, l"
    "$mainMod, L, movefocus, r"
    "$mainMod, K, movefocus, u"
    "$mainMod, J, movefocus, d"
    "$mainMod, Left, movefocus, l"
    "$mainMod, Right, movefocus, r"
    "$mainMod, Up, movefocus, u"
    "$mainMod, Down, movefocus, d"

    # Window Swap / Move (Vi-keys & Arrows)
    "$mainMod SHIFT, H, movewindow, l"
    "$mainMod SHIFT, L, movewindow, r"
    "$mainMod SHIFT, K, movewindow, u"
    "$mainMod SHIFT, J, movewindow, d"
    "$mainMod SHIFT, Left, movewindow, l"
    "$mainMod SHIFT, Right, movewindow, r"
    "$mainMod SHIFT, Up, movewindow, u"
    "$mainMod SHIFT, Down, movewindow, d"

    # Cycle Windows (keep floating z-order consistent when cycling backwards)
    "ALT SHIFT, Tab, alterzorder, bottom"
    "ALT, Tab, cyclenext,"
    "ALT SHIFT, Tab, cyclenext, prev"
    "ALT, Tab, bringactivetotop,"

    # Scratchpad (Special Workspace)
    "$mainMod, S, togglespecialworkspace, magic"
    "$mainMod, grave, togglespecialworkspace, magic"
    "$mainMod SHIFT, S, movetoworkspacesilent, special:magic"
    "$mainMod SHIFT, grave, movetoworkspacesilent, special:magic"

    # Workspace Switching
    "$mainMod, 1, workspace, 1"
    "$mainMod, 2, workspace, 2"
    "$mainMod, 3, workspace, 3"
    "$mainMod, 4, workspace, 4"
    "$mainMod, 5, workspace, 5"
    "$mainMod, 6, workspace, 6"
    "$mainMod, 7, workspace, 7"
    "$mainMod, 8, workspace, 8"
    "$mainMod, 9, workspace, 9"

    # Move active window to workspace
    "$mainMod SHIFT, 1, movetoworkspace, 1"
    "$mainMod SHIFT, 2, movetoworkspace, 2"
    "$mainMod SHIFT, 3, movetoworkspace, 3"
    "$mainMod SHIFT, 4, movetoworkspace, 4"
    "$mainMod SHIFT, 5, movetoworkspace, 5"
    "$mainMod SHIFT, 6, movetoworkspace, 6"
    "$mainMod SHIFT, 7, movetoworkspace, 7"
    "$mainMod SHIFT, 8, movetoworkspace, 8"
    "$mainMod SHIFT, 9, movetoworkspace, 9"

    # Move active window to workspace silently
    "$mainMod SHIFT ALT, 1, movetoworkspacesilent, 1"
    "$mainMod SHIFT ALT, 2, movetoworkspacesilent, 2"
    "$mainMod SHIFT ALT, 3, movetoworkspacesilent, 3"
    "$mainMod SHIFT ALT, 4, movetoworkspacesilent, 4"
    "$mainMod SHIFT ALT, 5, movetoworkspacesilent, 5"
    "$mainMod SHIFT ALT, 6, movetoworkspacesilent, 6"
    "$mainMod SHIFT ALT, 7, movetoworkspacesilent, 7"
    "$mainMod SHIFT ALT, 8, movetoworkspacesilent, 8"
    "$mainMod SHIFT ALT, 9, movetoworkspacesilent, 9"

    # Fast Workspace Navigation
    "$mainMod, Tab, workspace, e+1"
    "$mainMod SHIFT, Tab, workspace, e-1"
    "$mainMod CTRL, Tab, workspace, previous"
    "$mainMod, mouse_down, workspace, e+1"
    "$mainMod, mouse_up, workspace, e-1"

    # Screenshot, Notifications & Utilities
    ", Print, exec, grim - | wl-copy"
    "SHIFT, Print, exec, grim -g \"$(slurp)\" - | wl-copy"
    "$mainMod, Print, exec, pkill hyprpicker || hyprpicker -a"
    "$mainMod, comma, exec, makoctl dismiss"
    "$mainMod SHIFT, comma, exec, makoctl dismiss --all"
    "$mainMod CTRL, Z, exec, hyprctl keyword cursor:zoom_factor $(hyprctl getoption cursor:zoom_factor -j | jq '.float + 1')"
    "$mainMod CTRL ALT, Z, exec, hyprctl keyword cursor:zoom_factor 1"
  ];

  binde = [
    # Window Resizing (Vi-keys & Arrows, repeating)
    "$mainMod CTRL, H, resizeactive, -40 0"
    "$mainMod CTRL, L, resizeactive, 40 0"
    "$mainMod CTRL, K, resizeactive, 0 -40"
    "$mainMod CTRL, J, resizeactive, 0 40"
    "$mainMod CTRL, Left, resizeactive, -40 0"
    "$mainMod CTRL, Right, resizeactive, 40 0"
    "$mainMod CTRL, Up, resizeactive, 0 -40"
    "$mainMod CTRL, Down, resizeactive, 0 40"
  ];

  bindl = [
    # Media & Hardware Keys (Locked / Non-repeating)
    ", XF86AudioMute, exec, swayosd-client --output-volume mute-toggle"
    ", XF86AudioMicMute, exec, swayosd-client --input-volume mute-toggle"
    ", XF86AudioPlay, exec, playerctl play-pause"
    ", XF86AudioPause, exec, playerctl play-pause"
    ", XF86AudioNext, exec, playerctl next"
    ", XF86AudioPrev, exec, playerctl previous"
  ];

  bindel = [
    # Volume & Brightness (Repeating & Locked)
    ", XF86AudioRaiseVolume, exec, swayosd-client --output-volume +5 --max-volume 150"
    ", XF86AudioLowerVolume, exec, swayosd-client --output-volume -5"
    ", XF86MonBrightnessUp, exec, brightnessctl set +5%"
    ", XF86MonBrightnessDown, exec, brightnessctl set 5%-"
  ];

  bindm = [
    # Move/resize windows with mainMod + LMB/RMB and dragging
    "$mainMod, mouse:272, movewindow"
    "$mainMod, mouse:273, resizewindow"
  ];

  layerrule = [
    {
      name = "blur-shell-layers";
      "match:namespace" = "^(waybar|wofi|notifications|swayosd)$";
      blur = true;
      ignore_alpha = 0.3;
    }
    {
      name = "slurp-no-anim";
      "match:namespace" = "selection";
      no_anim = true;
    }
  ];

  windowrule = [
    {
      name = "suppress-maximize";
      "match:class" = ".*";
      suppress_event = "maximize";
    }
    {
      name = "xwayland-drag-fix";
      "match:class" = "^$";
      "match:title" = "^$";
      "match:xwayland" = true;
      "match:float" = true;
      "match:fullscreen" = false;
      "match:pin" = false;
      no_focus = true;
    }
    {
      name = "jetbrains-focus-fix";
      "match:class" = "^(jetbrains-.*)$";
      no_follow_mouse = true;
    }
    {
      name = "pip-overlay";
      "match:title" = "(Picture.?in.?[Pp]icture)";
      float = true;
      pin = true;
      size = "600 338";
      keep_aspect_ratio = true;
      border_size = 0;
      move = "(monitor_w-window_w-40) (monitor_h*0.04)";
    }
    {
      name = "google-meet-pip";
      "match:class" = "^(google-chrome|chromium-browser|Chromium)$";
      "match:title" = "^Meet - .+";
      "match:float" = true;
      pin = true;
      size = "600 338";
      keep_aspect_ratio = true;
      border_size = 0;
      move = "(monitor_w-window_w-40) (monitor_h-window_h-40)";
    }
    {
      name = "float-pavucontrol";
      "match:class" = "^(org\\.pulseaudio\\.)?pavucontrol$";
      float = true;
      center = true;
      size = "875 600";
    }
    {
      name = "float-portal";
      "match:class" = "xdg-desktop-portal-gtk";
      float = true;
      center = true;
      size = "875 600";
    }
    {
      name = "float-file-dialogs";
      "match:title" = "^(Open.*Files?|Open [Ff]older.*|Save.*Files?|Save.*As|Choose.*)$";
      float = true;
      center = true;
      size = "875 600";
    }
    {
      name = "moneydance-popup-x";
      "match:class" = "^Moneydance";
      "match:title" = "^win";
      "match:float" = true;
      no_initial_focus = true;
    }
    {
      name = "moneydance-popup-wayland";
      "match:class" = "^Moneydance";
      "match:title" = "^$";
      "match:float" = true;
      no_initial_focus = true;
    }
  ];
}
