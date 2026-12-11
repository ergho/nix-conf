{
  lib,
  config,
  ...
}:
{
  services.hypridle = {
    enable = true;
    settings =
      let

        dpms = action: "hyprctl eval 'require(\"dpms_guard\").${action}()'";
        isLocked = "pgrep -x hyprlock";
        hyprlock = lib.getExe config.programs.hyprlock.package;
      in
      {
        general = {
          before_sleep_cmd = "loginctl lock-session";
          lock_cmd = "if ! ${isLocked}; then ${hyprlock}; fi";
          after_sleep_cmd = dpms "enable";
          inhibit_sleep = 3; # Wait for lock before suspend
        };
        listener = [

          {
            timeout = 10;
            on-timeout = "brightnessctl --save";
            on-resume = "brightnessctl --restore";
          }
          {
            timeout = 50;
            on-timeout = "brightnessctl set 25%- -n 1";
          }
          {
            timeout = 120;
            on-timeout = "brightnessctl set 50%- -n 1";
          }
          # if locked
          {
            timeout = 180;
            on-timeout = "if  ! ${isLocked}; then ${hyprlock} --grace 5; fi";
          }
          {
            timeout = 240;
            on-timeout = dpms "disable";
            on-resume = dpms "enable";
          }
          # If discharging
          {
            timeout = 900;
            on-timeout = "systemd-analyze condition ConditionACPower=false && systemctl suspend";
          }
        ];
      };
  };
}
