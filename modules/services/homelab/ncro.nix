{
  lib,
  self,
  inputs,
  config,
  substituters,
  ...
}: let
  inherit (lib.modules) mkMerge mkIf;
  inherit (self.lib) mkModule;
  cfg = config.homelab.ncro;
  host = config.sys.services;
in {
  imports = [
    (mkModule {
      name = "ncro";
      description = "Lightweight HTTP proxy for optimizing Nix cache routes for fast access";
      type = "services";
    })
    inputs.ncro.nixosModules.default
  ];
  config = mkMerge [
    (mkIf (host.ncro.enable or false) {
      services.ncro = {
        enable = true;
        settings = {
          upstreams = map (upstream: {inherit (upstream) url priority public_key;}) substituters;
          fallback_cache = {
            enabled = true;
            url = "https://cache.nixos.org";
            public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
          };
          logging.timestamps = false;
        };
      };
      networking.firewall.allowedTCPPorts = [cfg.port];
      nix.settings.substituters = lib.mkForce ["https://${cfg.url}"];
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
