{ pkgs, ... }:
{
  imports = [
    ../common/commands.nix
    ../common/cli.nix
    ../common/git.nix
    ../common/zsh.nix
    ../common/ssh.nix
    ../common/sway.nix
  ];

  home.packages = [ pkgs.firefox ];

  home.username = "vinicius";
  home.homeDirectory = "/home/vinicius";
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;
  news.display = "silent";
}
