{ config, lib, pkgs, ... }:

let
  mod = config.wayland.windowManager.sway.config.modifier;
in
{
  home.packages = with pkgs; [
    flameshot
    nwg-displays
    wl-clipboard
    woomer
  ];

  home.sessionVariables.GTK_IM_MODULE = "simple"; # make ~ work in ghostty

  services.voxtype = {
    enable = true;
    package = pkgs.voxtype-vulkan;
    loadModels = [ "medium" ];
    environment.ALSA_PLUGIN_DIR = "${pkgs.pipewire}/lib/alsa-lib";
    settings = {
      state_file = "auto";
      hotkey.enabled = false;
      osd.enabled = false;
      audio.max_duration_secs = 600; # default of 60s cuts off long dictation
      whisper = {
        model = "medium";
        language = [ "pt" "en" ];
      };
    };
  };

  programs.fuzzel = {
    enable = true;

    settings = {
      main = {
        "icons-enabled" = true;
        width = 45;
        lines = 10;
        "horizontal-pad" = 16;
        "vertical-pad" = 12;
        "inner-pad" = 10;
        "line-height" = 22;
        border-radius = 12;
      };

      colors = {
        background = "1e1e2ee6";
        text = "cdd6f4ff";
        prompt = "89b4faff";
        placeholder = "6c7086ff";
        input = "cdd6f4ff";
        match = "f9e2afff";
        selection = "313244ff";
        "selection-text" = "cdd6f4ff";
        "selection-match" = "f38ba8ff";
        border = "89b4faff";
      };

      border = {
        width = 2;
      };
    };
  };
  wayland.windowManager.sway = {
    enable = true;
    systemd.enable = true;

    config = {
      modifier = "Mod4";
      terminal = "ghostty";
      menu = "${pkgs.fuzzel}/bin/fuzzel";
      workspaceLayout = "tabbed";
      focus.wrapping = "workspace";
      window = {
        titlebar = false;
        border = 3;
        hideEdgeBorders = "--i3 both";
      };
      gaps = {
        smartBorders = "on";
        smartGaps = "on";
      };
      input."type:keyboard".xkb_layout = "br";
      output."*".bg = "${../../../assets/wallpapers/forest.jpg} fill";

      assigns = {
        "1" = [
          { app_id = "^(org\\.mozilla\\.)?firefox$"; }
        ];
        "10" = [
          { app_id = "org.telegram.desktop"; }
          { app_id = "com.rtosta.zapzap"; }
          { app_id = "spotify"; }
        ];
      };

      startup = map (command: { inherit command; }) [
        "firefox"
        "flatpak run org.telegram.desktop"
        "flatpak run com.rtosta.zapzap"
      ];

      keybindings = lib.mkOptionDefault {
        "XF86AudioLowerVolume" = "exec ${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
        "XF86AudioRaiseVolume" = "exec ${pkgs.wireplumber}/bin/wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+";
        "${mod}+F2" = "exec ${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
        "${mod}+F3" = "exec ${pkgs.wireplumber}/bin/wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+";
        "--no-repeat ${mod}+Shift+m" = "exec ${pkgs.pulseaudio}/bin/pactl set-source-mute @DEFAULT_SOURCE@ toggle";
        "--no-repeat ${mod}+Shift+v" = "exec --no-startup-id ${lib.getExe config.services.voxtype.package} record toggle";
        "${mod}+Return" = "exec env GTK_IM_MODULE=simple ghostty --gtk-single-instance=false";
        "${mod}+q" = "kill";
        "${mod}+Shift+q" = null;
        "Print" = "exec flameshot gui";
        "Alt+Print" = "exec grimshot save active";
        "Ctrl+Print" = "exec grimshot save area";
        "${mod}+z" = "exec woomer";
        "${mod}+Shift+p" = "exec swaymsg -t command";
      };
    };
  };
}
