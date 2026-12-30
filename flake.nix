{
  inputs = {
    main.url = "github:TeaJhay/Olympnix/main";
    nixpkgs.url = "github:NixOS/nixpkgs/master";
    ndg.url = "github:feel-co/ndg";
    ndg.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = {
    self,
    main,
    nixpkgs,
    ndg,
  }: let
    inherit (nixpkgs) lib;
    forAllSystems = lib.genAttrs ["x86_64-linux" "aarch64-linux"];
    perSystem = forAllSystems (system: let
      pkgs = nixpkgs.legacyPackages.${system};
      eval = builtins.head (builtins.attrValues main.nixosConfigurations);
      # NOTE: ndg can't find zstd or pkg-config in the sandbox, so this adds them
      ndgPkg = ndg.packages.${system}.default.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or []) ++ [pkgs.pkg-config];
        buildInputs = (old.buildInputs or []) ++ [pkgs.zstd];
        doCheck = false;
        postFixup =
          (old.postFixup or "")
          + ''
            patchelf --add-rpath ${lib.makeLibraryPath [pkgs.zstd]} $out/bin/ndg
          '';
      });

      siteTest = pkgs.writeShellApplication {
        name = "siteTest";
        runtimeInputs = with pkgs; [coreutils findutils darkhttpd watchexec];
        text = ''
          SITE=$(mktemp -d)
          darkhttpd "$SITE" --port 8099 &
          SERVER_PID=$!
          trap 'kill "$SERVER_PID" 2>/dev/null || true; rm -rf "$SITE"' EXIT
          watchexec --no-vcs-ignore -e md,nix,toml,css,js,html -i "result*" -i "build-test/**" \
            "nix build . -L && find $SITE -mindepth 1 -delete && cp -r --no-preserve=mode,timestamps result/. $SITE/"
        '';
      };

      # NOTE: sets up the json for custom options search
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
                  url = "https://github.com/TeaJhay/Olympnix/blob/main/${relPath}";
                  name = relPath;
                }
              )
              opt.declarations;
          };
      };
    in {
      devShell = pkgs.mkShell {
        packages = [
          pkgs.darkhttpd
          pkgs.watchexec
          ndgPkg
          siteTest
        ];
      };
      options = optionsDoc.optionsJSON;
      site =
        pkgs.runCommand "ndg-site" {
          nativeBuildInputs = [ndgPkg];
        } ''
          mkdir -p site-src
              
          (
            cd "${main}"
            # NOTE: Finds all markdown files in main 4 levels deep and copies them to site-src
            find . -maxdepth 4 -name '*.md' -exec cp --no-preserve=mode --parents -t "$OLDPWD/site-src" {} +
          )
          # NOTE: Copies all markdown files from the root of docs branch to site-src
          cp --no-preserve=mode "${self}"/*.md site-src/ 2>/dev/null || true
          cp -r --no-preserve=mode "${self}/blog" site-src/
          # NOTE: Makes site-src wriable
          chmod -R +w site-src
          # NOTE: Removes the mains readme if index.md is supplied, else if it's just readme, it moves it to index.md for ndg. (might be better using ndg options for this)
          if [ -f site-src/index.md ]; then
            rm -f site-src/README.md
          elif [ -f site-src/README.md ]; then
            mv site-src/README.md site-src/index.md
          fi
          # NOTE: copies assets from docs branch so custom.css and custom.js can be used + extra
          cp -r --no-preserve=mode "${self}/assets" .
          # NOTE: generates the site using ndg.toml into html, site-src as the inpurt dr, module options with the above ``nixosOptionsDoc`` pkgs  and outputs to the nix store path that becomes ./result when ``nix build .`` is run.
          ndg --config-file "${self}/ndg.toml" html --input-dir site-src --module-options "${optionsDoc.optionsJSON}/share/doc/nixos/options.json" --output-dir "$out"
        '';
      inherit siteTest;
    });
  in {
    packages = forAllSystems (system: {
      default = perSystem.${system}.site;
      options = perSystem.${system}.options;
      siteTest = perSystem.${system}.siteTest;
    });
    devShells = forAllSystems (system: {default = perSystem.${system}.devShell;});
  };
}
