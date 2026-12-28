{
  pkgs,
  system,
  ndg,
  olympnix,
}: let
  inherit (pkgs) lib;
  source = olympnix.outPath;
  repoPath = "https://github.com/TeaJhay/Olympnix/blob/main";

  # All markdown from main, keeping its directory layout.
  # Hidden directories (vendored plugin READMEs in .config etc.) are skipped.
  markdown = pkgs.runCommandLocal "olympnix-markdown" {} ''
    mkdir -p $out
    cd ${source}
    find . -name '*.md' -not -path '*/.*' -exec cp --parents --no-preserve=mode -t $out {} +
    cp README.md $out/index.md
  '';

  # Main's own pinned inputs, as its hosts receive them.
  inputs = import (source + "/.tack") {};

  # Evaluate the modules as a NixOS system (like main's mkHosts), so that
  # external modules get everything they expect: utils, modulesPath, etc.
  evaluated = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = {
      inherit inputs;
      self = olympnix;
    };
    modules = [
      (source + "/modules")
      {
        nixpkgs.hostPlatform = system;
        system.stateVersion = lib.trivial.release; # silences a warning
        # Required with no default. "role" turns on no particular host role.
        sys.role = "role";
        # Docs only: do not fail on settings for options that are not loaded.
        _module.check = false;
      }
    ];
  };

  # Only document this repo's option namespaces, not all of NixOS, and link
  # each option to its file on GitHub. Add to this list if you add a namespace.
  # (Filtering by file isn't enough: some external modules get credited to the
  # repo file that imports them.)
  namespaces = ["sys" "homelab"];

  onlyOlympnix = opt: let
    ours = builtins.filter (lib.hasPrefix "${source}/") (map toString opt.declarations);
  in
    opt
    // {
      visible = opt.visible && builtins.elem (builtins.head opt.loc) namespaces;
      declarations =
        map (decl: let
          path = lib.removePrefix "${source}/" decl;
        in {
          url = "${repoPath}/${path}";
          name = "<Olympnix/${path}>";
        })
        ours;
    };
in {
  packages.docs = ndg.packages.${system}.ndg-builder.override {
    title = "Olympnix Documentation";

    inputDir = markdown;

    evaluatedModules = evaluated;
    transformOptions = onlyOlympnix;

    moduleName = "Olympnix";

    generateSearch = true;
    highlightCode = true;
    optionsDepth = 3;
  };

  devShells.default = pkgs.mkShell {
    packages = [
      pkgs.darkhttpd
      pkgs.watchexec
      ndg.packages.${system}.ndg
    ];
  };
}
