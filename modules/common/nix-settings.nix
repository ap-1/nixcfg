{ config, ... }:
let
  hosts = config.flake.hosts;
in
{
  flake.modules.nixos.common =
    { config, ... }:
    let
      host = hosts.${config.networking.hostName};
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
      host = hosts.${config.networking.hostName};
    in
    {
      nix.package = pkgs.lixPackageSets.lix_2_96.lix;

      nix.settings = {
        max-jobs = host.maxJobs;
        inherit (host) cores;
      };
    };
}
