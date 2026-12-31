{
  lib,
  pkgs,
  self,
  config,
  inputs,
  ...
}: let
  inherit (lib.modules) mkMerge mkIf;
  inherit (self.lib) mkModule;
  cfg = config.homelab.netboot-xyz;
  host = config.sys.services;
  inherit (config.security.nix-secrets) secrets;
  url = cfg.subDomain + "." + cfg.baseDomain;
in {
  _class = "nixos";
  imports = [
    (mkModule {
      name = "netboot-xyz";
      description = "Your favorite operating systems in one place. A network-based bootable operating system installer based on iPXE";
      type = "services";
    })
  ];
  config = mkMerge [
    (mkIf (host.matrix.enable or false) {
      services.matrix-continuwuity = {
      };
    })
  ];
}
