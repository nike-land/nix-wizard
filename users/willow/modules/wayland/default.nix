{
  host,
  lib,
  ...
}: {
  imports = [
    ./hyprland
  ]
  ++ lib.optional (!host.slim) ./caelestia.nix;
}
