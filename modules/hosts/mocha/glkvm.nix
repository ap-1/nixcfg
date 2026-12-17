{
  flake.modules.nixos.mocha-glkvm = {
    services.keyd = {
      enable = true;
      keyboards.glkvm = {
        ids = [ "k:38eb:0003" ];
        settings.main.rightalt = "rightmeta";
      };
    };
  };
}
