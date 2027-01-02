{ pkgs, ... }:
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
  home.packages = [
    pkgs.blueman
    pkgs.kdePackages.ark
    pkgs.networkmanagerapplet
  ];
  programs.home-manager.enable = true;

  targets.genericLinux.enable = true; # make GPU acceleration work
  # Mantenha a versão em sincronia com o driver instalado no CachyOS.
  targets.genericLinux.gpu.nvidia = {
    enable = true;
    version = "620.85.02";
    sha256 = "sha256-fk2KHmkMo9S5vVZQ0ZRQuGTvlw600Kizp038uEOV5TQ=";
  };

  # O D-Bus solicita esta unidade ao systemd da sessão.
  xdg.configFile."systemd/user/flatpak-portal.service".source =
    "${pkgs.flatpak}/lib/systemd/user/flatpak-portal.service";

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

  imports = [
    ../common/git.nix
    ../common/desktop.nix
    ./sway.nix
    ../common/zsh.nix
    ../common/ssh.nix
    ../common/develop.nix
    ../common/cli.nix
    ../common/spellchecker.nix
    ./commands.nix
    ./incus.nix
    ../common/games.nix
    ../common/AI.nix
  ];
}
