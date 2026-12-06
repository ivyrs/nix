# Alder imports this profile; the local Lark input is pinned in flake.lock.
{
  config,
  inputs,
  pkgs,
  ...
}:
let
  larkPackage = inputs.lark.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [ inputs.lark.homeManagerModules.default ];

  services.lark = {
    enable = true;
    package = larkPackage;
    # replace with sops
    environmentFile = "${config.xdg.configHome}/lark/environment";
    settings = {
      output = "default";
      # Mirrors the plugins from the handwritten ~/.config/lark/config.toml,
      # using the packaged launchers instead of the dev checkout's scripts.
      plugin = [
        {
          name = "local";
          enabled = true;
          exec = [ "${larkPackage}/bin/lark-source-local" ];
          config = {
            music_dir = "~/media/music";
          };
        }
        {
          name = "mpris";
          enabled = true;
          exec = [ "${larkPackage}/bin/lark-frontend-mpris" ];
        }
        {
          name = "navidrome";
          enabled = true;
          exec = [ "${larkPackage}/bin/lark-source-navidrome" ];
          config = {
            url = "https://music.moose-amberjack.ts.net";
            username = "ivy";
            password_env = "NAVIDROME_PASSWORD";
          };
        }

        {
          name = "teal";
          enabled = true;
          exec = [ "${larkPackage}/bin/lark-frontend-teal" ];
          config = {
            identifier = "ivyro.se";
            password_env = "TEAL_APP_PASSWORD";
          };
        }
        {
          name = "mpd";
          enabled = true;
          exec = [ "${larkPackage}/bin/lark-frontend-mpd" ];
          config = {
            host = "127.0.0.1";
            port = 6600;
          };
        }
      ];
    };
  };

  # Preserve the working, unmanaged rmpc config and all other music applications.
  home.packages = [ inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.rmpc ];
}
