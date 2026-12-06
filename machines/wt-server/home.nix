{ pkgs, ... }:
{
  imports = [
    ../common/cli.nix
    ../common/spellchecker.nix
    ../common/git.nix
    ../common/zsh.nix
    ../common/ssh.nix
    ../common/desktop.nix
  ];

  home.packages = [ pkgs.firefox ];

  home.username = "vinicius";
  home.homeDirectory = "/home/vinicius";
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;
  news.display = "silent";
}
