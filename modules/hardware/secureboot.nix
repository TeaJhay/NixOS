{
  lib,
  pkgs,
  config,
  ...
}: let
  inherit (config.sys.hardware) modules;
  inherit (lib.lists) elem;
  inherit (lib.modules) mkIf mkForce;
in {
  _class = "nixos";
  config = mkIf (elem "secureboot" modules) {
    boot = {
      loader = {
        systemd-boot.enable = mkForce false;
        limine = {
          enable = true;
          secureBoot = {
            enable = true;
            autoEnrollKeys = {
              enable = true;
            };
          };
        };
      };
    };

    environment.systemPackages = [pkgs.sbctl];
  };
}
