{ config, lib, ... }:
let
  meta = config.flake.meta;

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

  knownHosts = lib.concatMapAttrs (
    name: host:
    let
      hostNames = [
        name
        host.FQDN
      ]
      ++ lib.filter (address: address != null) [
        host.A
        host.AAAA
        host.PUBLIC.A
        host.PUBLIC.AAAA
      ];
    in
    {
      ${name} = {
        inherit hostNames;
        publicKey = host.SSH.key;
      };
    }
    // lib.optionalAttrs (host.SSH.mldsaKeyFile != null) {
      "${name}-mldsa44-ed25519" = {
        inherit hostNames;
        publicKeyFile = host.SSH.mldsaKeyFile;
      };
    }
  ) config.dns.hosts;
in
{
  dns.node.options.SSH = {
    key = lib.mkOption {
      type = lib.types.str;
      description = "Ed25519 host key";
    };
    mldsaKeyFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Post-quantum host key";
    };
  };

  flake.modules.nixos.common = {
    services.openssh = {
      enable = true;
      settings.PermitRootLogin = "no";
      inherit hostKeys;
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
