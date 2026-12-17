{ config, ... }: {
  flake.modules.homeManager.mocha = {
    imports = with config.flake.modules.homeManager; [
      filechooser
      mocha-flatpak
      theme
      hyprland
      waybar
      mocha-games
    ];
  };

  flake.modules.nixos.mocha = {
    imports = with config.flake.modules.nixos; [
      mocha-configuration
      mocha-hardware-configuration
      mocha-networking
      mocha-memory
      mocha-gpu
      mocha-media-server
      mocha-immich
      mocha-stashapp
      mocha-suwayomi
      mocha-llama-server
      mocha-litellm
      mocha-cliproxyapi
      mocha-postgres
      mocha-hardware-control
      mocha-sunshine
      mocha-glkvm
      mocha-games
      mocha-flatpak
      filechooser
      rex
    ];
  };
}
