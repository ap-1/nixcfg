{
  flake.modules.nixos.ssh.services.openssh.enable = true;

  flake.modules.homeManager.ssh =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      services.ssh-agent.enable = true;

      # rex shells inherit XDG_RUNTIME_DIR=/run/rex
      sshAuthSock.initialization.bash = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
        lib.mkForce ''export SSH_AUTH_SOCK="/run/user/$(id -u)/${config.services.ssh-agent.socket}"''
      );

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        settings."*" = {
          ServerAliveInterval = 60;
          ServerAliveCountMax = 3;
          IdentityFile = "~/.ssh/id_ed25519";
          AddKeysToAgent = "yes";
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
          IgnoreUnknown = "UseKeychain";
          UseKeychain = "yes";
        };
      };
    };
}
