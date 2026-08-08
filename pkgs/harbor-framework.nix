# Packages harbor-framework/harbor (the `harbor`/`hr`/`hb` CLI) straight from its
# uv.lock via uv2nix, so the dependency closure stays correct as harbor updates.
# Core runtime deps only (workspace.deps.default) — no optional cloud/provider extras.
#
# Named "harbor-framework" (not "harbor" or "harbor-cli") to avoid colliding with
# nixpkgs' unrelated goharbor "harbor-cli" package.
{
  pkgs,
  uv2nix,
  pyproject-nix,
  pyproject-build-systems,
  harbor-src,
}: let
  inherit (pkgs) lib;
  python = pkgs.python312;

  workspace = uv2nix.lib.workspace.loadWorkspace {workspaceRoot = harbor-src;};
  overlay = workspace.mkPyprojectOverlay {sourcePreference = "wheel";};

  pythonSet =
    (pkgs.callPackage pyproject-nix.build.packages {inherit python;}).overrideScope
    (lib.composeManyExtensions [
      pyproject-build-systems.overlays.default
      overlay
    ]);
in
  pythonSet.mkVirtualEnv "harbor-framework-env" workspace.deps.default
