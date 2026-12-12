{
  inputs,
  pkgs,
  ...
}:

let
  unstable = import inputs.nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in
{
  # https://albedo.sh/docs/home-manager.html
  imports = [ inputs.albedo.homeModules.default ];

  programs.albedo.enable = true;

  # Not on darwin yet: the module sets launchd.agents.<name>.restartTriggers,
  # which home-manager release-26.05 doesn't have.
  # (albedo is tested against home-manager master)
  services.albedo.enable = pkgs.stdenv.hostPlatform.isLinux;

  # Herdr desktop (https://herdr.dev) plus herdr-core (`hc`), which keeps its terminals alive.
  home.packages = [
    inputs.albedo.packages.${pkgs.stdenv.hostPlatform.system}.default
    (unstable.callPackage ../../pkgs/t3-code-nightly.nix { })
    unstable.claude-code
    unstable.codex
    unstable.antigravity-cli
    # (pkgs.callPackage ../../pkgs/polytoken.nix { })
  ]
  ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux (
    let
      herdr-core = pkgs.callPackage ../../pkgs/herdr-core.nix { };
    in
    [
      herdr-core
      (pkgs.callPackage ../../pkgs/herdr-app.nix { inherit herdr-core; })
    ]
  );

  services.albedo.web = {
    enable = pkgs.stdenv.hostPlatform.isLinux;
    port = 4317;
  };
}
