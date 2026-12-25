{ inputs, ... }:
{
  flake.modules.nixos.common.imports = [ inputs.agenix.nixosModules.default ];
  flake.modules.darwin.common.imports = [ inputs.agenix.darwinModules.default ];
}
