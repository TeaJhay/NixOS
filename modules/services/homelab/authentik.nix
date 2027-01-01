{
  lib,
  config,
  self,
  inputs,
  hostName,
  ...
}: let
  inherit (lib.modules) mkMerge mkIf;
  inherit (self.lib) mkModule;
  cfg = config.homelab.authentik;
  host = config.sys.services;
  inherit (config.security.nix-secrets) secrets;
in {
  _class = "nixos";
  imports = [
    (mkModule {
      name = "authentik";
      description = "The authentication glue you need";
      type = "services";
    })
    inputs.authentik.nixosModules.default
  ];
  config = mkMerge [
    (mkIf (host.authentik.enable or false) {
      services.authentik = {
        enable = true;
        # The environmentFile needs to be on the target host!
        # Best use something like sops-nix or agenix to manage it
        environmentFile = secrets."${hostName}/authentik-env".path;
        settings = {
          email = {
            host = "mail-au.smtp2go.com";
            port = 587;
            username = "homelab@${cfg.baseDomain}";
            use_tls = true;
            use_ssl = false;
            from = "authentik@${cfg.baseDomain}";
          };
          disable_startup_analytics = true;
          avatars = "gravatar";
        };
      };
      networking.firewall = {
        allowedTCPPorts = [3389 6636 1812 9300 9900 9901 9000 9443 9001];
        allowedUDPPorts = [9000];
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
