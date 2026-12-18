{
  flake,
  inputs,
  lib,
  pkgs,
  config,
  ...
}:
let
  hostname = "insanity";

in
{

  networking.hostName = "${hostname}";
  system.stateVersion = "25.05";
  nixpkgs.hostPlatform = "x86_64-linux";
  imports = [
    flake.nixosModules.base
    flake.nixosModules.gui
    ./disk.nix
    "${inputs.nixos-hardware}/common/cpu/intel/alder-lake"
    "${inputs.nixos-hardware}/common/pc/ssd"
    "${inputs.nixos-hardware}/common/gpu/amd"
    "${inputs.nixos-hardware}/common/pc"
  ];

  services.hardware.openrgb = {
    enable = true;
    startupProfile = "Fans";
    package = pkgs.openrgb-with-all-plugins;
  };

  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
    # boot.kernelModules = [ "kvm_intel" ];
    initrd = {
      kernelModules = [ "amdgpu" ];
      availableKernelModules = [
        "xhci_pci"
        "ahci"
        "nvme"
        "usbhid"
        "usb_storage"
        "sd_mod"
      ];
    };
  };
  age.rekey = {
    hostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHaWtBEVSXHRwujQDE0mgFwtTDNAU+rIlyt3HCGCKn2q";
    masterIdentities = [ "/home/bones/NixingTheLab/secrets/secret.key" ];
    storageMode = "local";
    localStorageDir = ./. + "/secrets";
  };

  age.secrets = { };

  networking = {
    useDHCP = lib.mkForce true;
    nameservers = [ "192.168.1.1" ];
    # networkmanager = {
    #   enable = true;
    #   dns = "dnsmasq";
    # };
    interfaces.enp6s0.wakeOnLan.enable = true;
  };
  services.resolved.enable = false;
  # OpenTTD
  networking.firewall.allowedTCPPorts = [ 3979 ];
  networking.firewall.allowedUDPPorts = [ 3979 ];

  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  hardware.graphics = {
    enable = true;
    #   enable32Bit = true;
  };
  hardware.graphics.extraPackages = with pkgs; [ pkgs.amf ];
  # hardware.bluetooth.enable = true;
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = false; # Open ports in the firewall for Source Dedicated Server
    extraCompatPackages = with pkgs; [ proton-ge-bin ];
  };
  environment.systemPackages = with pkgs; [
    openrgb-with-all-plugins
    protonup-qt
    wineWow64Packages.waylandFull
    # (pkgs.ffmpeg.override {
    #   withUnfree = true;
    #   withAmf = true;
    # })
  ];

  services.displayManager.gdm.autoSuspend = false;

  systemd.targets.sleep.enable = true;
  systemd.targets.suspend.enable = true;
  systemd.targets.hibernate.enable = true;
  systemd.targets.hybrid-sleep.enable = true;

  stylix.enable = true;
}
