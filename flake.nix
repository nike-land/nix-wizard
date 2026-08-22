{
  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    sops-nix.url = "github:Mic92/sops-nix";
    nix-alien = {
      url = "github:thiagokokada/nix-alien";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # For future deployment capabilities
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    codex = {
      url = "github:openai/codex";
      #inputs.nixpkgs.follows = "nixpkgs";
    };

    foundry = {
      url = "github:reckenrode/nix-foundryvtt";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    caelestia = {
      url = "github:caelestia-dots/shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    uv2nix = {
      url = "github:pyproject-nix/uv2nix";
      inputs.pyproject-nix.follows = "pyproject-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pyproject-nix = {
      url = "github:pyproject-nix/pyproject.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pyproject-build-systems = {
      url = "github:pyproject-nix/build-system-pkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
      inputs.uv2nix.follows = "uv2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = {
    self,
    foundry,
    codex,
    microvm,
    nixpkgs,
    home-manager,
    sops-nix,
    nix-alien,
    deploy-rs,
    caelestia,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    # Import the mkHost function
    mkHost = import ./lib/mkHost.nix {inherit inputs system;};

    # Function to create deployment overrides for a host
    mkDeployment = host: host; # Keep the host unchanged - hostname is passed via command line

    # System types
    systemTypes = {
      desktop = {
        isDesktop = true;
        slim = false; # Trim slow-to-compile/unneeded extras (see testBed)
      };
      server = {
        isDesktop = false;
        slim = true;
      };
      minimal = {
        isDesktop = false;
        slim = true;
      };
    };

    # Host definitions
    hosts = {
      # Current system: willow
      willow = mkHost {
        name = "willow";
        username = "willow"; # Explicitly specify the username

        extraSpecialArgs = {
          inherit self;
          host = systemTypes.desktop;
        };
        homeSpecialArgs = {
          inherit self;
          host = systemTypes.desktop;
        };
        isDesktop = true; # Mark as a desktop system
      };

      # Test VM: no proprietary software, and skips caelestia since it's slow to compile
      testBed = mkHost {
        name = "testBed";
        username = "willow"; # Explicitly specify the username

        extraSpecialArgs = {
          inherit self;
          host = systemTypes.desktop // {slim = true;};
        };
        homeSpecialArgs = {
          inherit self;
          host = systemTypes.desktop // {slim = true;};
        };
        isDesktop = true; # Mark as a desktop system
      };

      # Server: ivy
      ivy = mkHost {
        name = "ivy";
        username = "willow"; # Using willow user for consistency

        extraSpecialArgs = {
          inherit self microvm;
          host = systemTypes.server;
        };
        isDesktop = false; # Mark as a server system
      };

      # ISO for deployments
      iso = mkHost {
        name = "iso";
        username = null; # Explicitly disable home-manager for ISO

        extraSpecialArgs = {
          inherit self;
          host = systemTypes.server;
        };
        isDesktop = false; # ISO doesn't need desktop features
      };
    };
  in {
    # NixOS configurations
    nixosConfigurations = builtins.mapAttrs (name: host: host.nixosConfig) hosts;

    # Deploy-rs nodes
    deploy.nodes =
      builtins.mapAttrs (name: host: host.deployConfig) hosts
      // {
        # Add ivy with a custom deploy config that can be accessed via .#ivy-custom
        # Example: deploy .#ivy-custom --hostname 192.168.1.20 --ssh-user willow
        "ivy-custom" = (mkDeployment hosts.ivy).deployConfig;
      };

    # Checks for deploy-rs
    checks = builtins.mapAttrs (system: deployLib: deployLib.deployChecks self.deploy) deploy-rs.lib;

    # Packages
    packages.${system} = {
      # ISO image for deployments
      iso = self.nixosConfigurations.iso.config.system.build.isoImage;
    };
  };
}
