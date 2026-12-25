{ inputs, ... }:
{
  flake.modules.homeManager.desktop =
    { lib, pkgs, ... }:
    {
      imports = [ inputs.oh-my-pi.homeManagerModules.default ];

      programs.omp = {
        enable = true;
        package = pkgs.omp;
        settings = {
          setupVersion = 3;
          startup.setupWizard = false;
          startup.checkUpdate = false;
          theme.dark = "dark-catppuccin";
          theme.light = "light-catppuccin";
          symbolPreset = "nerd";
          composer.shape = "band";
          computer.enabled = true;
          python.interpreter = lib.getExe pkgs.python3;
        };
      };

      home.sessionVariables.PI_AGY_PATH = lib.getExe pkgs.antigravity-cli;

      # expose AX trees for computer use
      dconf.settings = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        "org/gnome/desktop/interface".toolkit-accessibility = true;
      };
    };

  flake.modules.nixos.desktop = {
    services.gnome.at-spi2-core.enable = true; # accessibility bus for computer use AX
  };
}
