{ inputs, ... }: {
  flake.modules.homeManager.desktop =
    { pkgs, ... }:
    let
      inherit (pkgs.stdenv.hostPlatform) isDarwin system;
      nib = inputs.nib.packages.${system};
      zedData = if isDarwin then "Library/Application Support/Zed" else ".local/share/zed";
    in
    {
      home.packages = [
        nib.default
        pkgs.go
        pkgs.gopls
      ];

      # TODO: nib not yet in zed's extension registry
      home.file."${zedData}/extensions/installed/nib".source = nib.zed-extension;

      programs.zed-editor = {
        enable = true;
        installRemoteServer = true;
        extensions = [
          "nix"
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
          languages.Nix.language_servers = [
            "nib"
            "!nil"
            "!nixd"
            "..."
          ];
        };
      };
    };
}
