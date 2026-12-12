{
  lib,
  config,
  ...
}: let
  inherit (lib) mkIf mkMerge;
  cfg = config.sys.services.btrbk;
in {
  config = mkMerge [
    {
      sys.services.btrbk.description = "Hourly Btrfs snapshots of home and persistent data. Requires @snapshots subvolume to exist";
    }
    (mkIf cfg.enable {
      fileSystems."/mnt/btrfs-top" = {
        device = config.fileSystems."/persistent".device;
        fsType = "btrfs";
        options = ["subvolid=5" "noatime"];
      };

      services.btrbk.instances.snapshots = {
        onCalendar = "hourly";
        settings = {
          timestamp_format = "long";
          snapshot_preserve_min = "latest";
          snapshot_preserve = "12h 5d 2w 2m";

          volume."/mnt/btrfs-top" = {
            snapshot_dir = "@snapshots";
            subvolume = {
              "@home" = {};
              "@persistent" = {};
            };
          };
        };
      };
    })
  ];
}
