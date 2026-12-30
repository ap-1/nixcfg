{ config, ... }:
let
  inherit (config.flake) meta;

  # nettle has no PQC, so use openssl
  sqPqcOverlay = _: prev: {
    sequoia-sq = prev.sequoia-sq.overrideAttrs (old: {
      cargoBuildNoDefaultFeatures = true;
      cargoBuildFeatures = [ "crypto-openssl" ];
      doCheck = false;
    });
  };

  # same for gpg-sq
  chameleonPqcOverlay = _: prev: {
    sequoia-chameleon-gnupg = prev.sequoia-chameleon-gnupg.overrideAttrs (old: {
      buildInputs = (old.buildInputs or [ ]) ++ [ prev.openssl ];
      cargoBuildNoDefaultFeatures = true;
      cargoBuildFeatures = [ "crypto-openssl" ];
    });
  };
in
{
  flake.modules.nixos.common.nixpkgs.overlays = [
    sqPqcOverlay
    chameleonPqcOverlay
  ];
  flake.modules.darwin.common.nixpkgs.overlays = [
    sqPqcOverlay
    chameleonPqcOverlay
  ];

  flake.modules.homeManager.common =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        sequoia-sq
        sequoia-chameleon-gnupg
      ];

      home.file.".gnupg/gpg.conf".text = ''
        default-key ${meta.signingKey}
      '';

      services.gpg-agent = {
        enable = true;
        enableZshIntegration = true;
        defaultCacheTtl = 604800;
        maxCacheTtl = 604800;
        pinentry.package =
          if pkgs.stdenv.hostPlatform.isDarwin then pkgs.pinentry_mac else pkgs.pinentry-curses;
      };
    };
}
