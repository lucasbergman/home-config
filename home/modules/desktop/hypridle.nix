{
  config,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf config.slb.isDesktop {
    services.hypridle = {
      enable = true;
      settings = {
        general = {
          lock_cmd = "${lib.getExe' pkgs.procps "pidof"} hyprlock || ${lib.getExe pkgs.hyprlock}";
          before_sleep_cmd = "loginctl lock-session";
          after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
        };

        listener = [
          {
            timeout = 300; # 5 min
            on-timeout = "loginctl lock-session";
          }
          {
            timeout = 600; # 10 min
            on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'";
            on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
          }
        ];
      };
    };
  };
}
