{
  config,
  inputs,
  lib,
  ...
}:
let
  meta = config.flake.meta;
  inherit (config.dns) hosts;
  node = config.flake.dns.land.anish.headscale;
  tailnetNodes = lib.filter (node: node.PROXY != null && node.TAILNET) config.dns.nodes;
in
{
  flake.dns.land.anish.headscale = {
    HOST = "affogato";
    # cloudflared doesn't support tailscale's upgrade headers
    PROXY.port = 8080;
    OIDC = {
      client = "headscale";
      display = "Headscale";
      callback = "/oidc/callback";
    };
    SECRETS.headscale-oidc.file = "kanidm-oauth2-headscale";
  };

  flake.modules.nixos.affogato = { config, ... }: {
    imports = [ inputs.headscale.nixosModules.default ];

    services.headscale = {
      enable = true;
      settings = {
        server_url = "https://${node.FQDN}";
        listen_addr = "127.0.0.1:${toString node.PROXY.port}";

        dns = {
          magic_dns = true;
          base_domain = meta.tailnetDomain;
          override_local_dns = false;
          extra_records = lib.concatMap (
            node:
            map
              (type: {
                name = node.FQDN;
                inherit type;
                value = hosts.${node.HOST}.${type};
              })
              [
                "A"
                "AAAA"
              ]
          ) tailnetNodes;

          certificates = {
            enabled = true;
            zone = meta.domain; # tailnetDomain is a subdomain
          };
          challenge.provider = {
            name = "cloudflare";
            api_token = "file:\${CREDENTIALS_DIRECTORY}/cloudflare-dns";
          };
        };

        oidc = {
          issuer = "${meta.idpUrl}/oauth2/openid/headscale";
          client_id = "headscale";
          client_secret = "file:\${CREDENTIALS_DIRECTORY}/oidc-client-secret";
          scope = [
            "openid"
            "profile"
            "email"
            "groups"
          ];
          pkce.enabled = true;
          allowed_groups = [ "headscale.access@${meta.idpDomain}" ];
          require_provider_at_startup = true;
        };

        policy = {
          mode = "file";
          path = builtins.toFile "headscale-acl.json" (
            builtins.toJSON {
              acls = [
                {
                  action = "accept";
                  src = [ "*" ];
                  dst = [ "*:*" ];
                }
              ];
              autoApprovers.exitNode = [ "i@anish.land" ];
            }
          );
        };
      };
    };

    systemd.services.headscale = {
      wants = [ "kanidm.service" ];
      after = [ "kanidm.service" ];
      partOf = [ "kanidm.service" ];
      serviceConfig.LoadCredential = [
        "oidc-client-secret:${config.age.secrets.headscale-oidc.path}"
        "cloudflare-dns:${config.age.secrets.cloudflare-dns.path}"
      ];
    };
  };
}
