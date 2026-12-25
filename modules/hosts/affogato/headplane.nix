{ config, lib, ... }:
let
  meta = config.flake.meta;
  inherit (config.flake.dns.land.anish) headplane headscale;
in
{
  flake.dns.land.anish.headplane = {
    HOST = "affogato";
    PROXY = {
      port = 3000;
      tunnel = true;
    };
    OIDC = {
      client = "headplane";
      display = "Headplane";
      callback = "/admin/oidc/callback";
      group = "headplane.admins";
    };
    SECRETS =
      lib.mapAttrs
        (
          _: secret:
          secret
          // {
            owner = "headscale";
            group = "headscale";
            mode = "0440";
          }
        )
        {
          headplane-cookie-secret = { };
          headscale-api-key = { };
          headplane-oauth2-secret.file = "kanidm-oauth2-headplane";
        };
  };

  flake.modules.nixos.affogato = { config, ... }: {
    services.headplane = {
      enable = true;
      settings = {
        server = {
          base_url = "https://${headplane.FQDN}";
          cookie_secret_path = config.age.secrets.headplane-cookie-secret.path;
        };

        integration.proc.enabled = true;

        headscale = {
          inherit (headscale.PROXY) url;
          api_key_path = config.age.secrets.headscale-api-key.path;
        };

        oidc = {
          issuer = "${meta.idpUrl}/oauth2/openid/headplane";
          client_id = "headplane";
          client_secret_path = config.age.secrets.headplane-oauth2-secret.path;
          disable_api_key_login = true;
          use_pkce = true;
        };
      };
    };
  };
}
