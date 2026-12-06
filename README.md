# ivy's Nix Configuration

NixOS desktop hosts, the Aspen nix-darwin host, and reusable Home Manager
modules. Host service lists remain explicit; shared system capabilities live
under `modules/`, and user applications and dotfiles live under `home/`.

Server infrastructure (Elm, Houseplants) lives in a separate flake,
[hp-nix](https://codeberg.org/houseplants/nix), which depends on this repo's
`homeModules` for its home-manager profile. Yew and Scarecrow were
decommissioned rather than migrated.

## Hosts

| Host | Platform | Purpose |
| --- | --- | --- |
| Alder | aarch64 Linux | Asahi desktop |
| Maple | x86_64 Linux | Desktop |
| Aspen | aarch64 Darwin | macOS desktop |
| installer | x86_64 Linux | Installation ISO |

## Local Workflow

- `just build` builds for the current hostname and platform.
- `just switch` builds and activates for the current hostname and platform.
- `just build aspen` and `just switch aspen` explicitly select a host.
- `just check` evaluates the flake and builds checks for the current platform.
- `just fmt` formats the configuration.
- `just update` explicitly updates the flake lock.

Direnv loads the flake dev shell (`just` and `nil`) when entering this checkout.
After activating the Home Manager configuration and opening a new shell, run
`direnv allow` once here. nix-direnv caches the environment; `.direnv/` stays
untracked. Review and allow `.envrc` changes explicitly. Without direnv, use
`nix develop` instead.

Build and switch require `nh`; the configured hosts install it after initial
activation. Initial macOS bootstrap still requires an existing Nix installation
and nix-darwin's bootstrap procedure, explicitly selecting `#aspen`.

Alder additionally requires its local `/etc/nixos/asahi-firmware` directory.
Its build/switch recipes pass `--impure`; a full firmware-dependent build cannot
be performed on another machine merely by adding that flag. Apple firmware must
not be published. **Alder currently enables an automatic Cachix store uploader**
in `modules/system/nix/cachix.nix`. Review/disable uploads before firmware builds;
cache downloads do not require the uploader. Removing the declaration without
activating a new configuration does not stop an already running uploader.

## SSH-only Home Manager

`homeConfigurations."ivy@ssh"` is a standalone x86_64 Linux home for the existing
`ivy` account at `/home/ivy`, intended for SSH access on an otherwise unmanaged
server. It reuses the shell, Git/Lazygit, tmux, and core Neovim modules without
importing desktop applications or services. Git signing is off by default; no
private keys or secrets are deployed.

With Nix installed, run these commands **as ivy on the server**, from this checkout:

```sh
nix build '.#homeConfigurations."ivy@ssh".activationPackage'
./result/activate
```

For subsequent updates, run `home-manager switch --flake '.#ivy@ssh'`.
Activation manages only the user's home: it does not create the account, configure
sshd/authorized keys, or change the login shell. Start `zsh` explicitly, or ask the
server administrator to configure it as the account's login shell. Existing
conflicting dotfiles must be moved aside or backed up before activation.

The output name is a profile label, not a required hostname. Adjust `home/ssh.nix`
if the account's actual home directory differs. The existing `just build` and
`just switch` recipes remain system-only.

## Launchers

`Mod+D` toggles Vicinae, installed from the existing pinned unstable Nixpkgs.
Home Manager starts its server with `graphical-session.target`; Niri only toggles
it, so there is no duplicate startup process. Check it with
`systemctl --user status vicinae` or `journalctl --user -u vicinae`.

Otter remains on `Mod+/` with its custom commands and TUI tools. fsel stays
available through Otter, and `Mod+Ctrl+V` still opens the existing clipboard
history. Noctalia and swaylock/swayidle are unchanged. No extensions are installed
automatically; browse them in Vicinae and review their permissions before use.

## Screen locking

Linux desktops use swaylock and swayidle independently of Noctalia. `Super+Alt+L`
and Otter's `lock` command run `desktop-lock`. Idle locks after 300 seconds and
powers monitors off after 400 seconds; activity powers them back on. Suspend
locks first, with no automatic idle suspend. The locker uses the login password
through the PAM service in `modules/desktop/niri.nix`.

After switching, test a manual lock/unlock (including an incorrect password),
`loginctl lock-session`, idle screen-off/wake, and suspend/resume. Keep a second
TTY available for recovery during the first check. Noctalia's lockscreen and
idle actions are disabled; its remaining shell features are unchanged.
The locker uses `~/media/images/wp-new/dark/wallhaven-qrp9ql.png` as a static
wallpaper, with a translucent Gruvbox indicator and no keyboard-layout label.
Change `programs.swaylock.settings.image` to select another image; a missing
image falls back to the dark solid background.
The locker runs in `desktop-lock.service`, not Otter's terminal. Its readiness
notification lets suspend wait until the lock is established. Check failures with
`journalctl --user -u desktop-lock.service`. Noctalia's mutable
`~/.local/state/noctalia/settings.toml` can override the declarative idle flags;
existing saved lock/screen-off actions must also be disabled when migrating.
Standalone users of `homeModules.lock` must configure swaylock PAM themselves.

## Media keys

Niri's play/pause, next, and previous keys call playerctl directly, including
while locked. Selection prefers Musikcube, then ncspot, then Feishin, then other
MPRIS players (for example Chromium); Firefox is excluded as before. When more
than one music app is open this is a fixed priority, not last-used selection.
Noctalia's media widget is separate and unchanged.

## Notifications

Noctalia owns application notifications, do-not-disturb, and notification history.
Otter remains the command interface; swaylock/swayidle still own screen locking.
The Claude notification filter in Noctalia keeps matching notifications out of history.

- `Mod+Shift+N` / Otter `dnd`: toggle Noctalia do-not-disturb.
- `Mod+BackSpace` / `Mod+Shift+BackSpace`: dismiss all active popups without clearing history.
- `Mod+Ctrl+N` / Otter `notif`: open Noctalia's notification history.

After switching, check `systemctl --user status noctalia` and send a test with
`notify-send "Noctalia" "Notifications are working"`. Test DND and history too.
Mako should no longer be running. If notifications are missing, check
`~/.local/state/noctalia/settings.toml` for a saved `notification.enable_daemon`
override; it must not override the declared `true`. Saved Mako history is not migrated.

Noctalia also owns app theming and night light again. Generated app theme files
must remain writable; Home Manager installs the templates and theme includes,
not the generated output. Run the desktop regression assertions with
`nix eval --impure --json --file tests/noctalia-desktop.nix`.

## x86 Applications

Alder uses [nix-x86-on-aarch64](https://github.com/rowanG077/nix-x86-on-aarch64)
for x86 and x86-64 Linux applications, Steam, and Wine. On Asahi's 16 KiB-page
kernel, the runtime automatically uses muvm and native DRM graphics forwarding.
After rebuilding and starting a new login session (for KVM group membership):

```sh
x86-arm doctor
nix-shell -p x86pkgs.hello --run hello
steam
x86-arm-wine /path/to/windows-installer.exe
```

`x86-arm stop` stops the runtime's VM and its applications. Wine defaults to
`~/.local/share/x86-on-arm/wineprefix`; set `WINEPREFIX` to use another prefix.
The runtime owns both x86 ELF handlers, replacing Alder's QEMU binfmt setup.
It does not advertise x86 build support to the Nix daemon, so uncached x86
packages and the installer ISO need a suitable builder.

## Secrets and Recovery

SOPS creation rules are in `.sops.yaml`. Changing those rules does not update
recipients on existing documents; reconcile them with `sops updatekeys` using an
authorized administrator identity. Do not manually remove recipient metadata.
After removing access, rotate credentials if historical ciphertext was available
to the removed recipient.

Service secrets have restart hooks where consumers snapshot them at startup.
Changing Nextcloud's initial administrator-password file does not reset an
existing administrator password. Application encryption/signing-key changes
still require the application's supported rotation procedure.

Outstanding work is tracked in `TODO.md`: credential rotation, Aspen PIM
credentials, backup/restore coverage, and privilege-policy decisions. Clearing a
credential from this checkout does not remove it from Git history or old store
paths.

The [cleanup audit](AUDIT.md) records input usage, retained dependency pins,
verification results, and prioritized follow-ups.

## Home Manager Exports

`flake.nix` exposes hosts constructed by Prism in `prism/` alongside development
tooling. Existing host modules remain explicit; no shared tag policy is applied
yet. See [the migration notes](docs/prism-step2.md) for equivalence checks. Reusable Home Manager
exports are listed in `home/exports.nix`; standalone package outputs live in
`pkgs/default.nix` (Neovim on all supported systems, plus fsel and nmrs-tui on Linux).

The `homeModules` output exposes shell, Git, tmux, Neovim, Niri, Ghostty,
Noctalia, and combined profiles. Modules that use flake inputs require consumers
to pass `inputs = ivy-nix.inputs` through `home-manager.extraSpecialArgs`.
Noctalia imports the nvf option definitions without enabling Neovim itself.
Generated themes remain mutable, with static Lazygit settings layered separately
and Niri's generated theme include optional for first startup.
