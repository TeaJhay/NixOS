{
  lib,
  config,
  inputs,
  ...
}: let
  inherit (lib) mkDefault mkIf mkMerge;
  cfg = config.sys.services.bootvine;
in {
  imports = [
    inputs.bootvine.nixosModules.default
  ];
  config = mkMerge [
    {
      sys.services.bootvine.enable = mkDefault false;
    }
    (mkIf cfg.enable {
      services = {
        bootvine = {
          enable = true;
          theme = {
            name = "tokyo-city-terminal-dark";
          };
          kmscon.enable = true;
        };
        kmscon.config.font-name = "Iosevka Nerd Font Mono";
      };
    })
  ];
}
