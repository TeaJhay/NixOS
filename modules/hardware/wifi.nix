{
  lib,
  config,
  pkgs,
  ...
}: let
  inherit (lib) mkIf elem;
in
  mkIf (elem "wifi" config.sys.hardware.modules) {
    networking.networkmanager = {
      enable = true;
      dns = "systemd-resolved";
    };
    services.resolved = {
      enable = true;
      settings.Resolve.DNSOverTLS = "opportunistic";
    };
    user.extraGroups = ["networkmanager"];
    systemd.services.NetworkManager-wait-online.serviceConfig.ExecStart = [
      ""
      "${pkgs.networkmanager}/bin/nm-online -q"
    ];
  }
