{
  inputs,
  pkgs,
  lib,
  ...
}: {
  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [
      "steam"
      "steam-original"
      "steam-run"
      "steam-unwrapped"
      "FoundryVTT-Linux"
      "foundryvtt"
      "FoundryVTT-Linux-14.359.zip"
      "claude-code"
    ];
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
    claude-code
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

  # Enable flatpak for additional app support
  services.flatpak.enable = true;
  programs.thunderbird.enable = true;
  # Required programs
  programs.gamescope = {enable = true;};
  services.foundryvtt = {
    enable = true; #tmp broken, disabled
    hostName = "willow";
    minifyStaticFiles = true;
    proxyPort = 443;
    package = (pkgs.callPackage "${inputs.foundry}/pkgs/foundryvtt" {}).overrideAttrs (old: {
      majorVersion = 14;
      version = "14.0.0+359";
    });
    proxySSL = false;
    upnp = false;
  };
  programs.steam = {
    enable = true;
    gamescopeSession = {
      enable = true;
    };
    package = pkgs.steam.override {
      extraEnv = {
        MANGOHUD = true;
        OBS_VKCAPTURE = true;
        RADV_TEX_ANISO = 16;
      };
      extraLibraries = p:
        with p; [
          atk
        ];
      extraPkgs = pkgs:
        with pkgs; [
          libpng
          libpulseaudio
          libvorbis
          stdenv.cc.cc.lib
          libkrb5
          keyutils
        ];
    };
  };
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
