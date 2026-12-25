{ config, ... }:
let
  meta = config.flake.meta;
  node = config.flake.dns.land.anish.ts.immich;
in
{
  flake.dns.land.anish.ts.immich = {
    HOST = "mocha";
    PROXY.port = 12283;
    OIDC = {
      client = "immich";
      display = "Immich";
      origins = [
        "https://${node.FQDN}/auth/login"
        "https://${node.FQDN}/user-settings"
        "app.immich:///oauth-callback"
      ];
    };
    SECRETS.kanidm-oauth2-immich = {
      owner = "immich";
      group = "immich";
    };
  };

  flake.modules.nixos.mocha = { config, ... }: {
    services.postgresApps.immich = { };

    services.immich = {
      enable = true;
      host = "127.0.0.1";
      inherit (node.PROXY) port;
      mediaLocation = "/media/immich";
      machine-learning.enable = true;

      # Hardware Accelerated Video Transcoding
      accelerationDevices = null;
      database.createDB = false;

      settings.oauth = {
        enabled = true;
        issuerUrl = "${meta.idpUrl}/oauth2/openid/immich/.well-known/openid-configuration";
        clientId = "immich";
        clientSecret._secret = config.age.secrets.kanidm-oauth2-immich.path;
        scope = "openid email profile";
        signingAlgorithm = "ES256";
        buttonText = "Login with Kanidm";
        autoRegister = true;
      };
    };

    users.users.immich.extraGroups = [
      "video"
      "render"
    ];

    # Directories
    systemd.tmpfiles.rules = [
      "d /media/immich 0750 immich immich -"
    ];
  };
}
