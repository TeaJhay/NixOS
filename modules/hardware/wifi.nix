{
  lib,
  config,
  pkgs,
  ...
}: let
  inherit (lib) mapAttrs mkIf;
  inherit (lib.lists) elem;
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
    users.users =
      mapAttrs (_name: _: {
        extraGroups = [
          "networkmanager"
        ];
      })
      config.sys.users;
    systemd.services.NetworkManager-wait-online.serviceConfig.ExecStart = [
      ""
      "${pkgs.networkmanager}/bin/nm-online -q"
    ];
  }
