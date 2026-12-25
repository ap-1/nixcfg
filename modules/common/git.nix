{ config, ... }:
let
  meta = config.flake.meta;
in
{
  flake.modules.homeManager.common = { pkgs, ... }: {
    programs.git = {
      enable = true;
      signing = {
        format = "openpgp";
        key = meta.signingKey;
        signByDefault = true;
        signer = "${pkgs.sequoia-chameleon-gnupg}/bin/gpg-sq";
      };

      settings = {
        user = {
          name = meta.name;
          email = meta.email;
        };

        init.defaultBranch = "main";
        pull.rebase = true;
        push.autoSetupRemote = true;
        tag.gpgSign = true;
        color.ui = "auto";
      };
    };

    programs.jujutsu = {
      enable = true;
      settings = {
        user = {
          name = meta.name;
          email = meta.email;
        };
        signing = {
          backend = "gpg";
          key = meta.signingKey;
          behavior = "own";
          backends.gpg.program = "${pkgs.sequoia-chameleon-gnupg}/bin/gpg-sq";
        };
        ui.default-command = "log";
        templates.commit_trailers = "format_signed_off_by_trailer(self)";
      };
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
