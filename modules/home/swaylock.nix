{
  config,
  pkgs,
  lib,
  ...
}:
{

  programs.swaylock = {
    enable = true;
    package = pkgs.swaylock-effects;
    settings = {
      grace = 3;
      ignore-empty-password = true;
      effect-blur = "7x5";
      fade-in = 0.5;
    };
  };
  services.swayidle = {
    enable = true;
    events = {
      before-sleep = "${pkgs.swaylock}/bin/swaylock -fF";
      lock = "lock";
    };
    timeouts = [

      {
        timeout = 90;
        command = "${pkgs.swaylock-effects}/bin/swaylock -fF";
      }
      {
        timeout = 100;
        command = "${pkgs.systemd}/bin/systemctl suspend";
      }
    ];
  };
}
