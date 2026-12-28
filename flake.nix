{
  inputs = {
    main.url = "github:TeaJhay/Olympnix/main";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    ndg.url = "github:feel-co/ndg";
    ndg.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = {
    self,
    main,
    nixpkgs,
    ndg,
  }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    inherit (nixpkgs) lib;
    ndgPkg = ndg.packages.${system}.default.overrideAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or []) ++ [pkgs.pkg-config];
      buildInputs = (old.buildInputs or []) ++ [pkgs.zstd];
    });

    eval = builtins.head (builtins.attrValues main.nixosConfigurations);

    optionsDoc = pkgs.nixosOptionsDoc {
      options = {
        inherit (eval.options) sys;
        inherit (eval.options) homelab;
      };
      transformOptions = opt:
        opt
        // {
          declarations =
            map (
              decl: let
                relPath = lib.removePrefix "${main}/" (toString decl);
              in {
                url = "https://github.com{relPath}";
                name = relPath;
              }
            )
            opt.declarations;
        };
    };
  in {
    packages.${system}.default =
      pkgs.runCommand "ndg-site" {
        nativeBuildInputs = [ndgPkg];
      } ''
        mkdir -p site-src

        (
          cd "${main}"
          find . -maxdepth 4 -name '*.md' -exec cp --no-preserve=mode --parents -t "$OLDPWD/site-src" {} +
        )

        # Copy all *.md files from the root of your docs branch (unquoted glob so *.md expands)
        cp --no-preserve=mode "${self}"/*.md site-src/ 2>/dev/null || true

        # Also copy from ./docs/ if you ever add a docs/ subfolder later
        if [ -d "${self}/docs" ]; then
          cp --no-preserve=mode -r "${self}/docs/." site-src/
        fi
        chmod -R +w site-src

           
             
        # Remove main's root README.md if docs provides a custom index.md (otherwise promote it)
        if [ -f site-src/index.md ]; then
          rm -f site-src/README.md
        elif [ -f site-src/README.md ]; then
          mv site-src/README.md site-src/index.md
        fi


        ndg --config-file "${self}/ndg.toml" html \
          --input-dir site-src \
          --module-options "${optionsDoc.optionsJSON}/share/doc/nixos/options.json" \
          --output-dir "$out"
      '';
  };
}
