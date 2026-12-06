{
  flake,
  inputs,
  lib,
  pkgs,
  config,
  ...
}:
let
  sshPort = 7656;
in
{
  networking.hostName = "pandemonium";
  networking.domain = "lab.mahoosively.gay";
  system.stateVersion = "25.05";
  nixpkgs.hostPlatform = "x86_64-linux";
  nix.settings.extra-platforms = [
    "aarch64-linux"
    "armv7l-linux"
  ];
  imports = [
    flake.nixosModules.base
    # flake.nixosModules.nonmobile

    ./disk.nix
    "${inputs.nixos-hardware}/common/cpu/intel/skylake"
    "${inputs.nixos-hardware}/common/pc/ssd"
    ./website.nix
    ./kanidm.nix
  ];

  age.rekey = {
    hostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG3uJxriXS2Y22lRjah2eVWHu9GfKS8JkNbrYE2FXWZz";
    masterIdentities = [ "/home/bones/NixingTheLab/secrets/secret.key" ];
    storageMode = "local";
    localStorageDir = ./. + "/secrets/";
  };
  age.secrets = { };
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot = {
    zfs = {
      forceImportRoot = false;
    };
    # swraid = {
    #   enable = true;
    #   mdadmConf = ''
    #     MAILADDR=TODO@SetThisUp
    #   '';
    # };
    initrd = {
      availableKernelModules = [
        "ahci"
        "xhci_pci"
        "megaraid_sas"
        "usb_storage"
        "usbhid"
        "sd_mod"
        "sr_mod"
      ];
      kernelModules = [ ];
    };
    kernelModules = [
      "kvm-intel"
      "mgag200"
    ];
    extraModulePackages = [ ];
  };

  networking.hostId = "f70e81b8";
  # Networking
  # systemd.network = {
  #   enable = true;
  #
  #   networks = {
  #     "10-lan" = {
  #       matchConfig.Name = [ "eno5" "vm-*" ];
  #       networkConfig.Bridge = "br0";
  #     };
  #
  #     "br0" = {
  #       netdevConfig = {
  #         Name = "br0";
  #         Kind = "bridge";
  #       };
  #     };
  #   };
  # };
  # services.nix-serve = {
  #   enable = true;
  #   secretKeyFile = "/var/cache-priv-key.pem";
  # };

  # SSH
  services.openssh = {

    ports = [ sshPort ];
    openFirewall = true;
    listenAddresses = [
      # {
      #   addr = "192.168.1.117";
      #   port = 8909;
      # }
      {
        addr = "0.0.0.0";
        port = sshPort;
      }
    ];
  };
  services.dbus.enable = true;

  systemd.services."mdmonitor".environment = {
    MDADM_MONITOR_ARGS = "--scan --syslog";
  };

  environment.systemPackages = with pkgs; [
    # perSystem.self.fanControl # Fan control for the IBM servers
  ];

  # Networking
  networking.firewall = {
    enable = false;
    allowedTCPPorts = [ sshPort ];
    allowedUDPPorts = [ sshPort ];
  };

  networking = {
    useDHCP = lib.mkForce true;
    nameservers = [ "192.168.1.1" ];
  };
  # Packages
  # environment.systemPackages = with pkgs; [
  # ];

  hardware = {
    cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    graphics = {
      enable = false;
      # enable32Bit = true;
    };
  };

  environment.pathsToLink = [ "/libexec" ]; # links /libexec from derivations to /run/current-system/sw
  security = {
    rtkit.enable = true;
    polkit.enable = true;
  };

  # lollypops.deployment = {
  #   group = "Servers";
  #   ssh.opts = [ " -p ${toString sshPort}" ];
  # };

  stylix.enable = true;
}
