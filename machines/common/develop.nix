{ lib, pkgs, ... }:
{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
  home.sessionVariables.JULIA_NUM_THREADS = "auto";
  home.sessionVariables.JULIA_PROJECT = "@.";
  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.juliaup/bin"
  ];
  home.packages = with pkgs; [
    cmake
    direnv
    elan
    gdb
    gh
    ghc
    git
    git-lfs
    gnumake
    hyperfine
    jujutsu
    just
    lldb
    ninja
    nixd
    nixfmt
    runpodctl
    rustup
    texliveFull
    typst
    uv
    zig
  ];
}
