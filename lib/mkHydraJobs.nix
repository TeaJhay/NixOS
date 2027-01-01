{
  self,
  lib,
  inputs,
  ...
}: let
  mkHydraJobs = {
    hosts =
      lib.mapAttrs (_: host: host.config.system.build.toplevel)
      self.nixosConfigurations;

    inherit (self) packages devShells;
  };
in {
  inherit mkHydraJobs;
}
