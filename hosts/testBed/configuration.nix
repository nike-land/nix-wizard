# testBed-specific NixOS configuration
# A copy of willow for testing config changes in a throwaway VM.
# Deliberately does not import ./apps.nix (willow's steam/foundry/claude-code
# module) and sets no allowUnfreePredicate, so any unfree package pulled in
# anywhere will fail the build instead of silently installing.
{lib, ...}: {
  networking.hostName = "testBed";
  time.timeZone = "America/New_York";

  system.stateVersion = "23.05";

  # Not needed for testing config changes; keep the group around since
  # users/willow/default.nix unconditionally puts willow in "docker".
  virtualisation.docker.enable = lib.mkForce false;
  users.groups.docker = {};
}
