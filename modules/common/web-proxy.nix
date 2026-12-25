{ config, lib, ... }:
let
  inherit (lib) mkOption types;
  meta = config.flake.meta;

  check =
    node:
    lib.throwIf (node.HOST == null) "${node.FQDN} has a PROXY but no HOST" (
      lib.throwIf (
        node.PROXY.tunnel && config.dns.hosts.${node.HOST}.TUNNEL == null
      ) "${node.FQDN} is tunneled but ${node.HOST} has no TUNNEL" true
    );

  sites = lib.filter (node: node.PROXY != null && check node && !node.PROXY.tunnel) config.dns.nodes;

  backend =
    { url, scheme, ... }:
    if scheme == "https" then
      ''
        reverse_proxy ${url} {
          transport http {
            tls_insecure_skip_verify
          }
        }''
    else
      "reverse_proxy ${url}";

  siteBlock =
    { PROXY, ... }:
    lib.concatStringsSep "\n" (
      lib.mapAttrsToList (from: to: "redir ${from} ${to}") PROXY.redirects ++ [ (backend PROXY) ]
    );
in
{
  dns.node.options.PROXY = mkOption {
    default = null;
    description = "Local http service at this name";
    type = types.nullOr (
      types.submodule (
        { config, ... }:
        {
          options = {
            port = mkOption {
              type = types.port;
              description = "Loopback port of the service";
            };
            scheme = mkOption {
              type = types.enum [
                "http"
                "https"
              ];
              default = "http";
              description = "Scheme of the service";
            };
            redirects = mkOption {
              type = types.attrsOf types.str;
              default = { };
              description = "Redirect targets keyed by path";
            };
            tunnel = mkOption {
              type = types.bool;
              default = false;
              description = "Expose through cloudflare tunnel instead of caddy";
            };
            url = mkOption {
              type = types.str;
              readOnly = true;
              default = "${config.scheme}://127.0.0.1:${toString config.port}";
              description = "Local url of the service";
            };
          };
        }
      )
    );
  };

  flake.dns.land.anish.SECRETS.cloudflare-dns.hosts = lib.unique (map (node: node.HOST) sites);

  flake.modules.nixos.common =
    { config, ... }:
    let
      hostSites = lib.filter (node: node.HOST == config.networking.hostName) sites;
      tailnet = lib.filter (node: node.TAILNET) hostSites;
      public = lib.filter (node: !node.TAILNET) hostSites;
    in
    lib.mkIf (hostSites != [ ]) {
      security.acme = {
        acceptTerms = true;
        defaults = {
          email = meta.email;
          dnsProvider = "cloudflare";
          dnsResolver = "1.1.1.1:53";
          credentialFiles.CLOUDFLARE_DNS_API_TOKEN_FILE = config.age.secrets.cloudflare-dns.path;
        };
        certs =
          lib.listToAttrs (map (node: lib.nameValuePair node.FQDN { }) public)
          // lib.optionalAttrs (tailnet != [ ]) {
            ${meta.tailnetDomain}.domain = "*.${meta.tailnetDomain}";
          };
      };

      services.caddy = {
        enable = true;
        virtualHosts = lib.listToAttrs (
          map (
            node:
            lib.nameValuePair node.FQDN {
              useACMEHost = if node.TAILNET then meta.tailnetDomain else node.FQDN;
              extraConfig = ''
                tls {
                  protocols tls1.3
                }
                ${siteBlock node}
              '';
            }
          ) hostSites
        );
      };

      networking.firewall.allowedTCPPorts = lib.mkIf (public != [ ]) [
        80
        443
      ];
      networking.firewall.interfaces.tailscale0.allowedTCPPorts = lib.mkIf (tailnet != [ ]) [ 443 ];
    };
}
