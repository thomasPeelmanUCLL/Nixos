{ ... }:

{
  flake.nixosModules.nix-ld = { pkgs, ... }: {
    programs.nix-ld.enable = true;
    programs.nix-ld.libraries = with pkgs; [
      openssl
      stdenv.cc.cc.lib
      zlib
      icu
      curl
    ];
  };
}