{ inputs, ... }:
{
  flake.modules.homeManager.desktop =
    { pkgs, ... }:
    {
      home.packages = map (input: input.packages.${pkgs.stdenv.hostPlatform.system}.default) [
        inputs.autolith
        inputs.autolith-pi-ai
      ];

      xdg.configFile."autolith/init.lisp".text = ''
        (declare-lode :system "autolith-acp"
                      :source '(:file "${inputs.autolith-acp}/"))
        (declare-lode :system "autolith-keep-awake"
                      :source '(:file "${inputs.autolith-keep-awake}/"))
        (declare-lode :system "autolith-pi-ai"
                      :source '(:file "${inputs.autolith-pi-ai}/"))
        (declare-lode :system "autolith-rewind"
                      :source '(:file "${inputs.autolith-rewind}/"))
      '';

      xdg.configFile."autolith/tui.lisp".text = ''
        ${builtins.readFile ./tui.lisp}
        (load "${inputs.autolith-rewind}/client.lisp")
      '';
    };
}
