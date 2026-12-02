{ pkgs, ... }:
{
  home.packages = with pkgs; [
    _7zz
    bat
    btop
    fastfetch
    imagemagick
    jq
    speedtest-cli
    ncurses
    neovim
    onefetch
    psmisc
    ripgrep
    tmux
    tree
    wget
    yt-dlp
  ];
}
