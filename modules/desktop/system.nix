{
  flake.modules.nixos.desktop = {
    time.timeZone = "America/New_York";

    programs.nix-ld.enable = true;
    services.bootvine.enable = true;
  };
}
