# Core system configuration for the "nixos" host.
# This module composes the hardware, desktop, gaming, networking, user,
# and feature modules into one NixOS configuration.
{ self, inputs, ... }:

{
  flake.nixosModules.nixos-configuration = {
    # Modules enabled for this host.
    # Commented-out modules remain available but are not currently imported.
    imports = [
      self.nixosModules.nixos-hardware
      self.nixosModules.desktop
      self.nixosModules.gaming
      self.nixosModules.nvidia
      self.nixosModules.packages
      self.nixosModules.obsstudio
      self.nixosModules.user-bob
      #self.nixosModules.database
      #self.nixosModules.docker
      self.nixosModules.networking
      #self.nixosModules.aimodels
      #self.nixosModules.nordvpn
      #self.nixosModules.netbird
      self.nixosModules.nix-ld
    ];

    # Make the unstable nixpkgs package set available to every NixOS module
    # imported by this host.
    #
    # In a module, request it as:
    #   { pkgs, pkgs-unstable, ... }:
    #
    # Then use it selectively:
    #   pkgs-unstable.nordvpn
    #   pkgs-unstable.nvtopPackages.full
    #
    # The stable `pkgs` set remains the default for the operating system,
    # NixOS modules, and most packages.
    _module.args.pkgs-unstable = import inputs.nixpkgs-unstable {
      system = "x86_64-linux";

      config = {
        allowUnfree = true;
      };
    };

    # Use systemd-boot as the EFI bootloader.
    boot.loader.systemd-boot.enable = true;

    boot.loader.systemd-boot.configurationLimit = 5;
    /*
    boot.loader.grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
      useOSProber = true;      # detect Windows and other OSes
      # configurationLimit = 10;  # optional: limit menu size
    };
    */

    # Allow NixOS to update the EFI boot entries.
    boot.loader.efi.canTouchEfiVariables = true;

    # Disable PCIe Active State Power Management.
    # This can help with hardware stability or power-management issues.
    boot.kernelParams = [ "pcie_aspm=off"];

    # System timezone and locale.
    time.timeZone = "Europe/Brussels";
    i18n.defaultLocale = "en_US.UTF-8";

    # Allow unfree packages from the stable nixpkgs package set.
    nixpkgs.config.allowUnfree = true;
    #nixpkgs.config.cudaSupport = true;
    #nixpkgs.config.cudaCapabilities = [ "8.6" ];

    #documentation.nixos.enable = false;


    # Enable modern Nix CLI features and flake support.
    nix.settings.experimental-features = [ "nix-command" "flakes" ];
    
    # Automatically update and rebuild this flake once per week.
    # Both stable (`nixpkgs`) and the separate unstable package set
    # (`nixpkgs-unstable`) are updated.
    system.autoUpgrade = {
      enable = true;
      dates = "weekly";
      flake = "/etc/nixos";
      allowReboot = false;  # set true if you want it to reboot automatically after upgrade
      flags = [
        "--update-input" "nixpkgs"
        "--update-input" "nixpkgs-unstable"
        "--update-input" "nix-citizen"
        "--commit-lock-file"   # auto-commits flake.lock after update
      ];
    };


    # Automatically remove unreachable store paths and old generations.
    nix.gc.automatic = true;
    nix.gc.dates = "daily";
    nix.gc.options = "--delete-older-than 10d";

    # Detect identical files in the Nix store and replace them with hard links.
    nix.settings.auto-optimise-store = true;

    # State version: do not change this after initial installation.
    # It controls compatibility behaviour for stateful system configuration.
    system.stateVersion = "25.11";
  };
}
