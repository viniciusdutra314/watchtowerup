{ pkgs, ... }:
{
  imports = [ ./neovim.nix ];

  home.packages = with pkgs; [
    bat
    broot
    btop
    duf
    dust
    lsd
    fastfetch
    imagemagick
    jq
    speedtest-cli
    ncurses
    onefetch
    ouch
    tokei
    psmisc
    ripgrep
    sshfs
    tmux
    tlrc
    tree
    wget
    yt-dlp
  ];
}
