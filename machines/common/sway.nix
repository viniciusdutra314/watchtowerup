{ config, lib, pkgs, ... }:

let
  mod = config.wayland.windowManager.sway.config.modifier;
in
{
  home.packages = [ pkgs.nwg-displays ];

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
    package = null;
    systemd.enable = true;

    config = {
      modifier = "Mod4";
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
      output."*".bg = "${../../assets/wallpapers/forest.jpg} fill";

      keybindings = lib.mkOptionDefault {
        "${mod}+q" = "kill";
        "${mod}+Shift+q" = null;
        "${mod}+Shift+p" = "exec swaymsg -t command";
      };
    };
  };
}
