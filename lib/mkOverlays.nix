{
  self,
  lib,
  inputs,
  ...
}: let
  inherit (self.lib) mkPackages;
  mkOverlays = {
    default = final: _prev: mkPackages final.stdenv.hostPlatform.system;
  };
in {
  inherit mkOverlays;
}
