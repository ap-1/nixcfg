{ inputs, ... }:
{
  flake.modules.nixos.desktop-packages = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      wiremix # pipewire tui
      impala # iwd tui
      bluetui
      librepods
      bitwarden-desktop
    ];
  };

  flake.modules.darwin.desktop-packages = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      darwin.PowerManagement
    ];
  };

  flake.modules.homeManager.desktop-packages =
    {
      pkgs,
      lib,
      ...
    }:
    {
      home.packages =
        with pkgs;
        [
          (
            # electron doesn't detect oo7 under hyprland
            if stdenv.hostPlatform.isLinux then
              symlinkJoin {
                inherit (element-desktop) name meta;
                paths = [ element-desktop ];
                nativeBuildInputs = [ makeWrapper ];
                postBuild = ''
                  wrapProgram $out/bin/element-desktop --add-flags --password-store=gnome-libsecret
                '';
              }
            else
              element-desktop
          )
          signal-desktop
          jujutsu
          rustup
          elan
          inputs.autolith.packages.${stdenv.hostPlatform.system}.default
        ]
        ++ lib.optionals (lib.meta.availableOn stdenv.hostPlatform slack) [
          slack
        ]
        ++ lib.optionals stdenv.hostPlatform.isDarwin [
          bitwarden-desktop
        ]
        ++ lib.optionals stdenv.hostPlatform.isLinux [
          # TODO: https://github.com/NixOS/nixpkgs/pull/590129
          (bluebubbles.overrideAttrs (old: {
            env = old.env // {
              FFMPEGKIT_LOCAL_DIR = "${
                fetchzip {
                  name = "ffmpeg-kit-linux-x86_64-min-8.1.2";
                  url = "https://github.com/sk3llo/ffmpeg_kit_flutter/releases/download/8.1.2-min/ffmpeg-kit-linux-x86_64-min-8.1.2.tar.gz";
                  hash = "sha256-O5hDf12HfUzKxemp1IIuWTYd48rdPYEIIbUSP0gVRcU=";
                  stripRoot = false;
                }
              }/ffmpeg-kit";
            };
          }))
          prismlauncher
          foot
          libnotify
          nerd-fonts.fira-code
          wl-clipboard
          cliphist
          wl-kbptr
          wlrctl
          ydotool
        ];
    };
}
