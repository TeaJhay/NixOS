{
  lib,
  pkgs,
  config,
  ...
}: let
  inherit (lib) mkIf mkMerge;
  cfg = config.sys.services.udisk2;
in {
  config = mkMerge [
    {
      sys.services.udisk2.description = "service for automounting drives and disks with udiskie";
    }
    (mkIf cfg.enable {
      services = {
        udisks2 = {
          enable = true;
          mountOnMedia = true;
        };
      };
      environment.systemPackages = [pkgs.udiskie];
    })
  ];
}
