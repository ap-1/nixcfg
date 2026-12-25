{ config, ... }:
let
  meta = config.flake.meta;
  node = config.flake.dns.land.anish.vault;
in
{
  flake.dns.land.anish.vault = {
    HOST = "affogato";
    PROXY = {
      port = 8222;
      tunnel = true;
    };
    OIDC = {
      client = "vaultwarden";
      display = "Vaultwarden";
      callback = "/identity/connect/oidc-signin";
      extra.enableLegacyCrypto = true;
    };
    SECRETS.vaultwarden = {
      owner = "vaultwarden";
      group = "vaultwarden";
      mode = "0440";
    };
  };

  flake.modules.nixos.affogato = { config, ... }: {
    services.vaultwarden = {
      enable = true;
      environmentFile = config.age.secrets.vaultwarden.path;
      config = {
        DOMAIN = "https://${node.FQDN}";
        ROCKET_ADDRESS = "127.0.0.1";
        ROCKET_PORT = node.PROXY.port;
        SIGNUPS_ALLOWED = false;

        SSO_ENABLED = true;
        SSO_ONLY = false;
        SSO_AUTHORITY = "${meta.idpUrl}/oauth2/openid/vaultwarden";
        SSO_CLIENT_ID = "vaultwarden";
        SSO_PKCE = true;
        SSO_SCOPES = "openid profile email groups";
      };
    };
  };
}
