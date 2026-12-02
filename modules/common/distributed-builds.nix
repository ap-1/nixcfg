{ config, lib, ... }:
let
  meta = config.flake.meta;
  hosts = config.flake.hosts;

  builders = {
    cortado = {
      sshUser = "anish";
      systems = [ "aarch64-darwin" ];
      protocol = "ssh-ng";
      speedFactor = 2;
      supportedFeatures = [ "big-parallel" ];
    };

    mocha = {
      sshUser = "anish";
      systems = [ "x86_64-linux" ];
      protocol = "ssh-ng";
      speedFactor = 2;
      supportedFeatures = [
        "big-parallel"
        "kvm"
        "nixos-test"
      ];
    };
  };

  tailnetName = name: "${name}.${meta.tailnetDomain}";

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
      age.secrets.nixbuild-ssh-key.file = ../../secrets/nixbuild-ssh-key.age;
      age.secrets.nix-builder-ssh-key.file = ../../secrets/nix-builder-ssh-key.age;

      # accept offloaded builds from the other hosts
      users.users = lib.mkMerge (
        lib.mapAttrsToList (
          name: b:
          lib.mkIf (name == config.networking.hostName) {
            ${b.sshUser}.openssh.authorizedKeys.keys = [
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
            name: b:
            b
            // {
              hostName = tailnetName name;
              sshKey = config.age.secrets.nix-builder-ssh-key.path;
              inherit (hosts.${name}) maxJobs;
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
  flake.modules.nixos.distributed-builds = mkOffload "@wheel";
  flake.modules.darwin.distributed-builds = mkOffload "@admin";
}
