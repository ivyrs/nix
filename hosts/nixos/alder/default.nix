{
  config,
  inputs,
  metadata,
  pkgs,
  ...
}:

{
  imports = [
    ./hardware.nix
    inputs.nix-x86-on-aarch64.nixosModules.default

    ../../../modules/hardware/apple-silicon.nix
    ../../../modules/hardware/peripherals.nix

    ../../../modules/system/nix
    ../../../modules/system/nix/nixos.nix
    ../../../modules/system/nix-ld.nix
    ../../../modules/system/nix/cachix.nix
    ../../../modules/system/boot/blahaj.nix

    ../../../modules/users/ivy.nix

    ../../../modules/services/ssh.nix
    ../../../modules/services/sops.nix
    ../../../modules/services/tailscale.nix
    ../../../modules/services/ly.nix

    ../../../modules/desktop/niri.nix
    ../../../modules/desktop/portals.nix
    ../../../modules/desktop/audio.nix
    ../../../modules/desktop/theme.nix

    ../../../modules/system/fonts.nix
    ../../../modules/system/locale.nix

    ../../../modules/system/home-manager.nix
  ];

  home-manager.users.${metadata.user.username}.imports = [
    ./home.nix
    ../../../home
  ];

  networking = {
    hostName = metadata.hosts.alder.name;

    networkmanager = {
      enable = true;
      wifi.backend = "iwd";
    };

    firewall.enable = true;
  };

  services.tailscale.extraSetFlags = [ "--operator=ivy" ];

  # GeoClue needs a per-user agent even for explicitly authorized clients.
  services.geoclue2 = {
    enable = true;
    enableDemoAgent = true;
    enableNmea = false;
    enable3G = false;
    enableCDMA = false;
    enableModemGPS = false;
    submitData = false;
    appConfig.gammastep = {
      isAllowed = true;
      isSystem = true;
    };
  };

  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  zramSwap.enable = true;

  # Asahi's 16 KiB pages select the muvm backend automatically.
  programs.x86-on-arm = {
    enable = true;
    steam.enable = true;
    wine.enable = true;
    # Cap the VM so a game plus a Nix eval can't OOM the whole host.
    memoryMiB = 6144;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  hardware.graphics.enable = true; # provides /run/opengl-driver (Mesa)

  system.stateVersion = "25.11";

  users.users.${metadata.user.username} = {
    extraGroups = [ "kvm" ];
    hashedPasswordFile = config.sops.secrets.ivy-password-hash-alder.path;
  };

  sops.defaultSopsFile = ../../../secrets/alder.yaml;
  sops.secrets = {
    ivy-password-hash-alder.neededForUsers = true;
    aerc-fastmail-password.owner = metadata.user.username;
    gmail-app-password.owner = metadata.user.username;
    ivy-nextcloud-app-password.owner = metadata.user.username;
    icloud-username.owner = metadata.user.username;
    icloud-password.owner = metadata.user.username;
    ivy-soju-pass.owner = metadata.user.username;
    miniflux-api-key.owner = metadata.user.username;
  };

  services.usbmuxd.enable = true;
  environment.systemPackages = with pkgs; [
    libimobiledevice
  ];
}
