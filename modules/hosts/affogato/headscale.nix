{
  config,
  inputs,
  lib,
  ...
}:
let
  meta = config.flake.meta;
  hosts = config.flake.hosts;

  # site name -> host
  tailnetAliases = lib.concatMapAttrs (
    hostName: host:
    let
      proxy = host.config.services.webProxy;
    in
    lib.optionalAttrs proxy.tailnetOnly (lib.mapAttrs (_: _: hostName) proxy.sites)
  ) config.flake.nixosConfigurations;
in
{
  flake.modules.nixos.affogato = { config, ... }: {
    imports = [ inputs.headscale.nixosModules.default ];

    age.secrets.headscale-oidc.file = ../../../secrets/kanidm-oauth2-headscale.age;
    age.secrets.cloudflare-dns.file = ../../../secrets/cloudflare-dns.age;

    services.headscale = {
      enable = true;
      settings = {
        server_url = "https://headscale.${meta.domain}";
        listen_addr = "127.0.0.1:8080";

        dns = {
          magic_dns = true;
          base_domain = meta.tailnetDomain;
          override_local_dns = false;
          extra_records = lib.concatLists (
            lib.mapAttrsToList (
              name: hostName:
              let
                host = hosts.${hostName};
              in
              [
                {
                  name = "${name}.${meta.tailnetDomain}";
                  type = "A";
                  value = host.tailnet.ipv4;
                }
                {
                  name = "${name}.${meta.tailnetDomain}";
                  type = "AAAA";
                  value = host.tailnet.ipv6;
                }
              ]
            ) tailnetAliases
          );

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
