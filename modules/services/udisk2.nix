{
  lib,
  self,
  pkgs,
  config,
  ...
}: let
  inherit (lib) mkIf;
  inherit (self.lib) mkModule;
  cfg = config.sys.services.udisk2;
in {
  _class = "nixos";
  imports = [
    (mkModule {
      name = "udisk2";
      description = "service for automounting drives and disks with udiskie";
      type = "services";
    })
  ];

  config = mkIf cfg.enable {
    services = {
      udisks2 = {
        enable = true;
        mountOnMedia = true;
      };
    };
    environment.systemPackages = [pkgs.udiskie];
  };
}
