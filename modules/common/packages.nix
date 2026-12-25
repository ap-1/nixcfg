let
  packages = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      nh
      rage
      ragenix
      jq
    ];
  };
in
{
  flake.modules.nixos.common = packages;
  flake.modules.darwin.common = packages;
}
