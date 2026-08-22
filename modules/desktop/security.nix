{
  pkgs,
  lib,
  host,
  ...
}: {
  # Security-focused tools and configurations for desktop systems

  environment.systemPackages = with pkgs; [
    # Encryption
    gnupg
    age

    # Network security
    nmap

    # System monitoring and forensics
    lsof
    htop
    btop

    # VPNs
    openvpn
    wireguard-tools
    openconnect
  ]
  ++ lib.optional (!host.slim) polkit_gnome;

  systemd.user.services.polkit-gnome-authentication-agent-1 = lib.mkIf (!host.slim) {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "graphical-session.target" ];
    wants = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  # Enable Wireshark (large Qt GUI build; skip on slim hosts)
  programs.wireshark = lib.mkIf (!host.slim) {
    enable = true;
    package = pkgs.wireshark;
  };

  # Firewall configuration
  networking.firewall = {
    enable = true;
    allowPing = false;
  };

  # Add wireshark capabilities to users who need it
  users.users = lib.mkIf (!host.slim) {
    willow = {
      extraGroups = ["wireshark"];
    };
  };
}
