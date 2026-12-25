{ config, inputs, ... }:
{
  flake.dns.land.anish.ts.mocha = {
    SYSTEM = {
      platform = "x86_64-linux";
      desktop = true;
    };
    A = "100.64.0.10";
    AAAA = "fd7a:115c:a1e0::a";
    SSH = {
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFBu43o7nsVIt9KB1hpc+vCEY1CkROhQ01ZulhwtEs2j root@ap-1";
      mldsaKeyFile = ../../data/host-keys/mocha.mldsa44-ed25519.pub;
    };
    NIX = {
      maxJobs = 8;
      cores = 8;
      ietsWorkers = 12;
    };
    BUILDER = {
      sshUser = "anish";
      protocol = "ssh-ng";
      speedFactor = 2;
      supportedFeatures = [
        "big-parallel"
        "kvm"
        "nixos-test"
      ];
    };
    DNSCRYPT.relays = [
      "anon-cs-dc"
      "dnscry.pt-anon-chicago-ipv4"
      "anon-cs-il"
      "dnscry.pt-anon-atlanta-ipv4"
    ];
  };

  flake.modules.nixos.mocha = { pkgs, ... }: {
    # Use the systemd-boot EFI boot loader
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # AMD settings
    boot.kernelModules = [ "amdgpu" ];
    boot.kernelParams = [
      "amd_pstate=active"
      "amdgpu.dc=1"
    ];

    # CachyOS kernel (LTO, znver4-tuned)
    nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];
    boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-lto-zen4;

    # Btrfs optimizations
    fileSystems."/".options = [
      "subvol=@"
      "compress=zstd"
      "noatime"
    ];
    fileSystems."/home".options = [
      "subvol=@home"
      "compress=zstd"
      "noatime"
    ];

    # Enable OpenGL
    hardware.graphics = {
      enable = true;
      enable32Bit = true; # Steam
    };

    # Sunshine capture device
    services.sunshine.settings = {
      adapter_name = "/dev/dri/by-path/pci-0000:03:00.0-card";
      output_name = "0";
    };

    system.stateVersion = "25.05";

    home-manager.users.anish = {
      imports = [ config.flake.modules.homeManager.mocha ];
      home.stateVersion = "25.05";
    };
  };
}
