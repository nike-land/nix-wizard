{
  config,
  lib,
  osConfig,
  ...
}: let
  hostName = osConfig.networking.hostName;
  user = config.home.username;
  home = config.home.homeDirectory;
  enableSyncthing =
    (builtins.pathExists ../../nixos/secrets/syncthing-cert.age)
    && (builtins.pathExists ../../nixos/secrets/syncthing-key.age);
in {
  services.syncthing = {
    # ensure we have the required key and cert
    enable = lib.mkIf enableSyncthing true;

    # https://wiki.nixos.org/wiki/Syncthing#Declarative_node_IDs
    cert = "/run/secrets/syncthing-cert";
    key = "/run/secrets/syncthing-key";

    settings = {
      devices = {
        "monument".id = "XJSOXJB-CWXBQKK-Y55S4JK-MRHTP3Q-3G7M5CX-ELBQYOG-3VREJX6-DTPB5AY";
      };

      folders =
        builtins.foldl'
        (
          prev: dir:
            prev
            // {
              "${hostName}-${dir}" = {
                path = "${home}/${dir}";
                devices = [
                  {
                    name = "monument";
                    encryptionPasswordFile = "/run/secrets/syncthing-pass";
                  }
                ];
                type = "sendreceive";
              };
            }
        )
        {}
        [
          # folders i care about
          "projects"
          "Desktop"
          "Documents"
          "Music"
          "Pictures"
          "Videos"
        ];
    };
  };
}
