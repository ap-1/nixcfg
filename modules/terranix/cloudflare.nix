{ config, lib, ... }:
let
  meta = config.flake.meta;
  inherit (config.dns) hosts;
  proxies = lib.filter (node: node.PROXY != null && !node.TAILNET) config.dns.nodes;

  accountId = "1aeefdcd08c221dbe83c20913cc21c50";
  zoneId = "b2fed9e9f7207a1067f88360e4011ed9";

  # <name>.anish.land record for each node
  records =
    nodes: value: attrs:
    {
      for_each = lib.listToAttrs (map (node: lib.nameValuePair (label node) (value node)) nodes);
      zone_id = zoneId;
      name = "\${each.key}.${meta.domain}";
    }
    // attrs;

  label = node: lib.removeSuffix ".${meta.domain}" node.FQDN;
  public = lib.groupBy (node: node.HOST) (lib.filter (node: !node.PROXY.tunnel) proxies);
  tunneled = lib.filter (node: node.PROXY.tunnel) proxies;
in
{
  flake.dns.land.anish.SECRETS.opentofu.hosts = [ ];

  perSystem =
    { pkgs, ... }:
    {
      terranix.terranixConfigurations.cloudflare = {
        workdir = ".terranix/cloudflare";

        terraformWrapper = {
          package = pkgs.opentofu;
          extraRuntimeInputs = [ pkgs.rage ];
          prefixText = ''
            creds=$(rage -d -i ~/.ssh/id_ed25519 ${../../secrets/opentofu.age})
            set -a
            eval "$creds"
            set +a
            export AWS_SHARED_CREDENTIALS_FILE=/dev/null
            export AWS_CONFIG_FILE=/dev/null
            export AWS_EC2_METADATA_DISABLED=true
          '';
        };

        modules = [
          {
            terraform = {
              required_version = ">= 1.10";
              required_providers = {
                cloudflare = {
                  source = "cloudflare/cloudflare";
                  version = "~> 5.0";
                };
                porkbun = {
                  source = "jianyuan/porkbun";
                  version = "~> 0.4.0";
                };
              };

              backend.s3 = {
                bucket = "nixcfg-tfstate";
                key = "anish-land/terraform.tfstate";
                region = "auto";
                endpoints.s3 = "https://${accountId}.r2.cloudflarestorage.com";

                # r2 backend compat
                skip_credentials_validation = true;
                skip_metadata_api_check = true;
                skip_region_validation = true;
                skip_requesting_account_id = true;
                use_path_style = true;
              };
            };

            variable.cloudflare_api_token = {
              description = "Cloudflare API token";
              type = "string";
              sensitive = true;
            };

            provider.cloudflare.api_token = "\${var.cloudflare_api_token}";

            resource.cloudflare_dns_record =
              lib.concatMapAttrs (name: nodes: {
                "${name}_a" = records nodes label {
                  type = "A";
                  content = hosts.${name}.PUBLIC.A;
                  ttl = 300;
                  proxied = false;
                };

                "${name}_aaaa" = records nodes label {
                  type = "AAAA";
                  content = hosts.${name}.PUBLIC.AAAA;
                  ttl = 300;
                  proxied = false;
                };
              }) public
              // {
                tunnel_cname = records tunneled (node: hosts.${node.HOST}.TUNNEL) {
                  type = "CNAME";
                  content = "\${each.value}.cfargotunnel.com";
                  ttl = 1;
                  proxied = true;
                };
              };

            resource.cloudflare_zone_setting = {
              always_use_https = {
                zone_id = zoneId;
                setting_id = "always_use_https";
                value = "on";
              };

              # tunnel services only, public services terminate tls at caddy
              min_tls_version = {
                zone_id = zoneId;
                setting_id = "min_tls_version";
                value = "1.3";
              };
            };

            resource.cloudflare_zone_dnssec.this = {
              zone_id = zoneId;
              status = "active";
            };

            resource.porkbun_dnssec_record.this = {
              domain = meta.domain;
              key_tag = "\${tostring(cloudflare_zone_dnssec.this.key_tag)}";
              alg = "\${cloudflare_zone_dnssec.this.algorithm}";
              digest_type = "\${cloudflare_zone_dnssec.this.digest_type}";
              digest = "\${cloudflare_zone_dnssec.this.digest}";
            };
          }
        ];
      };
    };
}
