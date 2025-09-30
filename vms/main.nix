{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  # Common configuration for all VMs
  commonConfig = {
    # Basic system configuration
    system.stateVersion = "23.11";

    # Common network settings for VMs
    networking.useDHCP = lib.mkDefault true;

    # Shared directories
    microvm.shares = [
      {
        source = "/nix/store";
        mountPoint = "/nix/store";
        tag = "ro-store";
        proto = "virtiofs";
      }
    ];
  };
in {
  # Dedicated system user/group for VM storage management
  users.groups.vmm = {};
  users.users.vmm = {
    isSystemUser = true;
    group = "vmm";
    home = "/home/microvms";
    createHome = true;
  };
  # Enable microvm support on the host
  microvm.host.enable = true;
  # Autostart MicroVMs on boot
  microvm.autostart = ["foundry"];

  # Configure microvm storage and network interfaces
  microvm.vms = {
    # Foundry VTT VM
    foundry = {
      config = lib.recursiveUpdate commonConfig {
        imports = [inputs.foundry.nixosModules.foundryvtt ./foundry/default.nix];
        networking.hostName = "foundry";
        microvm = {
          interfaces = [
            {
              type = "tap";
              id = "vm-foundry";
              mac = "02:00:00:00:00:03";
            }
          ];
          vcpu = 2;
          mem = 3072;
          shares =
            (commonConfig.microvm.shares or [])
            ++ [
              {
                source = "/home/microvms/foundry/data";
                mountPoint = "/var/lib/foundryvtt";
                tag = "foundry-data";
                proto = "virtiofs";
              }
            ];
          volumes = [];
        };
        # Provide Foundry package from flake input
        services.foundryvtt.package = inputs.foundry.packages.${pkgs.system}.foundryvtt_13;
      };
    };
  };

  # Create a bridge for the microvms
  systemd.network.netdevs."10-microvm".netdevConfig = {
    Kind = "bridge";
    Name = "microvm";
  };
  # Configure the bridge and enable DHCP
  systemd.network.networks."10-microvm" = {
    matchConfig.Name = "microvm";
    networkConfig = {
      DHCPServer = true;
      IPv6SendRA = true;
    };
    addresses = [
      {
        addressConfig.Address = "10.0.0.1/24";
      }
      {
        addressConfig.Address = "fd12:3456:789a::1/64";
      }
    ];
    ipv6Prefixes = [
      {
        ipv6PrefixConfig.Prefix = "fd12:3456:789a::/64";
      }
    ];
  };

  # Attach the vm tap interfaces to the bridge
  systemd.network.networks."11-microvm" = {
    matchConfig.Name = "vm-*";
    networkConfig.Bridge = "microvm";
  };

  # Enable IP forwarding on the host
  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;
    "net.ipv6.conf.all.forwarding" = 1;
  };

  # Ensure necessary kernel modules are available
  boot.kernelModules = [
    "kvm-intel"
    "kvm-amd"
    "vhost_net"
    "vhost_vsock"
  ];

  # Create microvm storage directories
  systemd.tmpfiles.rules = [
    # Persistent data directory (back up this path)
    "d /home/microvms 0750 vmm vmm -"

    "d /home/microvms/foundry 0750 vmm vmm -"
    # Per-service data directories for virtiofs shares

    "d /home/microvms/foundry/data 0750 vmm vmm -"
  ];

  # Traefik + routes for VMs
  imports = [
    ./vm-hardening.nix # Add VM security hardening
    ./traefik.nix
    ./ddns.nix
    ./acme.nix
    ./foundry/foundry-route.nix
  ];
}
