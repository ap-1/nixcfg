{ inputs, ... }: {
  flake.modules.homeManager.desktop =
    { lib, pkgs, ... }:
    let
      inherit (pkgs.stdenv.hostPlatform) isDarwin system;
      nib = inputs.nib.packages.${system};
      zedData = if isDarwin then "Library/Application Support/Zed" else ".local/share/zed";

      nixInjections =
        let
          string = "(indented_string_expression (string_fragment) @content) @injection.host";
          near = "${string} (_ ${string})";
          concatenated = lib.foldl' (
            inner: _: "(binary_expression [${near} ${inner}])"
          ) "(binary_expression [${near}])" (lib.range 2 6);
          wrapped = "(_ ${string}) (_ (_ ${string})) ${concatenated} (_ ${concatenated})";

          attribute = language: name: strings: ''
            (binding
              attrpath: (attrpath (identifier) @_name)
              expression: [${strings}]
              (#match? @_name "${name}")
              (#set! injection.language "${language}"))
          '';

          comment = language: names: ''
            ((comment) @_comment
              .
              ${string}
              (#match? @_comment "^(#|/\\*)\\s*(${names})\\s*(\\*/)?$")
              (#set! injection.language "${language}"))
          '';
        in
        pkgs.writeText "injections.scm" (
          lib.concatStrings [
            (attribute "bash" "(^\\\\w+(Phase|Hook|Check)|(pre|post)[A-Z]\\\\w+|script)$" wrapped)
            (attribute "bash" "^buildCommand$" "${string} ${wrapped}")
            (attribute "python" "^testScript$" "${string} ${wrapped}")
            (comment "bash" "bash|sh")
            (comment "nginx" "nginx")
            (comment "nix" "nix")
            (comment "python" "python|py")
          ]
        );

      nixExtension =
        pkgs.runCommandLocal "zed-nix-extension"
          {
            src = pkgs.fetchurl {
              name = "zed-nix-0.1.5.tar.gz";
              url = "https://api.zed.dev/extensions/nix/0.1.5/download";
              hash = "sha256-tdpTAcwrY98Bkty++AaMRa+hmEoipNaoqWnBfjrdRTg=";
            };
          }
          ''
            mkdir $out
            tar -xzf $src -C $out
            cat ${nixInjections} >> $out/languages/nix/injections.scm
          '';
    in
    {
      home.packages = [
        nib.default
        pkgs.go
        pkgs.gopls
      ];

      home.file = {
        "${zedData}/extensions/installed/nix".source = nixExtension;
        # TODO: nib not yet in zed's extension registry
        "${zedData}/extensions/installed/nib".source = nib.zed-extension;
      };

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
