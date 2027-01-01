{
  lib,
  self,
  config,
  ...
}: let
  inherit (lib) mkIf;
  cfg = config.sys.services.btrbk;
  inherit (self.lib) mkModule;
in {
  _class = "nixos";
  imports = [
    (mkModule {
      name = "btrbk";
      description = "BTRFS snapshots";
      type = "services";
    })
  ];

  config = mkIf cfg.enable {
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
  };
}
