{ inputs, ... }:
{
  flake.dns.land.anish.ts.macchiato = {
    SYSTEM = {
      platform = "aarch64-linux";
      desktop = true;
    };
    A = "100.64.0.5";
    AAAA = "fd7a:115c:a1e0::5";
    SSH.key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOYheUYlQZYREPgEKC/LEhgDLgzO0axxm5vTrzIBGIKg root@macchiato";
    NIX = {
      maxJobs = 6;
      cores = 4;
      ietsWorkers = 8;
    };
    DNSCRYPT.relays = [
      "anon-cs-dc"
      "dnscry.pt-anon-atlanta-ipv4"
      "dnscry.pt-anon-toronto02-ipv4"
      "dnscry.pt-anon-detroit-ipv4"
    ];
  };

  flake.modules.nixos.macchiato = {
    imports = [ inputs.nixos-apple-silicon.nixosModules.apple-silicon-support ];

    hardware.asahi = {
      enable = true;
      # non-redistributable, loaded from the ESP at boot
      peripheralFirmwareDirectory = null;
    };

    boot.blacklistedKernelModules = [ "appledrm" ];
    boot.extraModprobeConfig = "options appledrm enable_verbose_logging=1";

    # Use the systemd-boot EFI boot loader.
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = false;

    # Laptop power and lid handling
    services.upower.enable = true;
    services.logind.settings.Login.HandleLidSwitch = "suspend";

    system.stateVersion = "26.05";
    home-manager.users.anish.home.stateVersion = "26.05";
  };
}
