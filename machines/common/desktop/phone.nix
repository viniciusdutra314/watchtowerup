{ config, ... }:
{
  services.kdeconnect = {
    enable = true;
    indicator = true;
  };

  xdg.dataFile = {
    "icons/hicolor/scalable/apps/kdeconnectindicator.svg".source =
      "${config.services.kdeconnect.package}/share/icons/hicolor/scalable/apps/kdeconnectindicator.svg";
    "icons/hicolor/scalable/apps/kdeconnectindicatordark.svg".source =
      "${config.services.kdeconnect.package}/share/icons/hicolor/scalable/apps/kdeconnectindicatordark.svg";
  };
}
