# System-wide packages.
# Packages in the first list come from stable nixpkgs.
# Packages appended through `pkgs-unstable` come from nixos-unstable.
{ ... }:

{
  flake.nixosModules.packages = { pkgs, pkgs-unstable, ... }:

  {
    # WinBox with firewall access for MikroTik router discovery.
    programs.winbox = {
      enable = true;
      openFirewall = true; # Required for auto-discovering MikroTik routers
    };

    # Enable direnv for per-directory development environments.
    programs.direnv.enable = true;

    # Udev rules and support for Razer peripherals.
    services.udev.packages = [ pkgs.openrazer-daemon ];
    hardware.openrazer.enable = true;

    programs.nh = {
      enable = true;
      flake = "/home/bob/Desktop/project/Nixos";   # sets NH_FLAKE for you
      clean.enable = true;             # optional: automatic garbage collection
      clean.extraArgs = "--keep-since 4d --keep 3";
    };
    
    environment.systemPackages = with pkgs; [
      # CLI essentials
      wget
      git
      vim

      # System inspection
      pciutils
      lm_sensors
      libva-utils
      mesa-demos
      fastfetch

      # Nix tooling
      nil
      nixfmt

      # rebuild using nh os switch /etc/nixos
      

      # Desktop utilities
      baobab
      dysk


      vlc
      mpv

      

      remmina      # all-in-one GUI
      terminator   # split terminal
      tmux         # terminal multiplexer
      zellij       # modern tmux alternative
      lftp         # SFTP/FTP CLI

      btop

      termius

      easyeffects

      traceroute
      tcpdump
      wireshark

      # ryzer
      polychromatic

      php

      bottles
    ]
    ++ (with pkgs-unstable; [
        # Packages installed specifically from nixpkgs-unstable.
        # GPU monitoring from unstable
        # NOTE: `nvtop` is not a valid package name in current nixpkgs.
        # The package attribute is `nvtopPackages.full`.
        # This existing entry is preserved unchanged because this commit
        # only adds documentation.
        nvtop
      ]);
  };
}
