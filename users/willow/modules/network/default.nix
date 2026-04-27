{
  pkgs,
  inputs,
  ...
}: {
  imports = [
    ./ssh.nix
    ./syncthing.nix
  ];
}
