{ inputs, ... }:
{
  flake.modules.homeManager.desktop =
    { pkgs, ... }:
    {
      home.packages = [ inputs.autolith.packages.${pkgs.stdenv.hostPlatform.system}.default ];

      # provides antigravity-cli models over acp
      xdg.configFile."autolith/init.lisp".text = ''
        (declare-lode :system "autolith-acp"
                      :source '(:file "${inputs.autolith-acp}/"))
      '';
    };
}
