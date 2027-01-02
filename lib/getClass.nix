{lib, ...}: let
  /**
  Read the `_class` that a module file declares, such as `"nixos"` or
  `"hjem"`, without evaluating the module system.

  A module that is a function is called with an empty set in place of
  each argument it declares. `lib` is the real library and `_class` is
  `null`.

  # Type

  ```
  getClass :: Path -> String | Null
  ```

  # Arguments

  - [path] Path to the module file.

  # Example

  Given `module.nix`:

  ```nix
  {config, ...}: {
    _class = "nixos";
  }
  ```

  ```nix
  getClass ./module.nix
  => "nixos"
  ```

  # Note

  Returns `null` if the module declares no `_class`, or if reading it
  hits a `throw` or a failed `assert`.

  # Warning

  `builtins.tryEval` can't catch other errors, such as a missing attribute
  or a type error. A module that reads something like `config.foo` before
  it can return its `_class` will still stop evaluation.
  */
  getClass = path: let
    module = import path;
    formals = builtins.functionArgs module;
    # Automatically populates self, hostName, inputs, config, pkgs, etc. with {}
    stubArgs =
      builtins.mapAttrs (_: _: {}) (
        if builtins.isFunction module
        then formals
        else {}
      )
      // {
        inherit lib;
        _class = null;
      };
    # Only pass what the function declares (everything, for the `args:` style)
    args =
      if formals == {}
      then stubArgs
      else builtins.intersectAttrs formals stubArgs;
    res = builtins.tryEval (
      if builtins.isFunction module
      then (module args)._class or null
      else module._class or null
    );
  in
    if res.success
    then res.value
    else null;
in {
  inherit getClass;
}
