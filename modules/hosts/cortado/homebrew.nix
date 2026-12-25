{ inputs, ... }:
{
  flake.modules.darwin.cortado = {
    imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

    system.primaryUser = "anish";

    nix-homebrew = {
      enable = true;
      user = "anish";
    };

    homebrew = {
      enable = true;
      onActivation.cleanup = "zap";
      casks = [
        "bluebubbles"
        "citrix-workspace"
        "figma"
        "grok-bot"
        "macfuse"
        "mouseless"
        "obs"
        "qflipper"
        "switchresx"
      ];
    };
  };
}
