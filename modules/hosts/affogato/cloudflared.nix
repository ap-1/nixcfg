{ config, lib, ... }:
let
  tunnelId = config.dns.hosts.affogato.TUNNEL;

  tunneled = lib.filter (
    node: node.HOST == "affogato" && node.PROXY != null && node.PROXY.tunnel
  ) config.dns.nodes;

  ingress =
    { url, scheme, ... }:
    if scheme == "https" then
      {
        service = url;
        originRequest.noTLSVerify = true;
      }
    else
      url;
in
{
  dns.node.options.TUNNEL = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    description = "Id of the cloudflare tunnel this host runs";
  };

  flake.dns.land.anish.ts.affogato.SECRETS.cloudflared-tunnel = { };

  flake.modules.nixos.affogato =
    { config, ... }:
    {
      services.cloudflared = {
        enable = true;
        tunnels.${tunnelId} = {
          credentialsFile = config.age.secrets.cloudflared-tunnel.path;
          default = "http_status:404";
          ingress = lib.listToAttrs (map (node: lib.nameValuePair node.FQDN (ingress node.PROXY)) tunneled);
        };
      };

      # only allow post-quantum connections to cloudflare
      systemd.services."cloudflared-tunnel-${tunnelId}".environment.TUNNEL_POST_QUANTUM = "true";
    };
}
