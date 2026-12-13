{
  lib,
  self,
  config,
  inputs,
  ...
}: let
  inherit (lib) mkIf;
  inherit (self.lib) mkModule;
  cfg = config.sys.services.bootvine;
in {
  imports = [
    inputs.bootvine.nixosModules.default
    (mkModule {
      name = "bootvine";
      description = "A boot animation showing stages of systemd as a tree";
      type = "services";
    })
  ];
  config = mkIf cfg.enable {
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
  };
}
