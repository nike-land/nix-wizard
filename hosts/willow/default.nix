{...}: {
  imports = [
    # Import hardware configuration
    ./hardware.nix

    # Import Willow-specific configuration
    ./configuration.nix
    ./apps.nix

    # Import modular configuration
    ../../modules/base.nix
    ../../modules/desktop.nix

    ../../users
  ];
}
