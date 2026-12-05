
{ pkgs, ... }:

let
  iconsDirectory = ../../assets/icons;
  calculatorIcon = pkgs.runCommand "over-engineering-calculator.png" {
    nativeBuildInputs = [ pkgs.librsvg ];
  } ''
    rsvg-convert --output "$out" ${iconsDirectory}/over-engineering-calculator.svg
  '';

  terminalLauncher = import ../common/terminal-launcher.nix { inherit pkgs; };

  confirm = label: command:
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
in
{
  imports = [ ../common/commands.nix ];

  programs.vscode.profiles.default.extensions = [
    pkgs.vscode-extensions.ms-vscode-remote.remote-ssh
  ];

  xdg.desktopEntries = {
    watchtower-mount = {
      name = "watchtower-mount";
      comment = "Montar os discos locais ou os compartilhamentos NFS da Watchtower";
      icon = "${pkgs.adwaita-icon-theme}/share/icons/Adwaita/scalable/devices/drive-harddisk.svg";
      exec = terminalLauncher "watchtower-mount"
        "/usr/bin/pkexec --disable-internal-agent ${pkgs.python3}/bin/python3 -I ${../../scripts/watchtower-mount.py}";
      categories = [ "System" ];
    };

    over-engineering-calculator = {
      name = "over-engineering-calculator";
      comment = "Calcular em quanto tempo uma automação se paga";
      icon = "${calculatorIcon}";
      exec = terminalLauncher "over-engineering-calculator"
        "${pkgs.python3}/bin/python3 ${../../scripts/overenginerring-calculator.py}";
      categories = [ "Utility" "Calculator" ];
      settings.Keywords = "calculadora;calculator;engenharia;automação;overengineering;";
    };

    watchtowerup.comment = "Editar configurações no VS Code · vinicius@wt-devbox · workspace 5";

    wt-shutdown = {
      name = "shutdown";
      icon = "system-shutdown";
      exec = "${confirm "Desligar" "${pkgs.systemd}/bin/systemctl poweroff"}";
      categories = [ "System" ];
      settings.Keywords = "poweroff;shutdown;energia;";
    };

    wt-reboot = {
      name = "reboot";
      icon = "system-reboot";
      exec = "${confirm "Reiniciar" "${pkgs.systemd}/bin/systemctl reboot"}";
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
      exec = "${confirm "Sair do Sway" "${pkgs.sway}/bin/swaymsg exit"}";
      categories = [ "System" ];
      settings.Keywords = "logout;sair;energia;";
    };
  };

}
