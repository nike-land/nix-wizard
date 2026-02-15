# Desktop-specific modules for Willow
# This file conditionally imports desktop modules only on desktop systems
{...}: {
  # Only import these modules if we're on a desktop system
  imports = [./wayland];

  # Add desktop-specific options with safe defaults if needed
  options = {};
}
