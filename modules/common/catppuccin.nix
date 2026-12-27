{ inputs, ... }: {
  flake.modules.homeManager.common = { ... }: {
    imports = [ inputs.catppuccin.homeModules.catppuccin ];

    catppuccin = {
      enable = true;
      autoEnable = false;
      flavor = "mocha";

      atuin.enable = true;
      bat.enable = true;
      dunst.enable = true;
      eza.enable = true;
      foot.enable = true;
      fzf.enable = true;
      hyprland.enable = true;
      mangohud.enable = true;
      rofi.enable = true;
      yazi.enable = true;
      zed.enable = true;
      zed.icons.enable = true;
      waybar.enable = true;
    };
  };
}
