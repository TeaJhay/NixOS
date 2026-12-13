{lib, ...}: let
  inherit (lib) mkEnableOption mkOption optional;
  inherit (lib.types) submodule;
in {
  mkModule = {
    name,
    type ? null,
    description ? null,
    extra ? (_: {}),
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
    options.sys.${category}.${name} = mkOption {
      description = documentation;
      default = {};
      type = submodule (
        args: {
          options =
            {
              enable = mkEnableOption documentation;
            }
            // (extra args);
        }
      );
    };

    config.warnings =
      optional (type == null)
      "mkModule: no type given for '${name}', using sys.test.${name}"
      ++ optional (description == null)
      "mkModule: no description given for '${name}', using 'Missing description'";
  };
}
