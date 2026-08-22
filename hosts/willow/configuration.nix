# Willow-specific NixOS configuration
{
  config,
  pkgs,
  lib,
  ...
}: {
  # System identification
  networking.hostName = "willow";
  time.timeZone = "America/New_York";
  # Willow-specific packages
  environment.systemPackages = with pkgs; [
    # Add packages specifically needed on this machine
    # but not part of the standard desktop profile
    signal-desktop
    vesktop
    prismlauncher
    freecad-wayland
    openscad
    prusa-slicer
    krita
    mpvpaper
    distrobox
    toolbox
  ];

  services = {
    # Add any machine-specific service configurations here

    # Enable Bluetooth for this machine
    blueman.enable = true;
  };

  # Hardware-specific settings
  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
  };

  virtualisation.podman = {
    enable = true;
  };
  security.lsm = lib.mkForce [ ];

  virtualisation.docker.daemon.settings = {
    data-root = "/home/willow/dockerDisk";
  };

  security.pki.certificateFiles = [ ../../pkgs/mitmproxy-ca-cert.pem ];
  boot.kernelModules = [
    "ip_tables" "ip6_tables" "iptable_nat" "iptable_filter"
    "nf_nat" "nf_conntrack" "xt_conntrack" "xt_MASQUERADE"
    "br_netfilter" "overlay" "veth"
  ];

  # Make host modules visible to containers
  systemd.tmpfiles.rules = [
    "L+ /lib/modules - - - - /run/current-system/kernel-modules/lib/modules"
  ];
  # Machine-specific boot settings
  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;

    initrd.kernelModules = ["amdgpu"];
    extraModulePackages = with config.boot.kernelPackages; [
      v4l2loopback
    ];
    extraModprobeConfig = ''
      options v4l2loopback devices=1 video_nr=1 card_label="OBS Cam" exclusive_caps=1
    '';
  };

  # State version
  system.stateVersion = "23.05";

  # Ensure systemd-networkd manages interfaces (needed for microvm bridge/DHCP)
  systemd.network.enable = true;

  # Configure wlan0 for DHCP using systemd-networkd
  systemd.network.networks."10-wlan0-dhcp.network" = {
    name = "wlan0";
    networkConfig.DHCP = "ipv4";
    # Use systemd-resolved's global DNS instead of DHCP-provided
    dhcpV4Config.UseDNS = false;
    dhcpV6Config.UseDNS = false;
  };

  # Configure enp6s0 for DHCP using systemd-networkd
  systemd.network.networks."10-enp6s0-dhcp.network" = {
    name = "enp6s0";
    networkConfig.DHCP = "ipv4";
    # Use systemd-resolved's global DNS instead of DHCP-provided
    dhcpV4Config.UseDNS = false;
    dhcpV6Config.UseDNS = false;
  };
}
