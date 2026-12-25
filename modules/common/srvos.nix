{ inputs, ... }:
{
  flake.modules.nixos.common.imports = with inputs.srvos.nixosModules; [
    mixins-terminfo
    mixins-trusted-nix-caches
  ];

  flake.modules.darwin.common.imports = with inputs.srvos.darwinModules; [
    mixins-terminfo
    mixins-trusted-nix-caches
  ];
}
