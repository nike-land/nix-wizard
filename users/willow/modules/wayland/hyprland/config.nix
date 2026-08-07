{pkgs, ...}: {
  wayland.windowManager.hyprland = {
    enable = true;
    # Use Hyprland from nixpkgs (unstable)
    package = pkgs.hyprland;
    configType = "lua";
    extraLuaFiles = {
      "all" = {
        content = ./config.lua;
        autoLoad = true;
      };
    };
  };
}
