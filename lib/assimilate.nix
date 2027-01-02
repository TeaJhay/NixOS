{lib, ...}: let
  /**
  Recursively collect the paths of all `.nix` files in a directory,
  typically to pass to a module's `imports`.

  Files and directories whose names start with `_` are skipped, as are
  files without a `.nix` suffix. The files are only listed, not imported.

  # Type

  ```
  assimilate :: Path -> [Path]
  ```

  # Arguments

  - [d] The directory to scan.

  # Example

  Given this directory:

  ```
  modules/
  ├── _disabled.nix
  ├── audio.nix
  └── services/
      ├── notes.md
      └── web.nix
  ```

  ```nix
  assimilate ./modules
  => [ ./modules/audio.nix ./modules/services/web.nix ]
  ```

  # Note

  Symlinks to directories are not followed.
  */
  assimilate = d:
    builtins.readDir d
    |> builtins.mapAttrs (name: type:
      if lib.hasPrefix "_" name
      then []
      else if type == "directory"
      then assimilate (d + "/${name}")
      else lib.optionals (lib.hasSuffix ".nix" name) [(d + "/${name}")])
    |> builtins.attrValues
    |> builtins.concatLists;
in {
  inherit assimilate;
}
