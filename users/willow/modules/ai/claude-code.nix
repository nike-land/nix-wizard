{lib, pkgs, ...}: {
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
    "claude-code"
  ];
  useGlobalPkgs = true;
  programs.claude-code = {
    enable = true;
    package = pkgs.claude-code;
  };
}
