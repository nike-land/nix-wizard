{...}: {
  # Import all modules unconditionally to avoid evaluation issues
  imports = [
    ./hyprland
    ./caelestia.nix
  ];
}
