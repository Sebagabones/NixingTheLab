{
  inputs,
  config,
  pkgs,
  flake,
  ...
}:
{
  stylix.targets.librewolf.enable = true;
  stylix.targets.librewolf.profileNames = [ "default" ];
  programs.librewolf = {

    enable = true;
    settings = {
      "webgl.disabled" = false;
      "privacy.resistFingerprinting" = false;
      "privacy.clearOnShutdown.history" = false;
      "privacy.clearOnShutdown.cookies" = false;
      "network.cookie.lifetimePolicy" = 0;
    };
    profiles.default = {
      isDefault = true;
      settings = {
        "browser.aboutConfig.showWarning" = false;
        "full-screen-api.ignore-widgets" = true;
        "media.ffmpeg.vaapi.enabled" = true;
        "browser.startup.page" = 3; # load last visited
        "browser.startup.homepage" = "http://127.0.0.1:8231";
        "browser.newtabpage.enabled" = false;
        "browser.toolbars.bookmarks.visibility" = "never";

        "browser.contentblocking.category" = "standard"; # not strict because it conflicts with adnauseam
        "layout.css.visited_links_enabled" = false;

        "signon.rememberSignons" = false;
        "extensions.formautofill.addresses.enabled" = false;
        "extensions.formautofill.creditCards.enabled" = false;

        "sidebar.verticalTabs" = true;
        "sidebar.revamp" = true;
        "browser.uidensity" = 0;
        "browser.tabs.inTitlebar" = 1;
        # "widget.gtk.rounded-bottom-corners.enabled" = true;
        "browser.theme.dark-private-windows" = false;

        "general.smoothScroll" = true;
      };
      # extensions.packages = with perSystem.firefox-addons; [
      #   #adnauseam
      #   bitwarden
      #   lovely-forks
      #   refined-github
      #   vimium-c
      #   ublock-origin
      #   indie-wiki-buddy
      #   stylus # Go download json and import from https://catppuccin-userstyles-customizer.uncenter.dev/
      #   # One day see if Hide Google AI Overviews has been added
      # ];
    };
    policies = {
      Homepage = {
        URL = "http://127.0.0.1:8231";
      };
      ExtensionSettings = {
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
        };
        "vimium-c@gdh1995.cn" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/vimium-c/latest.xpi";
          installation_mode = "force_installed";
        };
        "cb31ec5d-c49a-4e5a-b240-16c767444f62" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/indie-wiki-buddy/latest.xpi";
          installation_mode = "force_installed";
        };
        "Google_AI_Overviews_Blocker@zachbarnes.dev" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/hide-google-ai-overviews/latest.xpi";
          installation_mode = "force_installed";
        };
        "7a7a4a92-a2a0-41d1-9fd7-1e92480d612d" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/styl-us/latest.xpi";
          installation_mode = "force_installed";
        };
        "446900e4-71c2-419f-a6a7-df9c091e268b" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
          installation_mode = "force_installed";
        };
      };
      #       "3rdparty".Extensions = { }
    };
  };
}
