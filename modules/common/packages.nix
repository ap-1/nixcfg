let
  packages = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      (runCommand "age-plugin-pq" { } ''
        mkdir -p $out/bin
        ln -s ${age}/bin/age-plugin-pq $out/bin/age-plugin-pq
      '')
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
