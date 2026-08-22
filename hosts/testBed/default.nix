{...}: {
  imports = [
    # Import hardware configuration
    ./hardware.nix

    # Import testBed-specific configuration
    ./configuration.nix

    # Import modular configuration
    ../../modules/base.nix
    ../../modules/desktop.nix

    ../../users
  ];
}
