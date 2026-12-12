{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  # Keys we pin; everything else in settings.json stays Vesktop's.
  #
  # Not `programs.vesktop.settings`: Vesktop rewrites settings.json on every
  # launch, replacing home-manager's symlink with a regular file, so the next
  # activation backs it up to settings.json.hm-backup and the one after that
  # fails because the backup already exists. Merging into the live file
  # instead keeps it writable and still enforces these keys.
  pinned = {
    # The Asahi GPU driver crashes Vesktop's GPU process (and has taken
    # down the whole machine) under Chromium's hardware-accelerated
    # compositing/video path. Software rendering is slower but stable.
    hardwareAcceleration = false;
  };
  pinnedJson = (pkgs.formats.json { }).generate "vesktop-pinned-settings.json" pinned;
  jq = lib.getExe pkgs.jq;
  unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [ inputs.nixcord.homeModules.nixcord ];

  # Vesktop with Nixcord-managed Vencord. Nixcord links
  # vesktop/settings/settings.json (Vencord's settings) read-only from the
  # store, so plugin/theme toggles made in the app do not persist: set them
  # here. `vesktop.settings` stays empty on purpose so Nixcord leaves
  # Vesktop's own settings.json alone (see `pinned` above).
  programs.nixcord = {
    enable = true;
    discord.enable = false; # no Electron Discord on aarch64-linux anyway
    # Discord's native (Rust) client, with Sunbird for plugins. Sunbird pins
    # its own compatible Phoenix build. No plugins declared here, so Sunbird's
    # plugins.json stays editable in-app (User Settings → Sunbird Settings).
    # Linux only for now: on macOS it also needs the unfree insert-dylib.
    discord.phoenix = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      enable = true;
      sunbird = {
        enable = true;
        # Sunbird's wasmtime needs rustc >= 1.97; 26.05 ships 1.95. Borrow
        # only unstable's toolchain: Sunbird is loaded into Phoenix, so it
        # must link against the same glibc (building it wholly from unstable
        # made Phoenix exit with "GLIBC_2.44 not found").
        package = pkgs.callPackage "${inputs.nixcord}/pkgs/sunbird" {
          rustPlatform = pkgs.makeRustPlatform {
            inherit (unstable) cargo rustc;
          };
        };
      };
    };
    discord.vencord.package = unstable.vencord;
    vesktop = {
      enable = true;
      package = unstable.vesktop;
    };
    config = {
      useQuickCss = true;
      # The CSS files live in vesktop/themes (noctalia writes its own there).
      enabledThemes = [ "discord-system24.css" ];
      # Nixcord writes `enabled = false` for every plugin not listed, which
      # also turns off Vencord's on-by-default ones. Keep the set the live
      # config had (Vencord's own required plugins stay on regardless).
      plugins = {
        crashHandler.enable = true;
        fixDiscordCss.enable = true;
        webContextMenus.enable = true;
        webScreenShareFixes.enable = true;
        webKeybinds = {
          enable = true;
          overrideCommonKeybinds = true;
        };
        noTrack.enable = true;
        settings.enable = true;
        disableDeepLinks.enable = true;
        supportHelper.enable = true;
      };
    };
  };

  home.activation.vesktopSettings = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
    lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      vesktopSettings="${config.xdg.configHome}/vesktop/settings.json"
      run mkdir -p "$(dirname "$vesktopSettings")"
      # A link left by an older generation that managed this file.
      if [ -L "$vesktopSettings" ]; then
        run cp --remove-destination "$(readlink -f "$vesktopSettings")" "$vesktopSettings"
        run chmod u+w "$vesktopSettings"
      fi
      if [ -s "$vesktopSettings" ] && ${jq} -e . "$vesktopSettings" >/dev/null 2>&1; then
        vesktopMerged="$(${jq} -s '.[0] * .[1]' "$vesktopSettings" ${pinnedJson})"
      else
        vesktopMerged="$(cat ${pinnedJson})"
      fi
      if [ -z "''${DRY_RUN:-}" ]; then
        printf '%s\n' "$vesktopMerged" > "$vesktopSettings.tmp"
        mv "$vesktopSettings.tmp" "$vesktopSettings"
      else
        verboseEcho "Would merge ${pinnedJson} into $vesktopSettings"
      fi
      unset vesktopSettings vesktopMerged
    ''
  );
}
