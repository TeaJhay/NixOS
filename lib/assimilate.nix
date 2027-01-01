{lib, ...}: let
  /**
  Return the input unchanged.

  # Type

  ```
  identity :: a -> a
  ```

  # Arguments

  - [value] The value to return.

  # Example

  ```nix
  identity 1
  ```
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
