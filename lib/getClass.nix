{lib, ...}: let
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
