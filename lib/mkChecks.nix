{
  self,
  lib,
  inputs,
  ...
}: let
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
