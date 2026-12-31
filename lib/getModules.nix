{
  self,
  lib,
  ...
}: let
  inherit (self.lib) assimilate getClass;

  getModules = class: dir: let
    root = "${toString dir}/";
    files = builtins.filter (path: getClass path == class) (assimilate dir);

    toName = path:
      builtins.unsafeDiscardStringContext (
        lib.replaceStrings ["/"] ["-"]
        (lib.removeSuffix ".nix" (lib.removePrefix root (toString path)))
      );

    named = lib.listToAttrs (
      map (path: lib.nameValuePair (toName path) path)
      (builtins.filter (path: toString path != "${root}default.nix") files)
    );
  in
    named // {default = {imports = files;};};
in {
  inherit getModules;
}
