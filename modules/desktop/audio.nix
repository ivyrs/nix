{
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber = {
      enable = true;
      # Register a dummy AVRCP player so AirPods (and other headsets) send
      # play/pause/skip from tap gestures. Don't run mpris-proxy alongside.
      extraConfig."51-bluez-avrcp"."monitor.bluez.properties" = {
        "bluez5.dummy-avrcp-player" = true;
      };
    };
  };
}
