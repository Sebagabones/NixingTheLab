{
  config,
  pkgs,
  lib,
  ...
}:
{
  programs.nixcord = {
    enable = true;
    # vesktop.enable = true; # Vesktop
    discord.vencord.enable = true;
    # dorion.enable = true; # Dorion
    # quickCss = "some CSS"; # quickCSS file
    config = {
      # transparent = true;
      # useQuickCss = true; # use out quickCSS

      frameless = true;
      plugins = {
        userMessagesPronouns = {
          enable = true;
        };

      };
    };
  };
}
