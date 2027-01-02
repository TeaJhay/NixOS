{
  self,
  lib,
  inputs,
  ...
}: let
  /**
  Jobs for Hydra to build, taken from this flake's outputs:

  - `hosts`: the top-level build of every NixOS configuration, keyed by host name
  - `packages`: the flake's `packages`, by system
  - `devShells`: the flake's `devShells`, by system

  # Type

  ```
  mkHydraJobs :: { hosts :: AttrSet Derivation, packages :: AttrSet, devShells :: AttrSet }
  ```

  # Example

  ```nix
  hydraJobs = self.lib.mkHydraJobs;
  ```

  # Note

  Unlike `mkChecks`, this is not a function and `hosts` is not filtered by
  system.
  */
  mkHydraJobs = {
    hosts =
      lib.mapAttrs (_: host: host.config.system.build.toplevel)
      self.nixosConfigurations;

    inherit (self) packages devShells;
  };
in {
  inherit mkHydraJobs;
}
