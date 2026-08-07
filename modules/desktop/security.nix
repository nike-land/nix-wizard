{pkgs, ...}: {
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

    # polkit
    polkit_gnome
  ];
  systemd.user.services.polkit-gnome-authentication-agent-1 = {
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
  # Enable Wireshark
  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };

  # Firewall configuration
  networking.firewall = {
    enable = true;
    allowPing = false;
  };

  # Add wireshark capabilities to users who need it
  users.users = {
    willow = {
      extraGroups = ["wireshark"];
    };
  };
}
