{
  flake.modules.homeManager.desktop =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      dataDir =
        if pkgs.stdenv.hostPlatform.isDarwin then "Library/Application Support/Zed" else ".local/share/zed";
    in
    {
      options.programs.zed-editor.localExtensions = lib.mkOption {
        type = lib.types.attrsOf lib.types.package;
        default = { };
      };

      config = {
        home.packages = [
          pkgs.go
          pkgs.gopls
        ];

        home.file = lib.mapAttrs' (
          name: source: lib.nameValuePair "${dataDir}/extensions/installed/${name}" { inherit source; }
        ) config.programs.zed-editor.localExtensions;

        programs.zed-editor = {
          enable = true;
          installRemoteServer = true;
          extensions = [
            "ini"
            "terraform"
            "swift"
            "lean4"
            "svelte"
            "toml"
            "oxc"
            "discord-presence"
            "git-firefly"
            "make"
            "sql"
          ];
          userSettings = {
            vim_mode = true;
            base_keymap = "VSCode";
          };
        };
      };
    };
}
