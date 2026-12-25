{ config, inputs, ... }:
let
  settings.home-manager = {
    backupFileExtension = "backup";
    useGlobalPkgs = true;
    useUserPackages = true;
    users.anish.imports = [ config.flake.modules.homeManager.common ];
  };
in
{
  flake.modules.nixos.common.imports = [
    inputs.home-manager.nixosModules.home-manager
    settings
  ];

  flake.modules.darwin.common.imports = [
    inputs.home-manager.darwinModules.home-manager
    settings
  ];
}
