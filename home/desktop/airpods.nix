{ pkgs, ... }:

# AirPods control (noise modes, conversational awareness, battery, ear
# detection) via LibrePods. Lives in the tray; `librepods-ctl noise:anc` etc.
# talks to the running app from scripts.
{
  home.packages = [ pkgs.librepods ];

  # Started here rather than through LibrePods' own autostart toggle, which
  # writes an XDG autostart file that niri doesn't read.
  systemd.user.services.librepods = {
    Unit = {
      Description = "LibrePods AirPods tray";
      PartOf = [ "graphical-session.target" ];
      After = [
        "graphical-session.target"
        "tray.target"
      ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };
    Service = {
      ExecStart = "${pkgs.librepods}/bin/librepods --hide";
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
