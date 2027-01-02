{...}: let
  /**
  Assemble all of the flake's outputs from its inputs.

  # Type

  ```
  mkFlake :: { self :: Flake, lib :: AttrSet ?, ... } -> AttrSet
  ```

  # Arguments

  - [self] The flake itself.
  - [lib] Exported as the lib output. Defaults to inputs.nixpkgs.lib.

  # Example

  ```nix
  mkFlake inputs
  => {
    lib               # the lib argument
    devShells         # per system, from mkDevShells
    packages          # per system, from mkPackages
    formatter         # per system, from mkFormatter
    checks            # per system, from mkChecks
    overlays          # from mkOverlays
    nixosModules      # class "nixos" modules in modules/
    hjemModules       # class "hjem" modules in modules/
    nixosConfigurations  # from mkConfigurations
    hydraJobs         # from mkHydraJobs
  }
  ```

  # Warning

  The helper functions are read from self.lib, so the lib you pass must
  include them. Plain nixpkgs.lib, the default, does not.
  */
  mkFlake = {
    lib ? inputs.nixpkgs.lib,
    self,
    ...
  } @ inputs: let
    inherit (self.lib) getModules mkConfigurations forAllSystems mkDevShells mkPackages mkFormatter mkChecks mkOverlays mkHydraJobs;
  in {
    inherit lib;
    devShells = forAllSystems mkDevShells;
    packages = forAllSystems mkPackages;
    formatter = forAllSystems mkFormatter;
    checks = forAllSystems mkChecks;
    overlays = mkOverlays;
    nixosModules = getModules "nixos" "${self}/modules"; # all nixos-based modules
    hjemModules = getModules "hjem" "${self}/modules"; # all hjem-based modules
    nixosConfigurations = mkConfigurations; # makes configurations
    hydraJobs = mkHydraJobs;
  };
in {
  inherit mkFlake;
}
