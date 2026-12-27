{ inputs, ... }: {
  unfree = [
    "discord-phoenix"
    "discord-phoenix-icons"
    "discord-phoenix-payload"
    "discord-phoenix-unwrapped"
    "insert-dylib" # TODO: https://github.com/NixOS/nixpkgs/pull/607836
  ];

  flake.modules.homeManager.desktop = { pkgs, ... }: {
    imports = [ inputs.nixcord.homeModules.nixcord ];

    programs.nixcord = {
      enable = true;
      discord.phoenix = {
        enable = true;
        clientMod = "sunbird";
      };
      config.plugins.sunbird = {
        desktop-themes = {
          enable = true;
          theme = "Catppuccin Mocha";
        };
        fix-embeds.enable = true;
        mention-avatars.enable = pkgs.stdenv.hostPlatform.isDarwin;
        message-latency.enable = true;
        message-logger.enable = true;
        no-telemetry.enable = true;
        platform-indicators.enable = true;
        role-color-everywhere.enable = true;
        valid-user.enable = true;
      };
    };
  };
}
