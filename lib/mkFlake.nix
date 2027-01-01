{...}: let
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
