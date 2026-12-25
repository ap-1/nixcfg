{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config.flake) hosts modules;

  isDarwin = host: lib.hasSuffix "-darwin" host.system;

  mkModules =
    bundles: name: host:
    [
      bundles.common
      bundles.${name}
      {
        networking.hostName = name;
        nixpkgs.hostPlatform = host.system;
      }
    ]
    ++ lib.optional host.desktop bundles.desktop;
in
{
  flake.nixosConfigurations = lib.mapAttrs (
    name: host: inputs.nixpkgs.lib.nixosSystem { modules = mkModules modules.nixos name host; }
  ) (lib.filterAttrs (_: host: !isDarwin host) hosts);

  flake.darwinConfigurations = lib.mapAttrs (
    name: host: inputs.nix-darwin.lib.darwinSystem { modules = mkModules modules.darwin name host; }
  ) (lib.filterAttrs (_: isDarwin) hosts);
}
