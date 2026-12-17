{ config, pkgs, ... }:
{
  system.nixos.tags = [ "desktop" ];
  systemd.defaultUnit = "graphical.target";
  environment.sessionVariables.DICPATH = config.home-manager.users.vinicius.home.sessionVariables.DICPATH;

  home-manager.backupFileExtension = "hm-backup";
  home-manager.users.vinicius = {
    imports = [ ../common/desktop.nix ];
    wayland.windowManager.sway.package = null;
    home.packages = [
      pkgs.firefox
      pkgs.kdePackages.dolphin
    ];
    xdg.mimeApps = {
      defaultApplications."inode/directory" = [ "org.kde.dolphin.desktop" ];
      associations.added."inode/directory" = [ "org.kde.dolphin.desktop" ];
    };
  };

  services.flatpak.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  programs.sway = {
    enable = true;
    extraPackages = with pkgs; [
      foot
      sway-contrib.grimshot
      swayidle
    ];
  };

  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings = {
      initial_session = {
        command = "/run/current-system/sw/bin/sway";
        user = "vinicius";
      };
      default_session.command = "${pkgs.greetd}/bin/agreety --cmd /run/current-system/sw/bin/sway";
    };
  };

  hardware.graphics.enable = true;
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;
}
