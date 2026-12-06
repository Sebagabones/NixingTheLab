{
  config,
  inputs,
  lib,
  ...
}:
{
  imports = [ inputs.xremap-flake.nixosModules.default ];
  services.xremap = {
    # TODO: Look into setting up https://github.com/xremap/xremap/blob/master/example/emacs.yml
    withWlroots = true;
    enable = true;
    config.modmap = [
      {
        name = "Global";
        remap = {
          "CapsLock" = "LeftCtrl";
          # "LeftCtrl" = "CapsLock";
          "Menu" = "Tab";
        };
      }
    ];
  };
}
