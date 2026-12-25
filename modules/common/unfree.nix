{ config, lib, ... }:
let
  allow.nixpkgs.config.allowUnfreePredicate = pkg: lib.elem (lib.getName pkg) config.unfree;
in
{
  options.unfree = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Unfree packages allowed on every host";
  };

  config.flake.modules = {
    nixos.common = allow;
    darwin.common = allow;
  };
}
