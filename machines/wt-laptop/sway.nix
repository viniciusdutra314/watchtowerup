{
  config,
  lib,
  pkgs,
  ...
}:

let
  watchtowerTitle = "(^| [-—] |/)(?i:watchtowerup)($|[[:space:]])";
  watchtowerWindow = {
    app_id = "^code$";
    title = watchtowerTitle;
  };
  watchtowerCriteria = ''[app_id="${watchtowerWindow.app_id}" title="${watchtowerWindow.title}"]'';
  portalConfig = {
    default = [ "gtk" ];
    "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
    "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
  };
  swaymsg = "${config.wayland.windowManager.sway.package}/bin/swaymsg";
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
  # Vulkan device 0 is the Intel iGPU; device 1 is the NVIDIA GTX 1650.
  services.voxtype.settings.whisper.gpu_device = 1;

  home.packages = [
    pkgs.brightnessctl
    pkgs.firefox
    pkgs.grim
    pkgs.sway-contrib.grimshot
  ];

  dbus.packages = [ pkgs.gcr_3 ];

  services.gnome-keyring = {
    enable = true;
    components = [ "secrets" ];
  };
  services.mako = {
    enable = true;
    settings."app-name=blueman" = {
      default-timeout = 10000;
      ignore-timeout = true;
    };
  };
  services.polkit-gnome.enable = true;

  # O D-Bus solicita estas unidades ao systemd da sessão no CachyOS.
  xdg.configFile."systemd/user/xdg-desktop-portal-wlr.service".source =
    "${pkgs.xdg-desktop-portal-wlr}/lib/systemd/user/xdg-desktop-portal-wlr.service";
  xdg.configFile."systemd/user/mako.service".source =
    "${config.services.mako.package}/lib/systemd/user/mako.service";

  xdg.desktopEntries.watchtowerup.exec = "${watchtowerLauncher}";

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-wlr
    ];
    config = {
      sway = portalConfig;
      # O portal pode iniciar antes de a sessão importar XDG_CURRENT_DESKTOP.
      common = portalConfig;
    };
  };

  services.swayidle = {
    enable = true;
    systemdTargets = [ "sway-session.target" ];
    timeouts = [
      {
        timeout = 1800;
        command = "${pkgs.systemd}/bin/systemd-ac-power || ${pkgs.systemd}/bin/systemctl suspend";
      }
    ];
  };

  programs.waybar.settings.mainBar = {
    modules-right = lib.mkBefore [ "network" ];
    network = {
      interface = "wl*";
      format-wifi = "<span font_family='Font Awesome 7 Free Solid'></span> {signalStrength}%";
      tooltip-format-wifi = "{essid} · {ipaddr}";
      format-disconnected = "Wi-Fi desconectado";
      on-click = "${pkgs.networkmanagerapplet}/bin/nm-connection-editor";
    };
  };

  wayland.windowManager.sway = {
    extraOptions = [ "--unsupported-gpu" ];
    extraSessionCommands = ''
      export XDG_CURRENT_DESKTOP=sway
      export XDG_SESSION_TYPE=wayland
    '';

    config = {
      keybindings = lib.mkOptionDefault {
        XF86MonBrightnessUp = "exec ${pkgs.brightnessctl}/bin/brightnessctl -c backlight set +5%";
        XF86MonBrightnessDown = "exec ${pkgs.brightnessctl}/bin/brightnessctl -c backlight set 5%-";
      };

      startup = [
        { command = "${pkgs.blueman}/bin/blueman-applet"; }
        { command = "${pkgs.networkmanagerapplet}/bin/nm-applet --indicator"; }
      ];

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
  };
}
