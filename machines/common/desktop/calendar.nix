{ pkgs, ... }:
let
  eds = pkgs.evolution-data-server-gtk4;
in
{
  home.packages = [
    pkgs.gnome-calendar
    eds
  ];

  dbus.packages = [
    pkgs.gnome-calendar
    eds
  ];

  systemd.user.packages = [
    eds
  ];
}