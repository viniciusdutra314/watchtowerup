{ lib, pkgs, ... }:
{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
  home.sessionVariables.JULIA_NUM_THREADS = "auto";
  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.juliaup/bin"
  ];
  home.packages = with pkgs; [
    cmake
    direnv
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
    (lib.lowPrio mojo-bin)
    ninja
    nixd
    nixfmt
    runpodctl
    rustup
    texliveFull
    tokei
    typst
    uv
    zig
  ];
}
