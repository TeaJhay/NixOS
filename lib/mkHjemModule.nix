{lib, ...}: let
  inherit (lib) mkEnableOption mkOption;
  inherit (lib.lists) optional;
  inherit (lib.attrsets) setAttrByPath;
  inherit (lib.strings) splitString;
  inherit (lib.types) submodule;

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
