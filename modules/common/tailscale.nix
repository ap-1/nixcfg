{
  flake.modules.nixos.tailscale =
    { pkgs, ... }:
    {
      services.tailscale = {
        enable = true;
        useRoutingFeatures = "both"; # IP forwarding
        # TODO: https://github.com/tailscale/tailscale/issues/22807
        extraSetFlags = [
          "--ssh=false"
          "--advertise-exit-node"
        ];
        # TODO: https://github.com/tailscale/tailscale/pull/21758
        package = pkgs.tailscale.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [
            (pkgs.fetchpatch {
              url = "https://github.com/tailscale/tailscale/commit/d73d357b953a283bf736e422f57107efc66894e0.patch";
              hash = "sha256-WffaDq3XvpxqySbR38YVNQTATdAj6YltfpATO0E86zM=";
            })
          ];
        });
      };

      # Apply UDP GRO forwarding each time an interface comes up
      networking.networkmanager.dispatcherScripts = [
        {
          source = pkgs.writeScript "tailscale-udp-gro" ''
            #!${pkgs.runtimeShell}
            if [ "$2" = "up" ]; then
              ${pkgs.ethtool}/bin/ethtool -K "$1" rx-udp-gro-forwarding on rx-gro-list off 2>/dev/null || true
            fi
          '';
          type = "basic";
        }
      ];
    };

  flake.modules.darwin.tailscale =
    { pkgs, ... }:
    let
      package = pkgs.tailscale.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          # TODO: https://github.com/tailscale/tailscale/pull/18202
          (pkgs.fetchpatch {
            url = "https://github.com/tailscale/tailscale/commit/f417eda370d18792894d336cf1ee576a372cfc85.patch";
            hash = "sha256-JusxAIQ72Uqn6OMcA6xFn8OEqNLrmGZxoDQU6CBPLVs=";
          })
        ];
      });
    in
    {
      services.tailscale = {
        enable = true;
        inherit package;
        extraSetFlags = [
          "--ssh=false"
          "--advertise-exit-node=false"
          "--exit-node-allow-lan-access"
        ];
      };
    };
}
