{ config, lib, pkgs, osConfig ? null, ... }:

let
  iconsDirectory = ../../../assets/icons;
  terminalLauncher = import ./terminal-launcher.nix { inherit pkgs; };
  applyCommand =
    if osConfig != null then
      "/run/wrappers/bin/sudo /run/current-system/sw/bin/nixos-rebuild switch --flake /mnt/wt-core/watchtowerup#${osConfig.networking.hostName}"
    else
      "${config.home.profileDirectory}/bin/home-manager switch --flake /mnt/wt-core/watchtowerup";
in
{
  xdg.desktopEntries = {
    watchtowerup = {
      name = "watchtowerup";
      comment = lib.mkDefault "Editar as configurações locais no VS Code";
      icon = "${iconsDirectory}/watchtowerup.svg";
      exec = lib.mkDefault "${pkgs.vscode}/bin/code --ozone-platform=wayland /mnt/wt-core/watchtowerup";
      categories = [ "Development" ];
      settings.Keywords = "watchtower;watchtowerup;vscode;nix;configuração;";
    };

    wt-home-manager-switch = {
      name = "home-manager";
      comment = if osConfig != null
        then "Aplicar a configuração do NixOS e do Home Manager deste computador"
        else "Aplicar a configuração do usuário neste computador";
      icon = "${iconsDirectory}/home-manager.svg";
      exec = terminalLauncher "home-manager" applyCommand;
      categories = [ "System" ];
      settings.Keywords = "home-manager;switch;nix;aplicar;configuração;";
    };
  };

  programs.fuzzel.settings.main.fields = "filename,name,generic,keywords";
}
