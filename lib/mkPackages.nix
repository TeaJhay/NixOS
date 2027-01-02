{
  self,
  lib,
  inputs,
  ...
}: let
  /**
  The flake's packages for one system, each taken from the `default`
  package of an input:

  - `nix-search-tv`: from the `nix-search-tv` input
  - `nvf`: from the `NVF` input

  # Type

  ```
  mkPackages :: String -> AttrSet Derivation
  ```

  # Arguments

  - [system] The system to get packages for, such as `"x86_64-linux"`.

  # Example

  ```nix
  packages = forAllSystems mkPackages;
  ```

  Then run one of them:

  ```bash
  nix run .#nvf
  ```
  */
  mkPackages = system: {
    nix-search-tv = inputs.nix-search-tv.packages.${system}.default;
    nvf = inputs.NVF.packages.${system}.default;
  };
in {
  inherit mkPackages;
}
