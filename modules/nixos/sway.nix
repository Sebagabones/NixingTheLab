{
  config,
  pkgs,
  lib,
  perSystem,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    # mako # Notification utility.
    swappy # For screenshot
    wayfreeze
    slurp
    sway-contrib.grimshot
    pamixer
    # waylock
    # perSystem.self.syslock
  ];

  # Enable Sway.
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  xdg.portal = {
    enable = true;
    wlr.enable = true;
  };
}
