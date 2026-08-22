{
  pkgs,
  lib,
  host,
  ...
}: {
  # Common desktop applications for all systems

  environment.systemPackages = with pkgs; [
    # Communication
    signal-desktop
    vesktop # Better Discord client

    # Productivity
    pdfarranger
    firefox
    thunar
    audacity

    # Media
    mpv
    mpvpaper # Wallpaper engine using mpv
    gimp
    krita # Digital painting
    whisper-cpp-vulkan
    # darktable # build broken

    # Development
    package-version-server # Used for zed-editor
    zed-editor
    rust-analyzer
    cargo
    rustc
    libgcc
    popsicle
    perf
    valgrind
    deno
    gemini-cli
    (python314.withPackages
      (ps:
        with ps; [
          google-api-python-client
          google-auth-httplib2
          google-auth-oauthlib
        ]))
    uv
    cargo-insta
    cargo-nextest
    gnumake
    zip
    ruby

    # 3D/CAD
    freecad-wayland
    openscad
    prusa-slicer

    # Gaming
    prismlauncher # Minecraft launcher
    gamescope
    # System
    pavucontrol # Audio control
    appimage-run # Run AppImages
    iwd
    iwgtk
    piper
    radeontop
    unzip
    jemalloc
    gparted

    # Screen recording/streaming
    (wrapOBS {
      plugins = with obs-studio-plugins; [
        wlrobs
        obs-backgroundremoval
        obs-pipewire-audio-capture
      ];
    })
  ];

  # Enable Bluetooth support
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.blueman.enable = true;

  # Enable flatpak for additional app support (skip on slim/test hosts)
  services.flatpak.enable = lib.mkIf (!host.slim) true;
  programs.thunderbird.enable = lib.mkIf (!host.slim) true;
  # Required programs
  programs.gamescope = {enable = true;};
  services.ratbagd.enable = true;
  # GNOME keyring for credentials
  services.gnome.gnome-keyring.enable = true;
  virtualisation.docker = {
    enable = true;
  };
  # Enable Xwayland for X11 app compatibility
  programs.xwayland.enable = true;

  # Enable iwd for wifi support
  networking.wireless.iwd.enable = true;
}
