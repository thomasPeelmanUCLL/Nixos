# Local NordVPN module using the package from nixpkgs-unstable.
# This module avoids importing the entire unstable NixOS module set,
# while still providing the newer NordVPN package and its daemon services.
{ ... }:

{
  flake.nixosModules.nordvpn = { pkgs, pkgs-unstable, ... }:

  {
    # System group used by the NordVPN daemon and its socket.
    users.groups.nordvpn = { };

    # Dedicated system user for the NordVPN daemon.
    users.users.nordvpn = {
      isSystemUser = true;
      group = "nordvpn";
      description = "NordVPN daemon user";
    };

    # Install the NordVPN CLI/GUI from nixpkgs-unstable.
    environment.systemPackages = [
      pkgs-unstable.nordvpn
    ];

    # Kernel modules required for VPN tunnels and WireGuard-based connections.
    boot.kernelModules = [
      "tun"
      "wireguard"
    ];

    # systemd-resolved is required because NordVPN configures DNS through it.
    services.resolved.enable = true;

    # Allow the NordVPN group to change DNS servers through polkit.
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

    # NordVPN system daemon.
    systemd.services.nordvpnd = {
      # Start after networking and the daemon socket are available.
      after = [
        "network-online.target"
        "nordvpnd.socket"
      ];

      requires = [ "nordvpnd.socket" ];

      wants = [ "network-online.target" ];

      wantedBy = [ "default.target" ];

      description = "NordVPN daemon";

      # Networking and VPN-related tools required by the daemon.
      path = with pkgs; [
        e2fsprogs
        iproute2
        libxslt
        nftables
        procps
        wireguard-tools
      ];

      serviceConfig = {
        # NordVPN daemon binary from nixpkgs-unstable.
        ExecStart = "${pkgs-unstable.nordvpn}/bin/nordvpnd";

        # Run the daemon as the bob user and the nordvpn group.
        User = "bob";
        Group = "nordvpn";

        # Required to create and manage VPN network interfaces.
        AmbientCapabilities = [ "CAP_NET_ADMIN" ];
        CapabilityBoundingSet = [ "CAP_NET_ADMIN" ];

        # Allow access to the TUN device used for VPN tunnels.
        DeviceAllow = [ "/dev/net/tun rw" ];

        # Runtime and persistent state directories for the daemon.
        RuntimeDirectory = "nordvpn";
        RuntimeDirectoryMode = "0750";

        StateDirectory = "nordvpn";
        StateDirectoryMode = "0750";

        WorkingDirectory = "/var/lib/nordvpn";

        # Restart the daemon if it exits unexpectedly.
        Restart = "on-failure";
        RestartSec = 5;
        KillMode = "process";

        # Hardening options for the daemon.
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

    # Local Unix socket used to communicate with the NordVPN daemon.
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

    # User-facing NordVPN helper service.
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

    # Relax reverse-path filtering so VPN traffic can work correctly.
    networking.firewall.checkReversePath = "loose";
  };
}