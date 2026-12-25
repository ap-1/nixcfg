{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (lib) mkOption types;
  inherit (config.dns) hosts nodes;
  meta = config.flake.meta;

  secrets = lib.concatMap (
    node: lib.mapAttrsToList (name: secret: secret // { inherit name; }) node.SECRETS
  ) nodes;

  decrypt =
    { config, ... }:
    {
      age.secrets = lib.mkMerge (
        map (secret: {
          ${secret.name} = {
            file = ../../secrets/${secret.file}.age;
          }
          // lib.filterAttrs (_: value: value != null) { inherit (secret) owner group mode; };
        }) (lib.filter (secret: lib.elem config.networking.hostName secret.hosts) secrets)
      );
    };

  setting =
    description:
    mkOption {
      type = types.nullOr types.str;
      default = null;
      inherit description;
    };
in
{
  dns.node =
    { config, ... }:
    {
      options.SECRETS = mkOption {
        default = { };
        description = "Age secrets used by this name";
        type = types.attrsOf (
          types.submodule (
            { name, ... }:
            {
              options = {
                file = mkOption {
                  type = types.str;
                  default = name;
                  description = "Name of the file in secrets/";
                };
                hosts = mkOption {
                  type = types.listOf (types.enum (lib.attrNames hosts));
                  default =
                    if config.HOST != null then
                      [ config.HOST ]
                    else
                      throw "${config.FQDN} has no HOST, so its secret ${name} needs hosts";
                  description = "Hosts that decrypt the secret";
                };
                owner = setting "Owner of the decrypted file";
                group = setting "Group of the decrypted file";
                mode = setting "Mode of the decrypted file";
              };
            }
          )
        );
      };
    };

  flake.modules.nixos.common.imports = [
    inputs.agenix.nixosModules.default
    decrypt
  ];
  flake.modules.darwin.common.imports = [
    inputs.agenix.darwinModules.default
    decrypt
  ];

  # read by secrets.nix
  flake.secretRules = lib.zipAttrsWith (_: names: {
    publicKeys = [
      meta.sshKey
    ]
    ++ map (name: hosts.${name}.SSH.key) (lib.unique (lib.concatLists names));
  }) (map (secret: { "secrets/${secret.file}.age" = secret.hosts; }) secrets);
}
