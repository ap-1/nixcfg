{ inputs, ... }:
{
  flake.modules.homeManager.desktop =
    { pkgs, ... }:
    {
      home.packages = map (input: input.packages.${pkgs.stdenv.hostPlatform.system}.default) [
        inputs.autolith
        inputs.autolith-pi-ai
      ];

      # provides antigravity-cli models over acp
      xdg.configFile."autolith/init.lisp".text = ''
        (declare-lode :system "autolith-acp"
                      :source '(:file "${inputs.autolith-acp}/"))
        (declare-lode :system "autolith-pi-ai"
                      :source '(:file "${inputs.autolith-pi-ai}/"))
      '';

      xdg.configFile."autolith/tui.lisp".source = ./tui.lisp;
    };
}
