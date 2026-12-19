{
  pkgs,
}:

pkgs.python3Packages.buildPythonApplication (finalAttrs: {
  pname = "archey4";
  version = "4.15.0.0";
  pyproject = true;

  src = pkgs.fetchFromGitHub {
    owner = "HorlogeSkynet";
    repo = "archey4";
    tag = "v${finalAttrs.version}";
    hash = "sha256-R3Pb5gS/xpQdR1OjQKIL83w+BCvvp0In2roJVCN769E=";
  };

  build-system = [
    pkgs.python3Packages.setuptools
  ];

  dependencies = with pkgs.python3Packages; [
    distro
    netifaces
  ];

  pythonImportsCheck = [
    "archey"
  ];

  passthru.updateScript = pkgs.nix-update-script { };

  meta = {
    description = "Maintained fork of the original Archey (Linux) system tool";
    homepage = "https://github.com/HorlogeSkynet/archey4";
    changelog = "https://github.com/HorlogeSkynet/archey4/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = pkgs.lib.licenses.gpl3Only;
    maintainers = with pkgs.lib.maintainers; [ ];
    mainProgram = "archey4";
  };
})
