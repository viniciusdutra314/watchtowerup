{ config, lib, pkgs, osConfig ? null, ... }:

let
  iconsDirectory = ../../../assets/icons;
  terminalLauncher = import ./terminal-launcher.nix { inherit pkgs; };
  confirmDesktopAction = label: command:
    pkgs.writeShellScript "wt-confirm-action" ''
      choice="$(
        printf '%s\n' "Cancelar" "Confirmar" |
          ${pkgs.fuzzel}/bin/fuzzel \
            --dmenu \
            --prompt "${label}? " \
            --lines 2
      )" || exit 0

      [ "$choice" = "Confirmar" ] || exit 0
      exec ${command}
    '';

  applyCommand =
    if osConfig != null then
      "/run/wrappers/bin/sudo /run/current-system/sw/bin/nixos-rebuild switch --flake /mnt/wt-core/watchtowerup#${osConfig.networking.hostName}"
    else
      "${config.home.profileDirectory}/bin/home-manager switch --flake /mnt/wt-core/watchtowerup";
in
{
  xdg.desktopEntries = {
    wt-shutdown = {
      name = "shutdown";
      icon = "system-shutdown";
      exec = "${confirmDesktopAction "Desligar" "${pkgs.systemd}/bin/systemctl poweroff"}";
      categories = [ "System" ];
      settings.Keywords = "poweroff;shutdown;energia;";
    };

    wt-reboot = {
      name = "reboot";
      icon = "system-reboot";
      exec = "${confirmDesktopAction "Reiniciar" "${pkgs.systemd}/bin/systemctl reboot"}";
      categories = [ "System" ];
      settings.Keywords = "restart;reboot;energia;";
    };

    wt-suspend = {
      name = "suspend";
      icon = "system-suspend";
      exec = "${pkgs.systemd}/bin/systemctl suspend";
      categories = [ "System" ];
      settings.Keywords = "sleep;suspend;energia;";
    };

    wt-logout = {
      name = "logout";
      icon = "system-log-out";
      exec = "${confirmDesktopAction "Sair do Sway" "${pkgs.sway}/bin/swaymsg exit"}";
      categories = [ "System" ];
      settings.Keywords = "logout;sair;energia;";
    };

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
