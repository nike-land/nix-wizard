{inputs, ...}: {
  imports = [
    inputs.caelestia.homeManagerModules.default
  ];
  programs = {
    caelestia = {
      enable = true;
      settings = {
        paths.wallpaperDir = "~/.config/wallpapers";
        services = {
          useTwelveHourClock = false;
        };
        bar = {
          workspaces = {
            perMonitorWorkspaces = true;
          };
        };
      };

      cli = {
        enable = true;
        settings = {
          theme.enableGtk = true;
          background = {
            enabled = true;
          };
        };
      };
    };
  };
}
