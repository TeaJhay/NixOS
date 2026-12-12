{
  lib,
  config,
  inputs,
  ...
}: let
  inherit (lib) mkIf mkMerge;
  cfg = config.sys.services.bootvine;
in {
  imports = [
    inputs.bootvine.nixosModules.default
  ];
  config = mkMerge [
    {
      sys.services.bootvine.description = "A boot animation showing stages of systemd as a tree";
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
