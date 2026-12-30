{
  lib,
  self,
  ...
}: let
  inherit (lib.filesystem) readDir;
  inherit (lib.lists) remove;
  inherit (lib.attrsets) attrValues filterAttrs;
  hostDirs = path:
    attrValues (
      filterAttrs (_: type: type == "directory") (readDir path)
    );
  hostNames = remove "containers" (hostDirs "${self}/hosts");
  containerNames = hostDirs "${self}/hosts/containers";
in {
  inherit hostNames containerNames;
  mapHosts = hostNames ++ containerNames;
}
