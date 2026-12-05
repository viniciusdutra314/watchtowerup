{ pkgs, ... }:
{
  programs.sway = {
    enable = true;
    extraPackages = with pkgs; [
      foot
      sway-contrib.grimshot
      swayidle
      swaylock
    ];
  };

  hardware.graphics.enable = true;
}
