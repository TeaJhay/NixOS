{lib, ...}: let
  inherit (lib.systems) flakeExposed;
  inherit (lib.attrsets) genAttrs;
  /**
  Build an attribute set with one entry per system in
  `lib.systems.flakeExposed`, typically for per-system flake outputs.

  # Type

  ```
  forAllSystems :: (String -> a) -> AttrSet a
  ```

  # Arguments

  - [f] A function that takes a system string, such as `"x86_64-linux"`, and returns the value for that system.

  # Example

  ```nix
  packages = forAllSystems (system: {
    default = nixpkgs.legacyPackages.${system}.hello;
  });
  => {
    x86_64-linux = { default = «derivation»; };
    aarch64-linux = { default = «derivation»; };
    # ...and the other exposed systems
  }
  ```
  */
  forAllSystems = genAttrs flakeExposed;
in {
  inherit forAllSystems;
}
