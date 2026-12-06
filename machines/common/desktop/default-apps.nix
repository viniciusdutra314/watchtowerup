{ ... }:

let
  vlc = [ "org.videolan.VLC.desktop" ];
  defaults = {
    "audio/*" = vlc;
    "video/*" = vlc;
    "application/ogg" = vlc;
    "application/x-ogg" = vlc;
    "application/x-matroska" = vlc;
    "application/xspf+xml" = vlc;
    "application/vnd.apple.mpegurl" = vlc;

    "application/pdf" = [ "org.kde.okular.desktop" ];
    "x-scheme-handler/mailto" = [ "org.mozilla.thunderbird.desktop" ];
    "message/rfc822" = [ "org.mozilla.thunderbird.desktop" ];

    "text/html" = [ "firefox.desktop" ];
    "application/xhtml+xml" = [ "firefox.desktop" ];
    "x-scheme-handler/http" = [ "firefox.desktop" ];
    "x-scheme-handler/https" = [ "firefox.desktop" ];
  };
in
{
  home.sessionVariables.BROWSER = "firefox";

  xdg.mimeApps = {
    enable = true;
    defaultApplications = defaults;
    associations.added = defaults;
  };
}
