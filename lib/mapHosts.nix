{
  lib,
  self,
  ...
}: let
  inherit (lib.filesystem) readDir;
  inherit (lib.lists) remove;
  inherit (lib.strings) hasPrefix;
  inherit (lib.attrsets) attrNames filterAttrs;

  /**
  List the host directories directly under `path`. Files, and directories
  whose names start with `_`, are skipped.

  # Type

  ```
  hostDirs :: Path -> [String]
  ```

  # Arguments

  - [path] The directory to read.
  */
  hostDirs = path:
    attrNames (
      filterAttrs (name: type: type == "directory" && !hasPrefix "_" name) (readDir path)
    );

  /**
  Names of the directories in `hosts/`, excluding `containers`.

  # Type

  ```
  hostNames :: [String]
  ```
  */
  hostNames = remove "containers" (hostDirs "${self}/hosts");

  /**
  Names of the directories in `hosts/containers/`.

  # Type

  ```
  containerNames :: [String]
  ```
  */
  containerNames = hostDirs "${self}/hosts/containers";
in {
  inherit hostNames containerNames;

  /**
  All host and container names: `hostNames` followed by `containerNames`.

  # Type

  ```
  mapHosts :: [String]
  ```
  */
  mapHosts = hostNames ++ containerNames;
}
