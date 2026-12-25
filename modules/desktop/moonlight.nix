{ ... }:
{
  flake.modules.nixos.desktop = {
    programs.moonlight-qt = {
      enable = true;
      capSysNice = true;
    };
  };

  flake.modules.homeManager.desktop =
    { pkgs, lib, ... }:
    {
      home.packages = lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ pkgs.moonlight-qt ];
    };
}
