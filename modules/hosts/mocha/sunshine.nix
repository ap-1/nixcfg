{ config, ... }:
let
  meta = config.flake.meta;
in
{
  flake.modules.nixos.mocha-sunshine = { pkgs, ... }: {
    services.sunshine = {
      enable = true;
      autoStart = true;
      capSysAdmin = true; # Wayland/Hyprland screen capture
      openFirewall = true;
      settings.key_rightalt_to_key_win = "enabled";
      settings.csrf_allowed_origins = "https://sunshine.${meta.tailnetDomain}";
    };

    services.webProxy.sites.sunshine = ''
      reverse_proxy https://127.0.0.1:47990 {
        transport http {
          tls_insecure_skip_verify
        }
      }
    '';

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
