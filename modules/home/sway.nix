{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
{
  imports = [ inputs.nixcord.homeModules.nixcord ];
  programs.fuzzel.enable = true;
  wayland.windowManager.sway =
    let
      powermenu = pkgs.writeShellScript "powermenu.sh" ''
        #!/bin/bash

        MENU="$(printf "󰌾 Lock\n󰤄 Suspend\n󰍃 Log out\n Reboot\n Reboot to UEFI\n󰐥 Shutdown")"
        if [[ "$(systemctl is-enabled suspend.target 2>/dev/null)" == "masked" ]]; then
            MENU="$(echo "$MENU" | grep -v Suspend)"
        fi
        LINE_COUNT="$(printf '%s' "$MENU" | grep -c .)"

        SELECTION="$(printf "$MENU" | fuzzel --dmenu -l "$LINE_COUNT" -w 18 -p "Select an option: ")"

        confirm_action() {
            local action="$1"
            CONFIRMATION="$(printf "No\nYes" | fuzzel --dmenu  -l 2 -w 18 -p "$action?")"
            [[ "$CONFIRMATION" == *"Yes"* ]]
        }

        case $SELECTION in
            *"󰌾 Lock"*)
                gtklock;;
            *"󰤄 Suspend"*)
                if confirm_action "Suspend"; then
                    systemctl suspend
                fi;;
            *"󰍃 Log out"*)
                if confirm_action "Log out"; then
                    swaymsg exit
                fi;;
            *" Reboot"*)
                if confirm_action "Reboot"; then
                    systemctl reboot
                fi;;
            *" Reboot to UEFI"*)
                if confirm_action "Reboot to UEFI"; then
                    systemctl reboot --firmware-setup
                fi;;
            *"󰐥 Shutdown"*)
                if confirm_action "Shutdown"; then
                    systemctl poweroff
                fi;;
        esac
      '';
    in
    {
      enable = true;
      package = pkgs.swayfx;
      checkConfig = false;
      wrapperFeatures.gtk = true; # Fixes common issues with GTK 3 apps
      extraConfig = ''
        assign [app_id="foot"] workspace number 1
        assign [app_id="librewolf"] workspace number 2
        assign [app_id="emacs"] workspace number 3
        assign [app_id="discord"] workspace number 5
        assign [app_id="vesktop"] workspace number 5

        animation_duration_ms = 0

        blur enable
        blur_xray enable
      '';
      config = rec {
        output = {
          "*" = {
            scale = "1.5";
          };
        };
        modifier = "Mod4";
        terminal = "foot";
        menu = "fuzzel";
        gaps.smartBorders = "on";
        gaps.smartGaps = "inverse_outer";
        gaps.top = 2;
        gaps.bottom = 2;
        gaps.inner = 2;
        gaps.outer = 0;

        keybindings =
          let
            modifier = config.wayland.windowManager.sway.config.modifier;
          in
          lib.mkOptionDefault {
            "Print" =
              "wayfreeze --hide-cursor & PID=$!; sleep 0.1; grim -g \"$(slurp)\" /tmp/shot.png; kill \"$PID\"; swappy -f /tmp/shot.png";
            "${modifier}+Print" =
              "exec selection=$(slurp) && grim -g \"$selection\" - | tee ~/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png | wl-copy";
            "${modifier}+Shift+e" = "exec ${powermenu}";
            "${modifier}+q" = "kill";
            "${modifier}+Return" = "exec foot, workspace 1";
            "${modifier}+w" = "exec librewolf, workspace 2";
            # Player
            "XF86AudioPlay" = "exec playerctl play-pause";
            "XF86AudioNext" = "exec playerctl next";
            "XF86AudioPrev" = "exec playerctl previous";

            # Backlight
            "XF86MonBrightnessUp" = "exec brightnessctl -c backlight set +5%";
            "XF86MonBrightnessDown" = "exec brightnessctl -c backlight set 5%-";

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
