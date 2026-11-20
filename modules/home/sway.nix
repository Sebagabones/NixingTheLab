{
  config,
  pkgs,
  lib,
  ...
}:
{
  programs.fuzzel.enable = true;
  wayland.windowManager.sway = {
    enable = true;
    package = pkgs.swayfx;
    checkConfig = false;
    wrapperFeatures.gtk = true; # Fixes common issues with GTK 3 apps
    config = rec {

      modifier = "Mod4";
      terminal = "foot";
      menu = "fuzzel";

      keybindings =
        let
          modifier = config.wayland.windowManager.sway.config.modifier;
        in
        lib.mkOptionDefault {
          "Print" =
            "wayfreeze --hide-cursor & PID=$!; sleep 0.1; grim -g \"$(slurp)\" /tmp/shot.png; kill \"$PID\"; swappy -f /tmp/shot.png";
          "${modifier}+Print" =
            "exec selection=$(slurp) && grim -g \"$selection\" - | tee ~/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png | wl-copy";
        };
      input = {
        "type:touchpad" = {
          # Enables or disables tap for specified input device.
          tap = "enabled";
          # Enables or disables natural (inverted) scrolling for the specified input device.
          natural_scroll = "enabled";
          # Enables or disables disable-while-typing for the specified input device.
          dwt = "enabled";
        };
      };
      # startup = [
      #   # Launch Firefox on start
      #   { command = "firefox"; }
      # ];
    };
  };

}
