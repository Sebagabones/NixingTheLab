{
  config,
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.xremap-flake.homeManagerModules.default
  ];
  services = {
    # TODO: Look into setting up https://github.com/xremap/xremap/blob/master/example/emacs.yml
    xremap = {
      enable = true;
      withWlroots = true;
      # serviceMode = "system";
      # userName = "bones";
      config.modmap = [
        {
          name = "Global";
          remap = {
            "CapsLock" = "Ctrl";
          }; # globally remap CapsLock to Ctrl
        }
      ];
    };
  };
}
