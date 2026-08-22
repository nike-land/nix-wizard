{...}: {
  imports = [
    # Import hardware configuration
    ./hardware.nix

    # Import testBed-specific configuration
    ./configuration.nix

    # Import modular configuration (no desktop.nix - see flake.nix comment)
    ../../modules/base.nix

    ../../users
  ];
}
