{ config, lib, ... }:
let
  inherit (config.dns) hosts;
  builders = lib.filterAttrs (_: host: host.BUILDER != null) hosts;

  builderKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFXFfl3cS/7aQSHZY6dv8w8K3qW4ARBNfhQbFMY3eGuh nix-builder";

  nixbuild = "eu.nixbuild.net";
  nixbuildFeatures = [
    "benchmark"
    "big-parallel"
    "ca-derivations"
    "nixos-test"
    "uid-range"
  ];

  # offload to every builder except the host itself
  mkOffload =
    adminGroup:
    { config, ... }:
    let
      others = lib.filterAttrs (name: _: name != config.networking.hostName) builders;
    in
    {
      # accept offloaded builds from the other hosts
      users.users = lib.mkMerge (
        lib.mapAttrsToList (
          name: host:
          lib.mkIf (name == config.networking.hostName) {
            ${host.BUILDER.sshUser}.openssh.authorizedKeys.keys = [
              ''restrict,command="/run/current-system/sw/bin/nix-daemon --stdio" ${builderKey}''
            ];
          }
        ) builders
      );

      nix = {
        distributedBuilds = true;
        settings = {
          builders-use-substitutes = true;
          trusted-users = [
            "root"
            adminGroup
          ];
        };
        buildMachines =
          lib.mapAttrsToList (
            _: host:
            host.BUILDER
            // {
              hostName = host.FQDN;
              systems = [ host.SYSTEM.platform ];
              sshKey = config.age.secrets.nix-builder-ssh-key.path;
              inherit (host.NIX) maxJobs;
            }
          ) others
          ++ [
            {
              hostName = nixbuild;
              system = "x86_64-linux";
              protocol = "ssh-ng";
              maxJobs = 100;
              supportedFeatures = nixbuildFeatures ++ [ "kvm" ];
            }
            {
              hostName = nixbuild;
              system = "aarch64-linux";
              protocol = "ssh-ng";
              maxJobs = 100;
              supportedFeatures = nixbuildFeatures;
            }
          ];
      };

      programs.ssh = {
        knownHosts.nixbuild = {
          hostNames = [ nixbuild ];
          publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPIQCZc54poJ8vqawd8TraNryQeJnvH1eLpIDgbiqymM";
        };
        extraConfig = ''
          Host ${nixbuild}
            ServerAliveInterval 60
            IdentityFile ${config.age.secrets.nixbuild-ssh-key.path}
        '';
      };
    };
in
{
  dns.node.options.BUILDER = lib.mkOption {
    type = lib.types.nullOr (lib.types.attrsOf lib.types.anything);
    default = null;
    description = "nix.buildMachines settings";
  };

  flake.dns.land.anish.ts.SECRETS =
    lib.genAttrs
      [
        "nixbuild-ssh-key"
        "nix-builder-ssh-key"
      ]
      (_: {
        hosts = lib.attrNames hosts;
      });

  flake.modules.nixos.common = mkOffload "@wheel";
  flake.modules.darwin.common = mkOffload "@admin";
}
