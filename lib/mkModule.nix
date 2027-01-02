{lib, ...}: let
  inherit (lib) mkEnableOption mkOption;
  inherit (lib.lists) optional;
  inherit (lib.attrsets) setAttrByPath;
  inherit (lib.strings) splitString;
  inherit (lib.types) submodule;

  /**
  Declare a module's options under `sys.<type>.<name>`. Every module gets
  an `enable` option, plus any options returned by `extra`.

  # Type

  ```
  mkModule :: {
    name :: String,
    type :: String | Null ?,
    description :: String | Null ?,
    extra :: (AttrSet -> AttrSet) ?,
    children :: [AttrSet] ?
  } -> Module
  ```

  # Arguments

  - [name] Option name. Dots create nesting, so `audio.bluetooth` becomes `sys.<type>.audio.bluetooth`.
  - [type] Category under `sys`. Falls back to `test` with a warning.
  - [description] Used for the option and its `enable` option. Falls back to `Missing description` with a warning.
  - [extra] Function from the submodule arguments to more option declarations. Defaults to none.
  - [children] Argument sets for nested modules. Each child's `name` is prefixed with the parent's.

  # Example

  ```nix
  imports = [
    (self.lib.mkModule {
      name = "audio";
      type = "hardware";
      description = "audio support";
      children = [
        {
          name = "bluetooth";
          description = "Bluetooth audio";
        }
      ];
    })
  ];
  ```

  This declares `sys.hardware.audio.enable` and
  `sys.hardware.audio.bluetooth.enable`.

  # Note

  Children always take the parent's `type`, replacing any of their own.
  They don't inherit `description` or `extra`. Enabling a parent does not
  enable its children.

  # Warning

  This only declares options. Write the matching `config` yourself,
  typically under `lib.mkIf`.
  */
  mkModule = {
    name,
    type ? null,
    description ? null,
    extra ? _: {},
    children ? [],
  }: let
    category =
      if type == null
      then "test"
      else type;
    documentation =
      if description == null
      then "Missing description"
      else description;
  in {
    imports =
      map (child:
        mkModule (child
          // {
            name = "${name}.${child.name}";
            inherit type;
          }))
      children;

    options = setAttrByPath (["sys" category] ++ splitString "." name) (mkOption {
      description = documentation;
      default = {};
      type = submodule (args: {
        options =
          {enable = mkEnableOption documentation;}
          // (extra args);
      });
    });

    config.warnings =
      optional (type == null)
      "mkModule: no type given for '${name}', using sys.test.${name}"
      ++ optional (description == null)
      "mkModule: no description given for '${name}', using 'Missing description'";
  };
in {
  inherit mkModule;
}
