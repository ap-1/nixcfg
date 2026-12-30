{
  flake.modules.homeManager.desktop =
    { lib, pkgs, ... }:
    {
      xdg.configFile."autolith/init.lisp".text = ''
        (setf *structural-program* "${lib.getExe pkgs.ast-grep}")
        (declare-lode :system "autolith-structural"
                      :source `(:file ,(namestring (asdf:system-source-directory "autolith"))))
      '';
    };
}
