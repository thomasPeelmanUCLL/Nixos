# Local NordVPN module using the package from nixpkgs-unstable.
{ ... }:

{
  flake.nixosModules.nordvpn = { pkgs, pkgs-unstable, ... }: {
    users.groups.nordvpn = { };

    users.users.nordvpn = {
      isSystemUser = true;
      group = "nordvpn";
      description = "NordVPN daemon user";
    };

    environment.systemPackages = [
      pkgs-unstable.nordvpn
    ];

    boot.kernelModules = [
      "tun"
      "wireguard"
    ];

    services.resolved.enable = true;

    security.polkit = {
      enable = true;

      extraConfig = ''
        polkit.addRule(function(action, subject) {
          if (action.id == "org.freedesktop.resolve1.set-dns-servers"
              && subject.isInGroup("nordvpn")) {
            return polkit.Result.YES;
          }
        });
      '';
    };

    systemd.services.nordvpnd = {
      after = [
        "network-online.target"
        "nordvpnd.socket"
      ];

      requires = [ "nordvpnd.socket" ];

      wants = [ "network-online.target" ];

      wantedBy = [ "default.target" ];

      description = "NordVPN daemon";

      path = with pkgs; [
        e2fsprogs
        iproute2
        libxslt
        nftables
        procps
        wireguard-tools
      ];

      serviceConfig = {
        ExecStart = "${pkgs-unstable.nordvpn}/bin/nordvpnd";
        User = "bob";
        Group = "nordvpn";

        AmbientCapabilities = [ "CAP_NET_ADMIN" ];
        CapabilityBoundingSet = [ "CAP_NET_ADMIN" ];

        DeviceAllow = [ "/dev/net/tun rw" ];

        RuntimeDirectory = "nordvpn";
        RuntimeDirectoryMode = "0750";

        StateDirectory = "nordvpn";
        StateDirectoryMode = "0750";

        WorkingDirectory = "/var/lib/nordvpn";

        Restart = "on-failure";
        RestartSec = 5;
        KillMode = "process";
        NoNewPrivileges = true;
        NonBlocking = true;
        ProtectControlGroups = true;
        ProtectSystem = "strict";
        ReadWritePaths = [ "/tmp" ];
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
      };
    };

    systemd.sockets.nordvpnd = {
      wantedBy = [ "sockets.target" ];

      description = "NordVPN Daemon Socket";

      listenStreams = [ "/run/nordvpn/nordvpnd.sock" ];

      partOf = [ "nordvpnd.service" ];

      socketConfig = {
        SocketUser = "bob";
        SocketGroup = "nordvpn";
        SocketMode = "0660";
        DirectoryMode = "0750";
        NoDelay = true;
      };
    };

    systemd.user.services.norduserd = {
      after = [ "network-online.target" ];
      wantedBy = [ "default.target" ];
      wants = [ "network-online.target" ];

      description = "NordUserD Service";

      serviceConfig = {
        ExecStart = "${pkgs-unstable.nordvpn}/bin/norduserd";
        NonBlocking = true;
        Restart = "on-failure";
      };
    };

    networking.firewall.checkReversePath = "loose";
  };
}