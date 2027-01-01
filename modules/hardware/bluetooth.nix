{
  lib,
  config,
  pkgs,
  ...
}: let
  inherit (lib) elem;
  inherit (lib.modules) mkIf;
in {
  _class = "nixos";
  config = mkIf (elem "bluetooth" config.sys.hardware.modules) {
    environment.systemPackages = [pkgs.overskride];
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General = {
          ControllerMode = "dual";
          FastConnectable = true;
          JustWorksRepairing = "always";
          Experimental = true;
          KernelExperimental = true;
        };
        Policy = {
          AutoEnable = true;
        };
      };
      input = {
        General = {
          UserspaceHID = true;
          ClassicBondedOnly = false;
        };
      };
    };
  };
}
