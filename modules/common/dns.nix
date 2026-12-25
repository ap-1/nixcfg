{ config, lib, ... }:
let
  inherit (config.dns) hosts;

  settings = relays: cacheDir: {
    listen_addresses = [
      "127.0.0.1:53"
      "[::1]:53"
    ];
    server_names = [
      "quad9-dnscrypt-ip4-filter-pri"
      "quad9-dnscrypt-ip4-filter-alt"
      "quad9-dnscrypt-ip4-filter-alt2"
    ];
    # resolves the list urls when the cache is empty or stale
    bootstrap_resolvers = [
      "9.9.9.9:53"
      "149.112.112.112:53"
    ];
    ignore_system_dns = true;
    log_level = 1;
    sources = {
      quad9 = {
        urls = [ "https://quad9.net/dnscrypt/quad9-resolvers.md" ];
        minisign_key = "RWQBphd2+f6eiAqBsvDZEBXBGHQBJfeG6G+wJPPKxCZMoEQYpmoysKUN";
        cache_file = "${cacheDir}/quad9-resolvers.md";
        prefix = "quad9-";
      };
      relays = {
        urls = [
          "https://raw.githubusercontent.com/DNSCrypt/dnscrypt-resolvers/master/v3/relays.md"
          "https://download.dnscrypt.info/resolvers-list/v3/relays.md"
        ];
        minisign_key = "RWQf6LRCGA9i53mlYecO4IzT51TGPpvWucNSCh1CBM0QTaLn73Y7GFO3";
        cache_file = "${cacheDir}/relays.md";
      };
    };
    anonymized_dns = {
      routes = [
        {
          server_name = "*";
          via = relays;
        }
      ];
      # never bypass the relays
      skip_incompatible = true;
    };
  };
in
{
  dns.node.options.DNSCRYPT.relays = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    description = "Anonymizing relays";
  };

  flake.modules.nixos.common = { config, ... }: {
    services.dnscrypt-proxy = {
      enable = true;
      upstreamDefaults = false;
      settings = settings hosts.${config.networking.hostName}.DNSCRYPT.relays "/var/cache/dnscrypt-proxy";
    };

    # tailscale routes its domain through resolved
    services.resolved.settings.Resolve = {
      DNS = [
        "127.0.0.1"
        "::1"
      ];
      # route all lookups here instead of dhcp-provided servers
      Domains = [ "~." ];
    };
  };

  flake.modules.darwin.common = { config, lib, ... }: {
    services.dnscrypt-proxy = {
      enable = true;
      settings =
        settings hosts.${config.networking.hostName}.DNSCRYPT.relays config.users.users._dnscrypt-proxy.home
        // {
          # binds port 53 as root, then drops to the service user
          user_name = "_dnscrypt-proxy";
        };
    };

    # TODO: https://github.com/nix-darwin/nix-darwin/issues/1408
    launchd.daemons.dnscrypt-proxy.serviceConfig = {
      UserName = lib.mkForce null;
      GroupName = lib.mkForce null;
    };

    networking.dns = [
      "127.0.0.1"
      "::1"
    ];
  };
}
