{
  self,
  lib,
  inputs,
  ...
}: let
  mkDevShells = system: let
    pkgs = inputs.nixpkgs.legacyPackages.${system};
  in {
    default = pkgs.mkShell {
      packages = builtins.attrValues self.packages.${system};
    };
  };
in {
  inherit mkDevShells;
}
