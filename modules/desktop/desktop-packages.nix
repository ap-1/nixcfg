{ inputs, ... }:
{
  unfree = [
    "antigravity-cli"
    "bluebubbles"
    "objectbox-linux" # bluebubbles
    "discord-canary"
    "discord-canary-unwrapped"
    "slack"
  ];

  flake.modules.nixos.desktop = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      wiremix # pipewire tui
      impala # iwd tui
      bluetui
      librepods
      bitwarden-desktop
    ];
  };

  flake.modules.darwin.desktop = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      darwin.PowerManagement
    ];
  };

  flake.modules.homeManager.desktop =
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
          antigravity-cli
          inputs.autolith.packages.${stdenv.hostPlatform.system}.default
        ]
        ++ lib.filter (lib.meta.availableOn stdenv.hostPlatform) [
          discord-canary
          slack
        ]
        ++ lib.optionals stdenv.hostPlatform.isDarwin [
          bitwarden-desktop
        ]
        ++ lib.optionals stdenv.hostPlatform.isLinux [
          bluebubbles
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
