{ inputs, ... }:
{
  flake.modules.homeManager.desktop =
    { lib, pkgs, ... }:
    let
      inherit (pkgs.stdenv.hostPlatform) system;
      inherit (inputs.nixpkgs-tsrs.legacyPackages.${system}) tsrs;

      # use tsrs for type-aware rules
      oxlint = pkgs.writeShellScript "oxlint" ''
        export OXLINT_TSGOLINT_PATH=${lib.getExe' tsrs "tsrs-lint"}
        exec ${lib.getExe pkgs.oxlint} "$@"
      '';
    in
    {
      xdg.configFile."autolith/init.lisp".text = ''
        (declare-lode :system "autolith-lsp"
                      :source `(:file ,(namestring (asdf:system-source-directory "autolith"))))
      '';

      xdg.configFile."autolith/lsp.sexp".text = ''
        (:version 1
         :servers ((:name "rust-analyzer"
                    :command "${lib.getExe pkgs.rust-analyzer}"
                    :extensions (".rs")
                    :language-id "rust"
                    :root-markers ("Cargo.lock"))
                   (:name "nib"
                    :command "${lib.getExe' inputs.nib.packages.${system}.default "nib"}"
                    :arguments ("lsp")
                    :extensions (".nix")
                    :language-id "nix"
                    :root-markers (".git"))
                   (:name "tsrs"
                    :command "${lib.getExe' tsrs "tsrs"}"
                    :arguments ("--lsp" "-stdio")
                    :extensions (".ts" ".mts" ".cts" (".tsx" "typescriptreact")
                                 (".js" "javascript") (".mjs" "javascript") (".cjs" "javascript")
                                 (".jsx" "javascriptreact"))
                    :language-id "typescript"
                    :root-markers (".git"))
                   (:name "oxlint"
                    :command "${oxlint}"
                    :arguments ("--lsp")
                    :extensions (".ts" ".mts" ".cts" (".tsx" "typescriptreact")
                                 (".js" "javascript") (".mjs" "javascript") (".cjs" "javascript")
                                 (".jsx" "javascriptreact") (".svelte" "svelte"))
                    :language-id "typescript"
                    :root-markers (".oxlintrc.json"))))
      '';
    };
}
