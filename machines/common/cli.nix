{ pkgs, ... }:
{
  home.packages = with pkgs; [
    bat
    broot
    btop
    duf
    dust
    eza
    fastfetch
    imagemagick
    jq
    speedtest-cli
    ncurses
    neovim
    onefetch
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
