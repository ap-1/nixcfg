{ inputs, ... }:
{
  flake.modules.homeManager.cortado = {
    imports = [ inputs.rex.homeManagerModules.default ];

    programs.rex.enable = true;
  };
}
