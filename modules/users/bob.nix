# User definition for bob.
# This module creates the normal user account, assigns groups,
# and installs user-specific applications.
{ inputs, ... }:

{
  flake.nixosModules.user-bob = { pkgs, pkgs-unstable, ... }: 
  /*
  let
    tmog = inputs.tmog.packages.${pkgs.system}.tmog;
  in
  */
{

    /*
    systemd.user.services.easyeffects = {
      description = "EasyEffects audio effects";
      wantedBy = [ "default.target" ];
      serviceConfig = {
        ExecStart = "${pkgs.easyeffects}/bin/easyeffects --gapplication-service";
        Restart = "on-failure";
      };
    };
    */

    # Smart-card daemon, commonly needed for security keys and card readers.
    services.pcscd.enable = true;

    # Input remapping service for keyboards, mice, and other input devices.
    services.input-remapper.enable = true;   


    users.users.bob = {
      # Create a regular login user with a home directory.
      isNormalUser = true;
      description = "bob";

      # Additional system groups for networking, administration,
      # graphics, peripherals, containers, and NordVPN access.
      extraGroups = [ "networkmanager" "wheel" "video" "openrazer" "docker" "nordvpn" ];

      # Applications installed for this user.
      # Packages listed directly under `with pkgs;` come from stable nixpkgs.
      packages = with pkgs; [
        kdePackages.kate
        thunderbird
        pavucontrol
        vscode
        blender
        davinci-resolve
        digikam
        chatterino2
        gimp3
        #anytype
        brave
        element-desktop
        firefox
        jetbrains.datagrip
        rar
        unrar
        clamav
        ferdium
        #tmog
        forge-mtg
      ] ++ (with pkgs-unstable; [
        # Packages installed specifically from nixpkgs-unstable.
        # Keep this list small so stable remains the default package source.
        # Add unstable-only packages here, for example:
        # ollama
        # quickemu
        libreoffice-stable
      ]);
    };
  };
}
