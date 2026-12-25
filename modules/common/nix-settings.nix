{ config, lib, ... }:
let
  inherit (config.dns) hosts;
in
{
  dns.node.options.NIX = {
    maxJobs = lib.mkOption {
      type = lib.types.int;
      description = "Builds to run at once";
    };
    cores = lib.mkOption {
      type = lib.types.int;
      description = "Cores per build";
    };
    ietsWorkers = lib.mkOption {
      type = lib.types.int;
      description = "Evaluation workers";
    };
  };

  flake.modules.nixos.common =
    { config, ... }:
    let
      host = hosts.${config.networking.hostName}.NIX;
    in
    {
      nix.settings = {
        max-jobs = host.maxJobs;
        inherit (host) cores;

        # systemd-nspawn container tests in nixpkgs
        auto-allocate-uids = true;
        use-cgroups = true;
        extra-system-features = [ "uid-range" ];
        experimental-features = [
          "auto-allocate-uids"
          "cgroups"
        ];
      };
    };

  flake.modules.darwin.common =
    { config, pkgs, ... }:
    let
      host = hosts.${config.networking.hostName}.NIX;
    in
    {
      nix.package = pkgs.lixPackageSets.lix_2_96.lix;

      nix.settings = {
        max-jobs = host.maxJobs;
        inherit (host) cores;
      };
    };
}
