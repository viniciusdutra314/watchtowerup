{ ankiMcpServer, pkgs, ... }:
{
  home.packages = [
    (pkgs.anki.withAddons [
      pkgs.ankiAddons.review-heatmap
      ankiMcpServer
    ])
  ];
}
