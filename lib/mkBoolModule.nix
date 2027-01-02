{lib, ...}: let
  inherit (lib.options) mkOption;
  inherit (lib.types) bool;

  /**
  Create a boolean enable option with a chosen default. Unlike
  `lib.mkEnableOption`, it can default to `true`.

  # Type

  ```
  mkBoolModule :: Bool -> String -> Option
  ```

  # Arguments

  - [default] The option's default value. Its opposite is used as the example.
  - [name] What the option enables, used in the description.

  # Example

  ```nix
  options.audio.enable = mkBoolModule true "audio support";
  ```
  */
  mkBoolModule = default: name:
    mkOption {
      type = bool;
      inherit default;
      description = "Whether to enable ${name}.";
      example = !default;
    };
in {
  inherit mkBoolModule;
}
