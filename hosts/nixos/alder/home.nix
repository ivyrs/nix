{ metadata, ... }:

{
  imports = [
    ../../../home/scripts
    ../../../home/gaming
    ../../../home/media/lark.nix
  ];
  ivy.tui.enable = true;

  ivy.git.signing = {
    enable = true;
    key = metadata.user.sshKeys.alder;
  };
}
