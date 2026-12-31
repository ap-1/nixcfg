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
        ;; TODO: https://github.com/lambda-symbolics/autolith/issues/412
        (uiop/configuration::compute-user-cache)
        (setf (second (assoc t (first asdf::*output-translations*)))
              (merge-pathnames "**/*.*" uiop:*user-cache*))
        (declare-lode :system "autolith-acp"
                      :source '(:file "${inputs.autolith-acp}/"))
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
