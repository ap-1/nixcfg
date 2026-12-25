{ config, ... }:
let
  meta = config.flake.meta;

  # nettle has no PQC, so use openssl
  sqPqcOverlay = _: prev: {
    sequoia-sq = prev.sequoia-sq.overrideAttrs (old: {
      cargoBuildNoDefaultFeatures = true;
      cargoBuildFeatures = [ "crypto-openssl" ];
      doCheck = false;
    });
  };

  # crypto-rust backend and a bumped lock pull sequoia-openpgp 2.4, so gpg-sq handles pqc keys
  chameleonPqcOverlay = _: prev: {
    sequoia-chameleon-gnupg = prev.sequoia-chameleon-gnupg.overrideAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ prev.capnproto ];
      cargoDeps = prev.rustPlatform.importCargoLock {
        lockFile = ./Cargo.lock;
      };
      postPatch = (old.postPatch or "") + ''
        cp ${./Cargo.lock} Cargo.lock
      '';
      cargoBuildNoDefaultFeatures = true;
      cargoBuildFeatures = [
        "sequoia-openpgp/crypto-rust"
        "sequoia-openpgp/allow-experimental-crypto"
        "sequoia-openpgp/allow-variable-time-crypto"
      ];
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
