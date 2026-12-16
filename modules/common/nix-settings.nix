{ config, ... }:
let
  hosts = config.flake.hosts;
in
{
  flake.modules.nixos.nix-settings =
    {
      config,
      lib,
      pkgs,
      ...
    }:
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

      nixpkgs.config.allowUnfreePredicate =
        pkg:
        builtins.elem (lib.getName pkg) [
          "discord-canary"
          "discord-canary-unwrapped"
          "slack"
          "firefox-bin"
          "firefox-bin-unwrapped"
          "enhancer-for-youtube"
          "pay-by-privacy"
          "apple_cursor"
          "spotify"
          "steam"
          "steam-unwrapped"
          "open-webui"
          "bluebubbles"
          "objectbox-linux" # bluebubbles
          "antigravity-cli"
        ];
    };

  flake.modules.darwin.nix-settings =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      host = hosts.${config.networking.hostName};
    in
    {
      nix.package = pkgs.lixPackageSets.lix_2_96.lix;

      nix.settings = {
        max-jobs = host.maxJobs;
        inherit (host) cores;
      };

      nixpkgs.config.allowUnfreePredicate =
        pkg:
        builtins.elem (lib.getName pkg) [
          "discord-canary"
          "slack"
          "firefox-bin"
          "firefox-bin-unwrapped"
          "tailscale-gui"
          "enhancer-for-youtube"
          "pay-by-privacy"
          "apple_cursor"
          "spotify"
          "shottr"
          "mos"
          "antigravity-cli"
        ];
    };
}
