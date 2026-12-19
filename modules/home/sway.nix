{
  config,
  pkgs,
  lib,
  inputs,
  flake,
  ...
}:
{

  imports = [
    flake.homeModules.mako
    flake.homeModules.swaylock
    flake.homeModules.bumblebee
  ];
  home.packages = with pkgs; [
    libnotify
    (bumblebee-status.override {
      plugins = p: [
        p.cpu
        p.todo_org
        p.nic
        p.memory
        p.battery
        p.date
        p.time
      ];
    })
  ];
  programs.fuzzel.enable = true;
  programs.i3bar-river.enable = true;
  wayland.windowManager.sway =
    let
      volume-notify = pkgs.writeShellScript "volume-notify" ''
        #!/bin/sh
        # Stolen from https://github.com/emersion/mako/wiki/Volume-change-notification

        # Get the volume level
        volume=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)

        # Check for mute state
        if [[ "$volume" = *"[MUTED]"* ]]; then
        	text="Muted"
        else
        	text="Volume:"
        fi

        # Convert volume level to a percentage
        volume=$(echo "$volume" | awk '{print $2}')
        volume=$(echo "( $volume * 100 ) / 1" | ${lib.getExe pkgs.bc})

        # Send notification
        notify-send -t 500 -a 'volume-notify' -c "center" -h string:x-canonical-private-synchronous:volume -h int:value:$volume "''${text} ''${volume}%"
      '';
      brightness-notify = pkgs.writeShellScript "brightness-notify" ''
        #!/bin/sh
        # repurposed volume-notify

        # Get the volume level
        brightness_str=$(brightnessctl -c backlight --machine-readable )
        IFS="," read -r backlight_name backlight current_raw current_percent total <<< $brightness_str

        # get rid of % sign
        brightness=$(echo "$current_percent" | sed 's/.\{1\}$//')

        # Send notification
        notify-send -t 500 -a 'brightness-notify' -c "center" -h string:x-canonical-private-synchronous:brightness -h int:value:$brightness "Brightness: ''${brightness}%"
      '';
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
                swaylock;;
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
      # package = pkgs.swayfx;
      checkConfig = false;
      wrapperFeatures.gtk = true; # Fixes common issues with GTK 3 apps
      extraConfig = ''
        assign [app_id="foot"] workspace number 1
        assign [app_id="librewolf"] workspace number 2
        assign [app_id="emacs"] workspace number 3
        assign [app_id="discord"] workspace number 5
        assign [app_id="vesktop"] workspace number 5

        # animation_duration_ms = 0

        # blur enable
        # blur_xray enable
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

        bars = [
          {
            position = "top";
            trayOutput = "none";
            # colors = { };
            fonts = {
              names = [ config.stylix.fonts.monospace.name ];
              size = 9.0;
            };
            statusCommand = ''
              bumblebee-status -m nic disk:root \
              cpu memory battery datetime \
              -p nic.states="^down" battery.showpowerconsumption=True root.path=/ datetime.format="%Y-%m-%dT%H:%M:%S%z" \
              -t stylix

            '';
          }
        ];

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
            "${modifier}+Alt+L" = "exec swaylock";
            # Player
            "XF86AudioPlay" = "exec playerctl play-pause";
            "XF86AudioNext" = "exec playerctl next";
            "XF86AudioPrev" = "exec playerctl previous";
            "XF86AudioRaiseVolume" = "exec pamixer -i 5 && ${volume-notify}";
            "XF86AudioLowerVolume" = "exec pamixer -d 5 && ${volume-notify}";
            "XF86AudioMute" = "exec pamixer -t &&  ${volume-notify}";
            # Backlight
            "XF86MonBrightnessUp" = "exec brightnessctl -c backlight set +5% && ${brightness-notify}";
            "XF86MonBrightnessDown" = "exec brightnessctl -c backlight set 5%- && ${brightness-notify}";

          };
        input = {
          "type:touchpad" = {
            # Enables or disables tap for specified input device.
            tap = "enabled";
            # tap with 1 finger = left click, 2 fingers = right click, 3 fingers = middle click
            tap_button_map = "lrm";
            # Enables or disables natural (inverted) scrolling for the specified input device.
            natural_scroll = "enabled";
            # Enables or disables disable-while-typing for the specified input device.
            dwt = "enabled";
            # disable (touchpad) while track pointing
            dwtp = "enabled";
          };
        };
        # startup = [
        #   # Launch Firefox on start
        #   { command = "firefox"; }
        # ];
      };
    };

}
