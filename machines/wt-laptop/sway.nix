{
  config,
  lib,
  pkgs,
  ...
}:

let
  mod = config.wayland.windowManager.sway.config.modifier;
  watchtowerTitle = "(^| [-—] |/)(?i:watchtowerup)($|[[:space:]])";
  watchtowerWindow = {
    app_id = "^code$";
    title = watchtowerTitle;
  };
  watchtowerCriteria = ''[app_id="${watchtowerWindow.app_id}" title="${watchtowerWindow.title}"]'';
  swaymsg = "${pkgs.sway}/bin/swaymsg";
  moveWatchtowerWindow = "move container to workspace number 5";
  openWatchtower = "${pkgs.vscode}/bin/code --ozone-platform=wayland --folder-uri vscode-remote://ssh-remote+wt-devbox/mnt/wt-core/watchtowerup";
  watchtowerLauncher = pkgs.writeShellScript "open-watchtowerup" ''
    if [ -z "$SWAYSOCK" ]; then
      exec ${openWatchtower}
    fi

    if ${swaymsg} --quiet '${watchtowerCriteria} ${moveWatchtowerWindow}, focus'; then
      exit 0
    fi

    exec ${swaymsg} --quiet 'workspace --no-auto-back-and-forth number 5; exec ${openWatchtower} --new-window'
  '';
in
{
  # Use Fedora's swaylock so password authentication uses the host's PAM stack.
  programs.swaylock.package = null;

  xdg.desktopEntries.watchtowerup.exec = "${watchtowerLauncher}";

  xdg.configFile."sway/environment".text = ''
    SWAY_EXTRA_ARGS="$SWAY_EXTRA_ARGS --unsupported-gpu"
  '';
  xdg.configFile."sway/config.d/60-bindings-screenshot.conf".text = ''
    # Os atalhos de captura são definidos em common/desktop/sway.nix.
  '';

  xdg.configFile."sway/config.d/90-swayidle.conf".text = ''
    # A sessão usa o serviço swayidle do Home Manager.
  '';
  xdg.configFile."sway/config.d/90-bar.conf".text = ''
    # A sessão usa a Waybar definida em common/desktop/waybar.nix.
  '';

  xdg.configFile."xdg-desktop-portal/sway-portals.conf".text = ''
    [preferred]
    default=gtk
    org.freedesktop.impl.portal.Screenshot=wlr
    org.freedesktop.impl.portal.ScreenCast=wlr
  '';

  services.swayidle.timeouts = lib.mkAfter [
    {
      timeout = 1800;
      command = "${pkgs.systemd}/bin/systemd-ac-power || ${pkgs.systemd}/bin/systemctl suspend";
    }
  ];

  wayland.windowManager.sway = {
    config = {
      window.commands = [
        {
          # O título pode chegar depois que a janela remota for criada.
          criteria = watchtowerWindow;
          command = moveWatchtowerWindow;
        }
      ];

      output = {
        "eDP-1" = {
          mode = "1920x1080@60Hz";
          position = "0 0";
        };
        "HDMI-A-2" = {
          mode = "1920x1080@144Hz";
          position = "1920 0";
        };
      };
      bindswitches = {
        "lid:on" = {
          locked = true;
          reload = true;
          action = "output eDP-1 disable; output HDMI-A-2 position 0 0";
        };

        "lid:off" = {
          locked = true;
          reload = true;
          action = "output eDP-1 enable; output HDMI-A-2 position 1920 0";
        };
      };

    };

    extraConfig = ''
      set $mod ${mod}
      exec ${pkgs.dbus}/bin/dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=sway

      include '$(/usr/libexec/sway/layered-include "/usr/share/sway/config.d/*.conf" "/etc/sway/config.d/*.conf" "''${XDG_CONFIG_HOME:-$HOME/.config}/sway/config.d/*.conf")'
    '';
  };
}
