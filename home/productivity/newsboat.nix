# Newsboat reading from Miniflux on rss.houseplants.cloud. Miniflux owns the
# subscriptions; newsboat only syncs. The API key is the alder sops secret
# `miniflux-api-key` (hosts/nixos/alder/default.nix), owned by ivy.
{
  programs.newsboat = {
    enable = true;
    autoReload = true;
    reloadTime = 30; # minutes

    extraConfig = ''
      urls-source "miniflux"
      miniflux-url "https://rss.houseplants.cloud/"
      miniflux-login "ivy"
      miniflux-tokenfile "/run/secrets/miniflux-api-key"

      # Wrap articles at this many columns (0 = full terminal width).
      text-width 80

      # Colours use ANSI slots, not hex (newsboat has no truecolor), so they
      # follow noctalia's Ghostty palette: green is the scheme's primary,
      # color8 its outline, color0 a selection-like surface. Backgrounds stay
      # `default` to keep the terminal's transparency, like tmux and nvim.
      color background          default default
      color listnormal          default default
      color listnormal_unread   default default bold
      color listfocus           default color0
      color listfocus_unread    default color0  bold
      color title               green   default bold
      color info                color8  default
      color hint-key            green   default bold
      color hint-keys-delimiter color8  default
      color hint-separator      color8  default
      color hint-description    color8  default
      color article             default default
      color end-of-text-marker  color8  default

      highlight article "^(Feed|Title|Author|Link|Date):" green default bold
      highlight article "https?://[^ ]+" blue default underline
      highlight article "\\[[0-9]+\\]" yellow default
    '';
  };
}
