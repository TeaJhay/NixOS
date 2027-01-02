{
  self,
  lib,
  inputs,
  ...
}: let
  /**
  Build the flake checks for one system. The result contains:

  - every package in `self.packages` for that system
  - the top-level build of each NixOS configuration for that system, named `host-<name>`
  - `formatting`, which fails if `alejandra --check` finds unformatted files

  # Type

  ```
  mkChecks :: String -> AttrSet Derivation
  ```

  # Arguments

  - [system] The system to build checks for, such as `"x86_64-linux"`.

  # Example

  ```nix
  checks = forAllSystems mkChecks;
  ```

  # Note

  `self.packages.<system>` must exist. Entries added later win on a name
  clash: hosts replace packages, and `formatting` replaces either.
  */
  mkChecks = system: let
    pkgs = inputs.nixpkgs.legacyPackages.${system};
    hosts =
      lib.filterAttrs (
        _: host: host.pkgs.stdenv.hostPlatform.system == system
      )
      self.nixosConfigurations;
  in
    self.packages.${system}
    // lib.mapAttrs' (
      name: host: lib.nameValuePair "host-${name}" host.config.system.build.toplevel
    )
    hosts
    // {
      formatting = pkgs.runCommandLocal "check-formatting" {} ''
        ${lib.getExe pkgs.alejandra} --check ${self}
        touch $out
      '';
    };
in {
  inherit mkChecks;
}
