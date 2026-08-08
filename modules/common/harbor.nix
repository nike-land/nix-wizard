{
  pkgs,
  inputs,
  ...
}: {
  environment.systemPackages = [
    (import ../../pkgs/harbor-framework.nix {
      inherit pkgs;
      inherit (inputs) uv2nix pyproject-nix pyproject-build-systems harbor-src;
    })
  ];
}
