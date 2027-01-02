{...}: let
  /**
  Assemble all of the flake's outputs from its inputs.

  # Type

  ```
  mkFlake :: { self :: Flake, lib :: AttrSet ?, ... } -> AttrSet
  ```

  # Arguments

  - [self] The flake itself.
  - [lib] Exported as the `lib` output. Defaults to `inputs.nixpkgs.lib`.

  All other flake inputs are accepted too.

  # Outputs

  - `lib`: the `lib` argument
  - `devShells`, `packages`, `formatter`, `checks`: built for each system by `forAllSystems`
  - `overlays`: from `mkOverlays`
  - `nixosModules`: modules in `modules/` with class `nixos`
  - `hjemModules`: modules in `modules/` with class `hjem`
  - `nixosConfigurations`: from `mkConfigurations`
  - `hydraJobs`: from `mkHydraJobs`

  # Warning

  The helper functions are read from `self.lib`, which is the `lib` output
  set here. The `lib` you pass must therefore include them. Plain
  `nixpkgs.lib`, the default, does not.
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
