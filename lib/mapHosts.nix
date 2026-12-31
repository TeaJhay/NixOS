{
  lib,
  self,
  ...
}: let
  inherit (lib.filesystem) readDir;
  inherit (lib.lists) remove;
  inherit (lib.strings) hasPrefix;
  inherit (lib.attrsets) attrNames filterAttrs;
  hostDirs = path:
    attrNames (
      filterAttrs (name: type: type == "directory" && !hasPrefix "_" name) (readDir path)
    );
  hostNames = remove "containers" (hostDirs "${self}/hosts");
  containerNames = hostDirs "${self}/hosts/containers";
in {
  inherit hostNames containerNames;
  mapHosts = hostNames ++ containerNames;
}
