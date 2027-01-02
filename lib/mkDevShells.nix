{
  self,
  lib,
  inputs,
  ...
}: let
  /**
  Build the dev shells for one system. The `default` shell provides every
  package in `self.packages` for that system.

  # Type

  ```
  mkDevShells :: String -> AttrSet Derivation
  ```

  # Arguments

  - [system] The system to build the shell for, such as `"x86_64-linux"`.

  # Example

  ```nix
  devShells = forAllSystems mkDevShells;
  ```

  Then enter the shell with:

  ```bash
  nix develop
  ```
  */
  mkDevShells = system: let
    pkgs = inputs.nixpkgs.legacyPackages.${system};
  in {
    default = pkgs.mkShell {
      packages = builtins.attrValues self.packages.${system};
    };
  };
in {
  inherit mkDevShells;
}
