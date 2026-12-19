{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
{
  services.mako = {
    enable = true;
    settings = {
      "category=center" = {
        anchor = "top-center";
      };
    };
  };
}
