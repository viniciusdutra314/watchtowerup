{ config, pkgs, ... }:
{
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config = {
    nvidia.acceptLicense = true;
    permittedInsecurePackages = [
      "firefox-esr-140-bin-unwrapped-140.17.0esr"
    ];
  };
  news.display = "silent";
  home.username = "vinicius";
  home.homeDirectory = "/home/vinicius";
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;

  targets.genericLinux.enable = true; # make GPU acceleration work
  # Mantenha a versão em sincronia com o driver instalado no Fedora.
  targets.genericLinux.gpu.nvidia = {
    enable = true;
    version = "620.70.06";
    sha256 = "sha256-KRGOOr0IwHVZvMo9nHYjjQOUkK8DYqLlvPy+cgSv1LE=";
  };

  home.file = let
    calculator = {
      source = ../../scripts/overenginerring-calculator.py;
      executable = true;
    };
  in {
    ".local/bin/over-engineering-calculator" = calculator;
    ".local/bin/overenginerring-calculator" = calculator;
  };

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.juliaup/bin"
  ];

  home.packages = [ pkgs.flatpak ];

  imports = [
    ../common/git.nix
    ../common/sway.nix
    ./sway.nix
    ../common/zsh.nix
    ../common/ssh.nix
    ../common/develop.nix
    ../common/cli.nix
    ./commands.nix
  ];
}
