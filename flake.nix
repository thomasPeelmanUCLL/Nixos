{
  # Top-level flake description.
  description = "Frederick's NixOS system";

  # External dependencies used by this NixOS configuration.
  inputs = {
    # Stable NixOS base.
    # This provides the operating system, NixOS modules, and the default `pkgs`
    # package set used throughout the configuration.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    # Separate unstable nixpkgs package set.
    # This is intentionally independent from the stable system base.
    # Use it selectively through `pkgs-unstable.<package>` in NixOS modules.
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";


  #all for nix-citizen and nix-gaming
    # Star Citizen / RSI Launcher packaging.
    nix-citizen.url = "github:LovingMelody/nix-citizen";

    # Gaming-related packages and dependencies.
    nix-gaming.url = "github:fufexan/nix-gaming";

    # Reuse this flake's nix-gaming input inside nix-citizen,
    # preventing a duplicate nix-gaming dependency.
    nix-citizen.inputs.nix-gaming.follows = "nix-gaming";

    # Personal tmog package/module.
    tmog.url = "github:thomasPeelmanUCLL/nixos-tmog";


    # Provides the modular flake structure used by this repository.
    flake-parts = {
      url = "github:hercules-ci/flake-parts";

      # Reuse the stable nixpkgs input for flake-parts' nixpkgs-lib dependency.
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    # Automatically discovers and imports every `.nix` file under `./modules`.
    import-tree.url = "github:vic/import-tree";
  };

  # Flake outputs.
  # `inputs` is passed into flake-parts so modules can access flake inputs,
  # including `nixpkgs-unstable`.
  outputs = inputs@{ flake-parts, import-tree, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      # Supported system architecture for this configuration.
      systems = [ "x86_64-linux" ];

      # Automatically load all modules below `./modules`.
      # Each module defines a named output such as `flake.nixosModules.<name>`.
      imports = [ (import-tree ./modules) ];

    
  };
}
