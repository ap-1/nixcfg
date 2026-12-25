{ config, inputs, ... }:
let
  home = config.flake.modules.homeManager;
in
{
  flake.modules.darwin.desktop = {
    imports = [ inputs.srvos.darwinModules.desktop ];

    home-manager.users.anish.imports = [ home.desktop ];
  };

  flake.modules.nixos.desktop = {
    imports = [ inputs.srvos.nixosModules.desktop ];

    home-manager.users.anish.imports = [
      home.desktop
      home.linux-desktop
    ];

    time.timeZone = "America/New_York";

    programs.nix-ld.enable = true;
    services.bootvine.enable = true;
  };
}
