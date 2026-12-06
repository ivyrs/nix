# Terminal replacements for GUI apps, step 1 of the "everything in a terminal"
# experiment: passwords, XMPP, PDFs, display settings, Syncthing.
#
# `ivy.tui.enable` adds the terminal tools; `ivy.tui.dropGui` (on by default
# when enabled) removes or hides the GUI apps they replace. Modules that own a
# GUI app read `config.ivy.tui.dropGui` themselves.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.ivy.tui;

  # Launch a TUI in its own Ghostty window, matching fsel's terminal_launcher.
  term = "${lib.getExe config.programs.ghostty.package} --gtk-single-instance=false --class=rs.ivy.tui -e";

  # Fuzzy-pick a vault entry and copy one field to the clipboard.
  # `rbw-pick` copies the password; `rbw-pick username`, `rbw-pick totp`, or any
  # custom field name copies that instead. The copy carries the sensitive hint,
  # so cclipd keeps it out of clipboard history, and is cleared after 45 seconds
  # if nothing else has been copied since.
  rbw-pick = pkgs.writeShellApplication {
    name = "rbw-pick";
    runtimeInputs = [
      pkgs.rbw
      pkgs.fzf
      pkgs.wl-clipboard
    ];
    text = ''
      field="''${1:-password}"
      rbw unlocked >/dev/null 2>&1 || rbw unlock

      entry=$(rbw list --fields id,name,user \
        | fzf --delimiter=$'\t' --with-nth=2,3 --prompt="$field> ") || exit 0
      id=$(cut -f1 <<<"$entry")

      case "$field" in
        totp | code) value=$(rbw code "$id") ;;
        password) value=$(rbw get "$id") ;;
        *) value=$(rbw get --field "$field" "$id") ;;
      esac

      printf %s "$value" | wl-copy --sensitive
      echo "copied $field for $(cut -f2 <<<"$entry")" >&2

      (
        sleep 45
        if [ "$(wl-paste --no-newline 2>/dev/null)" = "$value" ]; then
          wl-copy --clear
        fi
      ) >/dev/null 2>&1 &
      disown
    '';
  };

  # Shadow a package's desktop entry so launchers stop listing it.
  hidden = name: {
    inherit name;
    noDisplay = true;
  };
in
{
  options.ivy.tui = {
    enable = lib.mkEnableOption "terminal replacements for GUI apps";

    dropGui = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      defaultText = lib.literalExpression "config.ivy.tui.enable";
      description = "Remove or hide the GUI apps that the terminal tools replace.";
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        assertions = [
          {
            assertion = pkgs.stdenv.hostPlatform.isLinux;
            message = "ivy.tui targets Wayland on Linux (wl-clipboard, Ghostty graphics)";
          }
        ];

        home.packages = [
          rbw-pick
          pkgs.tdf # PDF viewer over the kitty graphics protocol (Ghostty)
          pkgs.chafa # images in any terminal
        ];

        # PDFs open in tdf. EPUBs stay on zathura: tdf only reads PDFs.
        xdg.desktopEntries.tdf = {
          name = "tdf";
          genericName = "PDF Viewer";
          exec = "${term} ${lib.getExe pkgs.tdf} %f";
          mimeType = [ "application/pdf" ];
          noDisplay = true;
        };
        xdg.mimeApps.defaultApplications."application/pdf" = lib.mkForce [ "tdf.desktop" ];
      }

      (lib.mkIf cfg.dropGui {
        # Outputs are declared in niri/settings.kdl; inspect with `niri msg outputs`.
        # wdisplays is installed by otter, so hide it rather than remove it.
        xdg.desktopEntries."network.cycles.wdisplays" = hidden "wdisplays";

        # Syncthing is declared in files/syncthing.nix; use `syncthing cli`.
        xdg.desktopEntries.syncthing-ui = hidden "Syncthing Web UI";
      })
    ]
  );
}
