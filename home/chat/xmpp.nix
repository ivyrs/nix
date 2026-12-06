{
  config,
  lib,
  pkgs,
  ...
}:
{
  home.packages = [ pkgs.profanity ] ++ lib.optional (!config.ivy.tui.dropGui) pkgs.gajim;
}
