{ inputs, pkgs, ... }:
{
  programs.vicinae = {
    enable = true;
    package = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.vicinae;
    systemd.enable = true;
  };
}
