{lib, ...}: let
  inherit (lib.options) mkEnableOption;
  mkBoolModule = default: name:
    mkEnableOption {
      inherit default;
      description = "Whether to enable ${name}";
      example = !default;
    };
in {
  inherit mkBoolModule;
}
