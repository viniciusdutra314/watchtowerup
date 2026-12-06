
{ pkgs, ... }:

let
  iconsDirectory = ../../assets/icons;
  calculatorIcon = pkgs.runCommand "over-engineering-calculator.png" {
    nativeBuildInputs = [ pkgs.librsvg ];
  } ''
    rsvg-convert --output "$out" ${iconsDirectory}/over-engineering-calculator.svg
  '';

  terminalLauncher = import ../common/desktop/terminal-launcher.nix { inherit pkgs; };
in
{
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
  };

}
