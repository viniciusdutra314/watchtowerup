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

  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings = {
      initial_session = {
        command = "/run/current-system/sw/bin/sway";
        user = "vinicius";
      };
      default_session.command = "${pkgs.greetd}/bin/agreety --cmd /run/current-system/sw/bin/sway";
    };
  };

  hardware.graphics.enable = true;
}
