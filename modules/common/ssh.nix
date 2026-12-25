{ config, lib, ... }:
let
  meta = config.flake.meta;
  hosts = config.flake.hosts;

  knownHosts = lib.concatMapAttrs (
    name: host:
    let
      hostNames = [
        name
        "${name}.${meta.tailnetDomain}"
        host.tailnet.ipv4
        host.tailnet.ipv6
      ]
      ++ lib.optional (host ? publicIpv4) host.publicIpv4
      ++ lib.optional (host ? publicIpv6) host.publicIpv6;
    in
    {
      ${name} = {
        inherit hostNames;
        publicKey = host.sshKey;
      };
    }
    // lib.optionalAttrs (host ? mldsaHostKeyFile) {
      "${name}-mldsa44-ed25519" = {
        inherit hostNames;
        publicKeyFile = host.mldsaHostKeyFile;
      };
    }
  ) hosts;
in
{
  flake.modules.nixos.common = {
    services.openssh = {
      enable = true;
      settings.PermitRootLogin = "no";
      hostKeys = [
        {
          type = "ed25519";
          path = "/etc/ssh/ssh_host_ed25519_key";
        }
        {
          type = "mldsa44-ed25519";
          path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
        }
      ];
    };
    programs.ssh.knownHosts = knownHosts;
  };

  flake.modules.darwin.common = {
    services.openssh = {
      enable = true;
      extraConfig = "PermitRootLogin no";
      # TODO: add mldsa44-ed25519 once macOS has OpenSSH 10.6
      hostKeys = [
        {
          type = "ed25519";
          path = "/etc/ssh/ssh_host_ed25519_key";
        }
      ];
    };
    programs.ssh.knownHosts = knownHosts;
    users.users.anish.openssh.authorizedKeys = {
      keys = [ meta.sshKey ];
      keyFiles = [ meta.mldsaSshKeyFile ];
    };
  };

  flake.modules.homeManager.common =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      services.ssh-agent.enable = true;

      # Keep unlocked keys across home-manager switches
      systemd.user.services = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        ssh-agent.Unit.X-SwitchMethod = "keep-old";
      };

      # rex shells inherit XDG_RUNTIME_DIR=/run/rex
      sshAuthSock.initialization.bash = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
        lib.mkForce ''export SSH_AUTH_SOCK="/run/user/$(id -u)/${config.services.ssh-agent.socket}"''
      );

      # point gui apps at the nixpkgs agent instead of apple's
      launchd.agents.ssh-auth-sock = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        enable = true;
        config = {
          ProgramArguments = [
            (lib.getExe pkgs.bash)
            "-c"
            ''/bin/launchctl setenv SSH_AUTH_SOCK "$(${lib.getExe pkgs.getconf} DARWIN_USER_TEMP_DIR)/${config.services.ssh-agent.socket}"''
          ];
          RunAtLoad = true;
        };
      };

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        # use the same openssh as nixos on darwin instead of apple's
        package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin pkgs.openssh;
        settings."*" = {
          ServerAliveInterval = 60;
          ServerAliveCountMax = 3;
          IdentityFile = [
            "~/.ssh/id_mldsa44_ed25519"
            "~/.ssh/id_ed25519"
          ];
          AddKeysToAgent = "yes";
          HostKeyAlgorithms = "^ssh-mldsa44-ed25519-cert,ssh-mldsa44-ed25519";
        };
      };
    };
}
