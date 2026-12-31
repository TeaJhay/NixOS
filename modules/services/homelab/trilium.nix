{
  lib,
  self,
  inputs,
  config,
  hostName,
  ...
}: let
  inherit (lib.modules) mkMerge mkIf;
  inherit (self.lib) mkModule;
  cfg = config.homelab.trilium;
  host = config.sys.services;
  inherit (config.security.nix-secrets) secrets;
in {
  _class = "nixos";
  imports = [
    (mkModule {
      name = "trilium";
      description = "Build your personal knowledge base with Trilium Notes";
      type = "services";
    })
  ];

  config = mkMerge [
    (mkIf (host.trilium.enable or false) {
      services.trilium-server = {
        package = inputs.trilium.packages.x86_64-linux.server;
        enable = true;
        host = cfg.ipv4;
        inherit (cfg) port;
        environmentFile = secrets."${hostName}/trilium-env".path;
      };
      networking.firewall = {
        allowedTCPPorts = [cfg.port];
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
