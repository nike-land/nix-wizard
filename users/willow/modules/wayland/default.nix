{...}: {
  # Import all modules unconditionally to avoid evaluation issues
  imports = [
    ./hyprland
    ./anyrun.nix
    ./cava.nix
    ./caelestia.nix
  ];

  # Empty options declaration to avoid warnings
  options = {};
}
