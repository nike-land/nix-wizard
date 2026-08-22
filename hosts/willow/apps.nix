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

  environment.systemPackages = with pkgs; [
    claude-code
  ];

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
}
