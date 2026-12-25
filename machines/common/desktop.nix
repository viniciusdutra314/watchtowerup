{ pkgs, ... }:
{
  imports = [
    ./desktop/apps.nix
    ./desktop/commands.nix
    ./desktop/default-apps.nix
    ./desktop/flatpaks.nix
    ./desktop/sway.nix
    ./desktop/waybar.nix
    ./desktop/calendar.nix
    ./desktop/phone.nix
  ];

  home.packages = [ pkgs.comic-mono ];

  gtk = {
    enable = true;
    colorScheme = "dark";
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
  };
}
