# Run with: nix eval --impure --json --file tests/noctalia-desktop.nix
let
  flake = builtins.getFlake (toString ../.);
  lib = flake.inputs.nixpkgs.lib;
  checkHost =
    host:
    let
      home = flake.nixosConfigurations.${host}.config.home-manager.users.ivy;
      settings = builtins.fromTOML (builtins.readFile home.programs.noctalia.settings);
      packages = map lib.getName home.home.packages;
      templates = settings.theme.templates.user;
      otter = builtins.fromTOML (builtins.readFile ../home/desktop/otter/config.toml);
      command = prefix: (lib.findFirst (module: module.prefix == prefix) null otter.modules).cmd;
    in
    assert home.programs.noctalia.enable;
    assert home.programs.noctalia.systemd.enable;
    assert settings.notification.enable_daemon;
    assert !home.services.mako.enable;
    assert !(home.systemd.user.services ? mako);
    assert home.programs.swaylock.enable;
    assert home.services.swayidle.enable;
    assert home.systemd.user.services.desktop-lock.Service.Type == "notify";
    assert !settings.lockscreen.enabled;
    assert !settings.lockscreen.lock_before_suspend;
    assert lib.all (behavior: !behavior.enabled) (builtins.attrValues settings.idle.behavior);
    assert !home.services.gammastep.enable;
    assert settings.nightlight.enabled;
    assert home.programs.vicinae.enable;
    assert home.programs.vicinae.systemd.enable;
    assert home.systemd.user.services.vicinae.Install.WantedBy == [ "graphical-session.target" ];
    assert
      home.systemd.user.services.vicinae.Service.ExecStart
      == [ "${home.programs.vicinae.package}/bin/vicinae server" ];
    assert builtins.elem "vicinae" packages;
    assert builtins.elem "otter-launcher" packages;
    assert builtins.elem "fsel" packages;
    assert command "lock" == "desktop-lock";
    assert command "dnd" == "noctalia msg notification-dnd-toggle";
    assert command "notif" == "noctalia msg panel-open control-center notifications";
    assert home.programs.ghostty.settings.theme == [ "noctalia" ];
    assert home.programs.atuin.settings.theme.name == "noctalia";
    assert home.programs.delta.options.syntax-theme == "noctalia";
    assert home.programs.aerc.extraConfig.ui.styleset-name == "noctalia";
    assert !home.home.file."${home.xdg.configHome}/lazygit/config.yml".enable;
    assert !(home.xdg.configFile ? "ncspot/config.toml");
    assert lib.all (
      name:
      let
        input = lib.removePrefix "$XDG_CONFIG_HOME/" templates.${name}.input_path;
      in
      home.home.file.".config/${input}".enable
    ) (builtins.attrNames templates);
    {
      notifications = "noctalia";
      lockscreen = "swaylock";
      launcher = "vicinae";
      commandPrompt = "otter";
      theming = "noctalia";
    };
in
assert !flake.darwinConfigurations.aspen.config.home-manager.users.ivy.programs.vicinae.enable;
assert !flake.homeConfigurations."ivy@ssh".config.programs.vicinae.enable;
lib.genAttrs [ "alder" "maple" ] checkHost
