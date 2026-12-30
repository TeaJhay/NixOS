{lib, ...}: let
  inherit (lib.options) mkEnableOption;
  mkBoolOpt = default: name:
    mkEnableOption {
      inherit default;
      description = "Whether to enable ${name}";
      example = !default;
    };
in {
  inherit mkBoolOpt;
}
