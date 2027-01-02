{
  self,
  lib,
  ...
}: let
  inherit (self.lib) assimilate getClass;
  /**
  Collect the modules of one class from a directory, as an attribute set
  ready to use in flake outputs such as `nixosModules`.

  Each module is named after its path relative to `dir`, without the
  `.nix` suffix and with `/` replaced by `-`. A `default` entry imports
  every matching module.

  # Type

  ```
  getModules :: String -> Path -> AttrSet
  ```

  # Arguments

  - [class] The `_class` to select, such as `"nixos"`.
  - [dir] The directory to search recursively.

  # Example

  Given this directory, where every module declares `_class = "nixos"`:

  ```
  modules/
  ├── audio.nix
  └── services/
      └── web.nix
  ```

  ```nix
  getModules "nixos" ./modules
  => {
    audio = «path»;
    services-web = «path»;
    default = { imports = [ «path» «path» ]; };
  }
  ```

  # Note

  A `default.nix` at the top of `dir` gets no named entry, but is still
  imported by `default` if its class matches. Files and directories
  starting with `_` are skipped.

  # Warning

  Two paths can produce the same name, such as `a-b.nix` and `a/b.nix`.
  Only one of them gets a named entry, although `default` imports both.
  */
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
