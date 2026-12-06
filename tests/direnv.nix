# Run with: nix eval --impure --json --file tests/direnv.nix
let
  flake = builtins.getFlake (toString ../.);
  lib = flake.inputs.nixpkgs.lib;
  homes = {
    alder = flake.nixosConfigurations.alder.config.home-manager.users.ivy;
    maple = flake.nixosConfigurations.maple.config.home-manager.users.ivy;
    aspen = flake.darwinConfigurations.aspen.config.home-manager.users.ivy;
    ssh = flake.homeConfigurations."ivy@ssh".config;
  };
  check =
    _: home:
    assert home.programs.direnv.enable;
    assert home.programs.direnv.enableZshIntegration;
    assert home.programs.direnv.nix-direnv.enable;
    assert home.xdg.configFile."direnv/lib/hm-nix-direnv.sh".enable;
    assert lib.hasInfix "direnv hook zsh" home.programs.zsh.initContent;
    {
      direnv = true;
      nixDirenv = true;
    };
in
assert builtins.readFile ../.envrc == "use flake\n";
lib.mapAttrs check homes
