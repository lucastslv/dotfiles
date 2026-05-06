{ config, pkgs, ... }:

{
  imports = [
    ../../hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/desktop.nix
    ../../modules/dev.nix
  ];

  networking.hostName = "macbook";

  boot.loader.systemd-boot.enable      = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelModules         = [ "wl" ];
  boot.extraModulePackages   = [ config.boot.kernelPackages.broadcom_sta ];
  boot.blacklistedKernelModules = [ "b43" "bcma" "ssb" ];

  nixpkgs.config.permittedInsecurePackages = [
    "broadcom-sta-6.30.223.271-59-6.12.84"
  ];

  system.stateVersion = "25.11";
}
