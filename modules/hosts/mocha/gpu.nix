{
  flake.modules.nixos.mocha-gpu = { ... }: {
    # Enables amdgpu overdrive
    boot.kernelParams = [ "amdgpu.ppfeaturemask=0xffffffff" ];

    services.lact = {
      enable = true;
      settings = {
        version = 7;
        daemon.log_level = "info";
        gpus."1002:747E-148C:2427-0000:03:00.0".power_cap = 244;
      };
    };
  };
}
