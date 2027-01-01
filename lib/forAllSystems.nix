{lib, ...}: let
  inherit (lib.systems) flakeExposed;
  inherit (lib.attrsets) genAttrs;
  forAllSystems = genAttrs flakeExposed;
in {
  inherit forAllSystems;
}
