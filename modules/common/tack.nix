{ inputs, ... }:
{
  flake.modules.nixos.common =
    { pkgs, ... }:
    {
      programs.tack = {
        enable = true;
        package = inputs.tack.packages.${pkgs.stdenv.hostPlatform.system}.tack;
      };
    };

  flake.modules.darwin.common =
    { pkgs, ... }:
    {
      environment.systemPackages = [ inputs.tack.packages.${pkgs.stdenv.hostPlatform.system}.tack ];
    };
}
