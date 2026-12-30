{
  flake.modules.homeManager.desktop =
    { lib, pkgs, ... }:
    {
      xdg.configFile."autolith/init.lisp".text = ''
        ;; show the contents of Rust types like Vec and String
        (setf *debug-adapter-program* "${lib.getExe' pkgs.lldb "lldb-dap"}"
              *debug-adapter-arguments*
              '("--pre-init-command"
                "command script import ${pkgs.rustc.unwrapped}/lib/rustlib/etc/lldb_lookup.py"))
        (declare-lode :system "autolith-debug"
                      :source `(:file ,(namestring (asdf:system-source-directory "autolith"))))
      '';
    };
}
