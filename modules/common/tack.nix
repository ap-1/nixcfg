{ inputs, ... }:
{
  flake.modules.nixos.tack =
    { pkgs, ... }:
    {
      programs.tack = {
        enable = true;
        package = inputs.tack.packages.${pkgs.stdenv.hostPlatform.system}.tack;
      };
    };

  flake.modules.darwin.tack =
    { pkgs, ... }:
    {
      environment.systemPackages = [ inputs.tack.packages.${pkgs.stdenv.hostPlatform.system}.tack ];
    };
}
