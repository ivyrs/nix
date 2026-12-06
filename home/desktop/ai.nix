{
  pkgs,
  inputs,
  ...
}:

let
  unstable = import inputs.nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in
{
  imports = [ inputs.hermes-agent.homeManagerModules.default ];

  home.packages = [
    inputs.albedo.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
