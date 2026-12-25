{ config, ... }:
let
  node = config.flake.dns.land.anish.ts.sunshine;
in
{
  flake.dns.land.anish.ts.sunshine = {
    HOST = "mocha";
    PROXY = {
      port = 47990;
      scheme = "https";
    };
  };

  flake.modules.nixos.mocha = { pkgs, ... }: {
    services.sunshine = {
      enable = true;
      autoStart = true;
      capSysAdmin = true; # Wayland/Hyprland screen capture
      openFirewall = true;
      settings.key_rightalt_to_key_win = "enabled";
      settings.csrf_allowed_origins = "https://${node.FQDN}";
    };

    # Input configuration
    hardware.uinput.enable = true;
    services.udev.extraRules = ''
      KERNEL=="uinput", MODE="0660", GROUP="input", SYMLINK+="uinput"
    '';

    users.users.anish.extraGroups = [
      "input"
      "video"
      "render"
      "uinput"
    ];
  };
}
