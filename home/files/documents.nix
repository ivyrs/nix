{
  config,
  lib,
  pkgs,
  ...
}:
{
  home.packages = lib.optional (!config.ivy.tui.dropGui) pkgs.sioyek ++ [
    pkgs.typst
    pkgs.pandoc
    pkgs.imagemagick # for obsidian typst pdf plugin
  ];
}
