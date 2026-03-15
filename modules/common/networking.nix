{pkgs, ...}: {
  # Networking packages
  environment.systemPackages = with pkgs; [
    inetutils # ping, traceroute, etc.
    bind # dig, nslookup
  ];

  # General networking configuration
  networking = {
    # Enable NetworkManager
    networkmanager = {
      enable = false;
    };
    useNetworkd = true;

    # Example firewall configuration - adjust per host as needed
    firewall = {
      enable = true;
      allowedTCPPorts = [80 443 30000];
    };
  };
  networking.nameservers = [
    "1.1.1.1"
    "1.0.0.1"
  ];

  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNSSEC = "true";
      Domains = ["~."];
      FallbackDNS = [
        "1.1.1.1"
        "1.0.0.1"
        "172.20.10.1"
      ];
      DNSOverTLS = "true";
    };
  };
}
