{pkgs, ...}: {
  wayland.windowManager.hyprland = {
    enable = true;
    # Use Hyprland from nixpkgs (unstable)
    package = pkgs.hyprland;
  };
  xdg.configFile."hypr/hyprland.lua".source =./config.lua;
}
