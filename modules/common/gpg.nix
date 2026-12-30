{ config, inputs, ... }:
{
  flake.modules.homeManager.common =
    { pkgs, ... }:
    {
      home.packages = with inputs.nixpkgs-sequoia.legacyPackages.${pkgs.stdenv.hostPlatform.system}; [
        sequoia-sq
        sequoia-chameleon-gnupg
      ];

      home.file.".gnupg/gpg.conf".text = ''
        default-key ${config.flake.meta.signingKey}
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
