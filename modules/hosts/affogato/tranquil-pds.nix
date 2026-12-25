{ config, ... }:
let
  meta = config.flake.meta;
  node = config.flake.dns.land.anish.pds;
in
{
  flake.dns.land.anish.pds = {
    HOST = "affogato";
    # firehose websockets and large blobs don't work through a tunnel
    PROXY.port = 3002;
    OIDC = {
      client = "pds";
      display = "Tranquil PDS";
      callback = "/oauth/sso/callback";
    };
    SECRETS.tranquil-pds-env = { };
  };

  flake.modules.nixos.affogato = { config, ... }: {
    services.tranquil-pds = {
      enable = true;
      database.createLocally = true;

      # JWT_SECRET, DPOP_SECRET, MASTER_KEY, and the oauth2 client secret
      environmentFiles = [ config.age.secrets.tranquil-pds-env.path ];

      settings = {
        server = {
          hostname = node.FQDN;
          host = "127.0.0.1";
          inherit (node.PROXY) port;
          contact_email = meta.email;

          user_handle_domains = [ meta.domain ];
          disable_account_verification_gate = true;
        };

        firehose.crawlers = [ "https://bsky.network" ];
        sso.oidc = {
          client_id = "pds";
          issuer = "${meta.idpUrl}/oauth2/openid/pds";
          display_name = "Kanidm";
        };
      };
    };
  };
}
