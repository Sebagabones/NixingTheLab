{
  config,
  pkgs,
  lib,
  ...
}:
{
  # programs.nixcord = {
  #   enable = true;
  #   # vesktop.enable = true; # Vesktop
  #   discord.vencord.enable = true;
  #   # dorion.enable = true; # Dorion
  #   # quickCss = "some CSS"; # quickCSS file
  #   config = {
  #     # transparent = true;
  #     # useQuickCss = true; # use out quickCSS

  #       frameless = true;
  #     plugins = {
  #       userMessagesPronouns = {
  #         enable = true;
  #       };

  #       };
  #   };
  # };
  programs.vesktop = {
    enable = true;

    vencord.settings = {
      autoUpdate = true;
      autoUpdateNotification = true;
      notifyAboutUpdates = true;
      frameless = true;
      plugins = {
        userMessagesPronouns.enable = true;

        ClearURLs.enabled = true;
        BetterYouTubeEmbeds.enabled = true;
      };
    };
  };

}
