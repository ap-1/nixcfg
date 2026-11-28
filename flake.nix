{
  description = "Configuration";

  outputs =
    { self }:
    let
      inputs = import ./.tack // {
        inherit self;
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.flake-parts.flakeModules.modules
        inputs.treefmt-nix.flakeModule
        inputs.terranix.flakeModule
        (inputs.import-tree ./modules)
      ];

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      perSystem = { ... }: {
        treefmt = {
          programs = {
            jsonfmt.enable = true;
            mdformat.enable = true;
            nixfmt.enable = true;
            shfmt.enable = true;
            stylua.enable = true;
          };
        };
      };
    };
}
