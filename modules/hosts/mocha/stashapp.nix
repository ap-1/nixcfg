{ config, lib, ... }:
let
  node = config.flake.dns.land.anish.ts.stash;
in
{
  flake.dns.land.anish.ts.stash = {
    HOST = "mocha";
    PROXY.port = 19999;
    SECRETS =
      lib.genAttrs
        [
          "stash-jwt"
          "stash-session"
          "stash-password"
        ]
        (_: {
          owner = "stash";
          group = "stash";
        });
  };

  flake.modules.nixos.mocha = { config, ... }: {
    services.stash = {
      enable = true;
      mutableSettings = false;
      username = "anish";
      passwordFile = config.age.secrets.stash-password.path;
      jwtSecretKeyFile = config.age.secrets.stash-jwt.path;
      sessionStoreKeyFile = config.age.secrets.stash-session.path;
      settings = {
        host = "127.0.0.1";
        inherit (node.PROXY) port;
        stash = [
          { path = "/media/stash"; }
        ];
      };
    };

    users.users.stash.extraGroups = [ "media" ];

    systemd.tmpfiles.rules = [
      "d /media/stash 2775 root media -"
    ];
  };
}
