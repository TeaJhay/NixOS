{
  self,
  lib,
  inputs,
  ...
}: let
  inherit (self.lib) mkPackages;

  /**
  The flake's overlays. `default` adds everything from `mkPackages` for the
  target system to a package set.

  # Type

  ```
  mkOverlays :: { default :: Overlay }
  ```

  # Example

  ```nix
  overlays = self.lib.mkOverlays;
  ```

  Then apply it in a NixOS module:

  ```nix
  nixpkgs.overlays = [ self.overlays.default ];
  ```

  # Note

  A package with the same name as one already in the package set replaces
  it. The added packages are whatever `mkPackages` builds for the system,
  so they don't pick up changes from other overlays through `final`.
  */
  mkOverlays = {
    default = final: _prev: mkPackages final.stdenv.hostPlatform.system;
  };
in {
  inherit mkOverlays;
}
