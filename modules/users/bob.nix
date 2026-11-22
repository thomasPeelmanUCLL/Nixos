# User definition for bob.
{ inputs, ... }:

{
  flake.nixosModules.user-bob = { pkgs, ... }: 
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

    services.pcscd.enable = true;

    services.input-remapper.enable = true;   


    users.users.bob = {
      isNormalUser = true;
      description = "bob";
      extraGroups = [ "networkmanager" "wheel" "video" "openrazer" "docker" "nordvpn" ];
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
        anytype
        #brave
        element-desktop
        firefox
        jetbrains.datagrip
        rar
        unrar
        clamav
        libreoffice-stable
        ferdium
        #tmog
        forge-mtg
        nordvpn
      ];
    };
  };
}
