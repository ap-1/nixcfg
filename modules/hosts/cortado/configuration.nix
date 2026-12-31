{
  config,
  lib,
  self,
  ...
}:
{
  flake.dns.land.anish.ts.cortado = {
    SYSTEM = {
      platform = "aarch64-darwin";
      desktop = true;
    };
    A = "100.64.0.9";
    AAAA = "fd7a:115c:a1e0::9";
    SSH.key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIN58RgxMAtPo7du0WeUKvhSx05rcBHqSHI9M0txrvsV8";
    NIX = {
      maxJobs = 6;
      cores = 4;
      ietsWorkers = 8;
    };
    BUILDER = {
      sshUser = "anish";
      protocol = "ssh-ng";
      speedFactor = 2;
      supportedFeatures = [ "big-parallel" ];
    };
    DNSCRYPT.relays = [
      "anon-cs-dc"
      "dnscry.pt-anon-atlanta-ipv4"
      "dnscry.pt-anon-toronto02-ipv4"
      "dnscry.pt-anon-detroit-ipv4"
    ];
  };

  flake.modules.darwin.cortado = {
    # Networking options
    networking = {
      localHostName = "cortado";
      computerName = "cortado";
      knownNetworkServices = [
        "Wi-Fi"
        "USB 10/100/1000 LAN"
        "Thunderbolt Bridge"
      ];
    };

    # Set Git commit hash for darwin-version
    system.configurationRevision = self.rev or self.dirtyRev or null;

    # Used for backwards compatibility, please read the changelog before changing.
    # $ darwin-rebuild changelog
    system.stateVersion = 6;

    home-manager.users.anish = {
      imports = [ config.flake.modules.homeManager.cortado ];
      home = {
        username = "anish";
        homeDirectory = lib.mkForce "/Users/anish";
        stateVersion = "25.11";
      };
    };

    # Unlock sudo via fingerprint
    security.pam.services.sudo_local.touchIdAuth = true;

    # Allow turning sleep off and on without a password
    security.sudo.extraConfig = ''
      anish ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1
    '';
  };
}
