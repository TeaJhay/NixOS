{
  self,
  lib,
  inputs,
  ...
}: let
  /**
  Build the flake formatter for one system: a `fmt` script that runs
  `alejandra` on the given paths, or on the current directory if none are
  given. It passes `--exclude ../.tack` to `alejandra`.

  # Type

  ```
  mkFormatter :: String -> Derivation
  ```

  # Arguments

  - [system] The system to build the formatter for, such as `"x86_64-linux"`.

  # Example

  ```nix
  formatter = forAllSystems mkFormatter;
  ```

  Then format the flake, or a single file:

  ```bash
  nix fmt
  nix fmt -- flake.nix
  ```
  */
  mkFormatter = system: let
    pkgs = inputs.nixpkgs.legacyPackages.${system};
  in
    pkgs.writeShellScriptBin "fmt" ''
      if [ $# -eq 0 ]; then
        set -- .
      fi
      exec ${pkgs.lib.getExe pkgs.alejandra} --exclude ../.tack "$@"
    '';
in {
  inherit mkFormatter;
}
