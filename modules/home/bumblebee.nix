{
  config,
  pkgs,
  lib,
  ...
}:
{
  home.file = {
    ".config/bumblebee-status/themes/stylix.json" = {
      text = builtins.toJSON {
        icons = [
          "paxy97"
          "awesome-fonts"
        ];
        defaults = {
          warning = {
            fg = "#1d2021";
            bg = "${config.lib.stylix.colors.base0A}";
          };
          critical = {
            fg = "#fbf1c7";
            bg = "${config.lib.stylix.colors.base08}";
          };
          default-separators = false;
          separator-block-width = 0;
        };
        cycle = [
          {
            fg = "#ebdbb2";
            bg = "#${config.lib.stylix.colors.base01-hex}";
          }
          {
            fg = "#fbf1c7";
            bg = "#${config.lib.stylix.colors.base02-hex}";
          }
        ];
        battery = {
          charged = {
            fg = "#${config.lib.stylix.colors.base01-hex}";
            bg = "#b8bb26";
          };
          AC = {
            fg = "#${config.lib.stylix.colors.base01-hex}";
            bg = "#b8bb26";
          };
        };
        bluetooth = {
          ON = {
            fg = "#${config.lib.stylix.colors.base01-hex}";
            bg = "#b8bb26";
          };
        };
        git = {
          modified = {
            bg = "#458588";
          };
          deleted = {
            bg = "#9d0006";
          };
          new = {
            bg = "#b16286";
          };
        };
        pomodoro = {
          paused = {
            fg = "#${config.lib.stylix.colors.base01-hex}";
            bg = "#d79921";
          };
          work = {
            fg = "#${config.lib.stylix.colors.base01-hex}";
            bg = "#b8bb26";
          };
          break = {
            fg = "#002b36";
            bg = "#859900";
          };
        };
        keys = {
          "Key.cmd" = {
            bg = "#8ec07c";
            full_text = "***";
          };
          "Key.shift" = {
            bg = "#fabd2f";
          };
          "Key.ctrl" = {
            bg = "#83a598";
          };
          "Key.alt" = {
            bg = "#f28019";
          };
        };
      };
      executable = false;
    };
  };
}
