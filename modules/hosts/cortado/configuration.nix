{
  config,
  lib,
  self,
  ...
}:
{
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
  };
}
