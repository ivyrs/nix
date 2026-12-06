{
  lib,
  pkgs,
  inputs,
  ...
}:

{
  programs.vesktop = {
    enable = true;
    package = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.vesktop;
    settings = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      # The Asahi GPU driver crashes Vesktop's GPU process (and has taken
      # down the whole machine) under Chromium's hardware-accelerated
      # compositing/video path. Software rendering is slower but stable.
      hardwareAcceleration = false;
    };
  };
}
