{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (lib) mkOption types;
  inherit (config.dns) hosts;
  inherit (config.flake) modules;

  label = node: lib.head (lib.splitString "." node.FQDN);
  isDarwin = host: lib.hasSuffix "-darwin" host.SYSTEM.platform;

  address =
    description:
    mkOption {
      type = types.nullOr types.str;
      default = null;
      inherit description;
    };

  mkModules =
    bundles: name: host:
    [
      bundles.common
      bundles.${name}
      {
        networking.hostName = name;
        nixpkgs.hostPlatform = host.SYSTEM.platform;
      }
    ]
    ++ lib.optional host.SYSTEM.desktop bundles.desktop;
in
{
  options.dns.hosts = mkOption {
    type = types.lazyAttrsOf types.raw;
    readOnly = true;
    description = "SYSTEM nodes keyed by host name";
  };

  config.dns.hosts = lib.listToAttrs (
    map (node: lib.nameValuePair (label node) node) (
      lib.filter (node: node.SYSTEM != null) config.dns.nodes
    )
  );

  config.dns.node =
    { config, ... }:
    {
      options = {
        SYSTEM = mkOption {
          default = null;
          description = "Machine configured at this name";
          type = types.nullOr (
            types.submodule {
              options = {
                platform = mkOption {
                  type = types.str;
                  description = "Nix platform";
                };
                desktop = mkOption {
                  type = types.bool;
                  default = false;
                  description = "Whether to include the desktop bundle";
                };
              };
            }
          );
        };

        HOST = mkOption {
          type = types.nullOr (types.enum (lib.attrNames hosts));
          default = if config.SYSTEM != null then label config else null;
          description = "Host serving this name";
        };

        A = address "Tailnet ipv4 address";
        AAAA = address "Tailnet ipv6 address";
        PUBLIC = {
          A = address "Public ipv4 address";
          AAAA = address "Public ipv6 address";
        };
      };
    };

  config.flake.nixosConfigurations = lib.mapAttrs (
    name: host: inputs.nixpkgs.lib.nixosSystem { modules = mkModules modules.nixos name host; }
  ) (lib.filterAttrs (_: host: !isDarwin host) hosts);

  config.flake.darwinConfigurations = lib.mapAttrs (
    name: host: inputs.nix-darwin.lib.darwinSystem { modules = mkModules modules.darwin name host; }
  ) (lib.filterAttrs (_: isDarwin) hosts);
}
