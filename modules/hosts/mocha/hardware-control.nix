{
  flake.dns.land.anish.ts.fans = {
    HOST = "mocha";
    PROXY.port = 11987;
  };

  flake.modules.nixos.mocha = { pkgs, ... }: {
    # Fan curves (CoolerControl)
    programs.coolercontrol.enable = true;

    # RGB (OpenRGB)
    services.hardware.openrgb = {
      enable = true;
      package = pkgs.openrgb-with-all-plugins;
      motherboard = "amd";
      server.port = 6742;
    };

    # Necessary for some B650/AMD boards to see the SMBus
    boot.kernelParams = [ "acpi_enforce_resources=lax" ];

    environment.systemPackages = [ pkgs.i2c-tools ];
  };
}
