{ pkgs, ... }:
{
  # Noctalia owns the notification daemon; retain notify-send for apps and scripts.
  home.packages = [ pkgs.libnotify ];
}
