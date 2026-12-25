{ inputs, ... }:
{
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
