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
  _class = "nixos";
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
        kmscon.enable = true;
      };

      kmscon.config = {
        font-name = "Iosevka Nerd Font Mono";
        palette = "custom";
        palette-background = "23, 29, 35";
        palette-foreground = "216, 226, 236";
        palette-black = "23, 29, 35";
        palette-red = "247, 118, 142";
        palette-green = "158, 206, 106";
        palette-yellow = "183, 197, 211";
        palette-blue = "122, 162, 247";
        palette-magenta = "187, 154, 247";
        palette-cyan = "137, 221, 255";
        palette-light-grey = "183, 197, 211";
        palette-dark-grey = "82, 98, 112";
        palette-light-red = "247, 118, 142";
        palette-light-green = "158, 206, 106";
        palette-light-yellow = "255, 158, 100";
        palette-light-blue = "122, 162, 247";
        palette-light-magenta = "187, 154, 247";
        palette-light-cyan = "137, 221, 255";
        palette-white = "251, 251, 253";
      };
    };
  };
}
