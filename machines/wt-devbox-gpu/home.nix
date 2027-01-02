{ pkgs, ... }:
{
  imports = [ ../common/devboxes.nix ];

  home.packages = [ pkgs.nvtop ];
}
