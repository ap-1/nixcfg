{
  flake.modules.homeManager.desktop =
    { lib, pkgs, ... }:
    let
      # TODO: https://github.com/zed-industries/extensions/pull/7431
      extension =
        pkgs.runCommandLocal "zed-common-lisp-extension"
          {
            src = pkgs.fetchzip {
              url = "https://github.com/etyurkin/zed-cl/releases/download/v1.1.2/zed-cl-extension.zip";
              hash = "sha256-AZ1caKS8aB2GdRv0jnwx0hjqxXs8KKqFEGkzDPGs68A=";
              stripRoot = false;
            };
            grammar = pkgs.pkgsCross.wasi32.tree-sitter-grammars.tree-sitter-commonlisp;
          }
          ''
            cp -r --no-preserve=mode $src $out
            install -Dm644 $grammar/parser.wasm $out/grammars/commonlisp.wasm
          '';

      buildZedCl =
        args:
        pkgs.rustPlatform.buildRustPackage (
          finalAttrs:
          {
            version = "1.1.2";
            src = pkgs.fetchFromGitHub {
              owner = "etyurkin";
              repo = "zed-cl";
              tag = "v${finalAttrs.version}";
              hash = "sha256-Qe5UXUziJ6/37J3Yt8aMJSqM5CuhTCBkE/fczJA4+PE=";
            };
            grammar = pkgs.fetchFromGitHub {
              owner = "tree-sitter-grammars";
              repo = "tree-sitter-commonlisp";
              rev = "4d2a2247bb0ec117193ef33e3ce546a6781c5bf5";
              hash = "sha256-u6cY4vb/4gBz0XfaQEvT3UYb+7aS5ae2tn/WyxBOVl0=";
            };
            # upstream never stops sbcl
            idleExit = ''
              (sb-thread:make-thread
                (lambda ()
                  (loop with idle = 0
                        do (sleep 5)
                           (if (find "socket-client" (sb-thread:list-all-threads)
                                     :key (function sb-thread:thread-name) :test (function equal))
                               (setf idle 0)
                               (incf idle 5))
                           (when (>= idle 60) (sb-ext:exit)))))
            '';
            cargoRoot = "src/${finalAttrs.pname}";
            buildAndTestSubdir = finalAttrs.cargoRoot;
            postPatch = ''
              mkdir grammars
              cp -r --no-preserve=mode $grammar grammars/commonlisp
              substituteInPlace src/zed-cl-common/src/master_repl.rs \
                --replace-fail '"--load"' "\"--eval\", r#\"$idleExit\"#, \"--load\""
            '';
          }
          // args
        );

      zed-cl-kernel = buildZedCl {
        pname = "zed-cl-kernel";
        cargoHash = "sha256-ZHIkY6pirefl2VyccEnTZZ94KnccRaU+zPib+FO2304=";
      };

      zed-cl-lsp = buildZedCl {
        pname = "zed-cl-lsp";
        cargoHash = "sha256-Hmzom3jIa9JKk1rSIBF433bipxSctVF1UFfeUgXIVVA=";
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postInstall = ''
          wrapProgram $out/bin/zed-cl-lsp --suffix PATH : ${lib.makeBinPath [ pkgs.sbcl ]}
          ln -s ${zed-cl-kernel}/bin/zed-cl-kernel $out/bin
        '';
      };
    in
    {
      home.packages = [ zed-cl-lsp ];
      programs.zed-editor.localExtensions.common-lisp = extension;
    };
}
