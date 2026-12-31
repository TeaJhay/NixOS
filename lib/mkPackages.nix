{
  self,
  lib,
  inputs,
  ...
}: let
  mkPackages = system: {
    nix-search-tv = inputs.nix-search-tv.packages.${system}.default;
    nvf = inputs.NVF.packages.${system}.default;
  };
in {
  inherit mkPackages;
}
