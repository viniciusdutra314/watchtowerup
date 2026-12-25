{ pkgs, ... }:
{
  home.packages = [
    pkgs.qownnotes 
    pkgs.gimp
  ];

  programs.vscode = {
    enable = true;
    package = pkgs.vscode;
    mutableExtensionsDir = true;
  };
  programs.ghostty = {
    enable = true;
    package = pkgs.ghostty;
    enableZshIntegration = true;
    settings = {
      background-opacity = 0.95;
      window-inherit-working-directory = false;
      font-size = 18;
      term = "xterm-256color";
    };
  };
}
