{ config, inputs, ... }:
let
  inherit (config.flake) meta;
in
{
  flake.modules.homeManager.common =
    { lib, pkgs, ... }:
    let
      inherit (inputs.nixpkgs-sequoia.legacyPackages.${pkgs.stdenv.hostPlatform.system})
        sequoia-chameleon-gnupg
        ;
      gpg-sq = lib.getExe sequoia-chameleon-gnupg;
    in
    {
      programs.git = {
        enable = true;
        signing = {
          format = "openpgp";
          key = meta.signingKey;
          signByDefault = true;
          signer = gpg-sq;
        };

        settings = {
          user = {
            inherit (meta) name email;
          };

          init.defaultBranch = "main";
          pull.rebase = true;
          push.autoSetupRemote = true;
          tag.gpgSign = true;
          color.ui = "auto";

          alias = {
            dl = "log -p --ext-diff";
            ds = "show --ext-diff";
          };
        };
      };

      programs.jujutsu = {
        enable = true;
        settings = {
          user = {
            inherit (meta) name email;
          };
          signing = {
            backend = "gpg";
            key = meta.signingKey;
            behavior = "own";
            backends.gpg.program = gpg-sq;
          };
          ui.default-command = "log";
          templates.commit_trailers = "format_signed_off_by_trailer(self)";
        };
      };

      programs.difftastic = {
        enable = true;
        git.enable = true;
        jujutsu.enable = true;
      };

      programs.mergiraf = {
        enable = true;
        enableGitIntegration = true;
        enableJujutsuIntegration = true;
      };

      programs.gh = {
        enable = true;
        gitCredentialHelper.enable = true;
        settings = {
          git_protocol = "ssh";
        };
      };
    };
}
