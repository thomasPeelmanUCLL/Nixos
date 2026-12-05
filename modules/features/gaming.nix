# Gaming: Steam, GameMode, Star Citizen (nix-citizen), Lutris, Heroic, Bottles.
# The core gaming stack remains on stable nixpkgs.
# `pkgs-unstable` is available for individual packages when needed.
{ inputs, ... }:

{
  flake.nixosModules.gaming = { pkgs, pkgs-unstable, system, inputs, ... }:

  {
    # Enable Steam with remote play, dedicated-server firewall access,
    # and a Gamescope session.
    programs.steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      gamescopeSession.enable = true;
    };

    # Kernel tuning commonly used for games and Wine/Proton.
    boot.kernel.sysctl = {
      # Increases the maximum number of memory-map areas per process.
      # Useful for some games and Proton/Wine workloads.
      "vm.max_map_count" = 1048576;

      # Increases the system-wide file-descriptor limit.
      "fs.file-max" = 524288;

      # ADD: needed for Wine/Proton esync
      "kernel.unprivileged_userns_clone" = 1;
    };

    # Nix cache configuration for nix-citizen.
    # This allows binary substitution for Star Citizen-related packages.
    nix.settings = {
      substituters = [ "https://nix-citizen.cachix.org" ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-citizen.cachix.org-1:lPMkWc2X8XD4/7YPEEwXKKBg+SVbYTVrAaLA2wQTKCo="
      ];
    };

    # Raise per-user open-file limits for gaming and Wine/Proton.
    security.pam.loginLimits = [
      { domain = "*"; type = "hard"; item = "nofile"; value = "1048576"; }
      { domain = "*"; type = "soft"; item = "nofile"; value = "1048576"; }
    ];

    environment.systemPackages = with pkgs; [
      # Star Citizen / RSI Launcher from the nix-citizen flake.
      #inputs.nix-citizen.packages.${system}.rsi-launcher

      rnnoise-plugin
      mangohud
      protonup-ng
      lutris
      heroic
      #beyond-all-reason
      prismlauncher
      lunar-client
      vesktop
    ]
    ++ (with pkgs-unstable; [
        # Packages installed specifically from nixpkgs-unstable.
        # Add only packages you specifically want from unstable.
        # Example:
        # nvtopPackages.full
        inputs.nix-citizen.packages.${system}.rsi-launcher
      ]);
    # Enable GameMode, which can apply performance-oriented optimisations
    # while supported games are running.
    programs.gamemode.enable = true;

    
  };
}
