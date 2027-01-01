{
  lib,
  self,
  config,
  ...
}: let
  inherit (lib.modules) mkMerge mkIf;
  inherit (self.lib) mkModule;
  cfg = config.homelab.technitium;
  host = config.sys.services;
in {
  _class = "nixos";
  imports = [
    (mkModule {
      name = "technitium";
      description = "Open source authoritative as well as recursive DNS server";
      type = "services";
    })
  ];
  config = mkMerge [
    (mkIf (host.technitium.enable or false) {
      services.technitium-dns-server = {
        enable = true;
      };
      networking.firewall = {
        allowedTCPPorts = [53 5380 53443];
        allowedUDPPorts = [53];
      };
    })
    {
      services.caddy.virtualHosts.${cfg.url}.extraConfig = ''
        import lan_only
        import security_headers
        reverse_proxy ${cfg.ipv4}:${toString cfg.port}
      '';
    }
  ];
}
