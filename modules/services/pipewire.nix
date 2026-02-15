{pkgs, ...}: let
  json = pkgs.formats.json {};
in {
  # Main PipeWire configuration
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
    wireplumber.enable = true;
  };

  # Add audio utilities
  environment.systemPackages = with pkgs; [
    alsa-utils
    pulsemixer
    pavucontrol
    qpwgraph # PipeWire graph
    easyeffects # Audio effects
  ];

  # Ensure audio group exists
  users.groups.audio = {};
}
