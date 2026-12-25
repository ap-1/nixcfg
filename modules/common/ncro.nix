{ inputs, ... }:
let
  port = 5050; # Default 5000 taken by AirPlay Receiver on macOS

  # iets rejects these in nix.conf
  daemonConfig = ''
    initial-connect-timeout = 60
    max-connect-timeout = 60
  '';

  mkNcro =
    ncroModule:
    { lib, ... }:
    {
      imports = [ ncroModule ];

      services.ncro = {
        enable = true;
        inherit port;
        settings = {
          upstreams = [
            {
              url = "https://cache.nixos.org";
              priority = 10;
              public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
              narinfo_timeout = "15s";
            }
            {
              url = "https://nix-community.cachix.org";
              priority = 20;
              public_key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
              narinfo_timeout = "15s";
            }
            {
              url = "https://devenv.cachix.org";
              priority = 30;
              public_key = "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw=";
            }
            {
              url = "https://cachix.cachix.org";
              priority = 40;
              public_key = "cachix.cachix.org-1:eWNHQldwUO7G2VkjpnjDbWwy4KQ/HNxht7H4SSoMckM=";
            }
            {
              url = "https://cache.lantian.pub/lantian";
              priority = 50;
              public_key = "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=";
            }
            {
              url = "https://cache.manic.systems";
              priority = 60;
              public_key = "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s=";
            }
            {
              url = "https://cache.numtide.com";
              priority = 70;
              public_key = "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=";
            }
            {
              url = "https://symbolics.cachix.org";
              priority = 80;
              public_key = "symbolics.cachix.org-1:Wdgpxequ4fzP4FAckIf4MqMG9OpNxWz6CttNwiGf4AI=";
            }
            {
              url = "https://cache.scottylabs.org";
              priority = 90;
              public_key = "deploy-01.scottylabs.org-1:TtFRYjsx76lUXkCDvobNkTFZGOeLZFKTzdKX9oyiCcY=";
            }
          ];

          cache = {
            db_path = "/var/lib/ncro/routes.db";
            negative_ttl = "10m";
          };

          logging = {
            level = "info";
            format = "json";
          };
        };
      };

      nix.settings = {
        # Route all substitution on this host through ncro
        substituters = lib.mkForce [ "http://localhost:${toString port}" ];
        http-connections = 100;
        fallback = lib.mkForce false;
        narinfo-cache-negative-ttl = 0;
      };
    };
in
{
  flake.modules.nixos.common = {
    imports = [ (mkNcro inputs.ncro.nixosModules.ncro) ];
    systemd.services.nix-daemon.environment.NIX_CONFIG = daemonConfig;
  };
  flake.modules.darwin.common = {
    imports = [ (mkNcro inputs.ncro.darwinModules.ncro) ];
    launchd.daemons.nix-daemon.serviceConfig.EnvironmentVariables.NIX_CONFIG = daemonConfig;
  };
}
