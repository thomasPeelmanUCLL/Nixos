{ ... }:

{
  flake.nixosModules.netbird = { pkgs, ... }: {

    services.netbird.enable = true;
    environment.systemPackages = [ pkgs.netbird-ui ];

    services.netbird.clients.default.login = {
      enable = true;
      setupKeyFile = "/home/bob/Desktop/keys/netbird-setup-key.txt";
   
    };

  };
}