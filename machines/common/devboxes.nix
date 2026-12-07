{ ... }:
{
  imports = [
    ./git.nix
    ./zsh.nix
    ./develop.nix
    ./cli.nix
    ./AI.nix
  ];
  nixpkgs.config.allowUnfree = true;
  news.display = "silent";
  home.username = "vinicius";
  home.homeDirectory = "/home/vinicius";
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;
  targets.genericLinux.enable = true;
}
