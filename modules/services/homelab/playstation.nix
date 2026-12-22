{
  lib,
  pkgs,
  self,
  config,
  ...
}: let
  inherit (lib.modules) mkMerge mkIf;
  inherit (self.lib) mkModule;
  cfg = config.homelab.playstation;
  cfgplus = cfg.port + 1;
  host = config.sys.services;
in {
  imports = [
    (mkModule {
      name = "playstation";
      description = "module for running ps5Upload utility for managing jailbroken playstation, and configuring reverse proxy config for caddy";
      type = "services";
    })
  ];
  config = mkMerge [
    (mkIf (host.playstation.enable or false) {
      environment.extraInit = ''
        export DOCKER_HOST="unix://$XDG_RUNTIME_DIR/podman/podman.sock"
      '';
      virtualisation = {
        oci-containers = {
          backend = "podman";
          containers = {
            ps5upload = {
              podman.user = "admin";
              image = "ghcr.io/phantomptr/ps5upload-engine-webui:latest";
              autoStart = true;
              ports = [
                "${toString cfg.port}:19113"
                "${toString cfgplus}:19114"
              ];
              pull = "newer";
              environment = {
                PS5_ADDR = "10.0.0.101";
                PS5UPLOAD_ALLOW_IP = "10.0.0.1/16";
                PS5UPLOAD_PKG_HOST_IP = cfg.ipv4;
                PS5UPLOAD_PKG_HOST_PORT = toString cfg.port; # needed unless cfg.port is 19113
                PS5UPLOAD_ALLOW_HOST = cfg.url;
              };
              volumes = [
                "ps5upload-data:/data"
                "/srv/ps5/pkgs:/pkgs:ro"
              ];
              extraOptions = [
                "--userns=keep-id:uid=65532,gid=65532"
              ];
            };
          };
        };
        podman = {
          enable = true;
          autoPrune.enable = true;
          # Create a `docker` alias for podman, to use it as a drop-in replacement
          dockerCompat = true;
          # Required for containers under podman-compose to be able to talk to each other.
          defaultNetwork.settings.dns_enabled = true;
        };
      };
      systemd = {
        tmpfiles.rules = [
          "d /srv/ps5/pkgs 0755 admin users -"
        ];
      };
      networking.firewall = {
        allowedTCPPorts = [cfg.port cfgplus];
      };
    })
    {
      services.caddy.virtualHosts.${cfg.url}.extraConfig = ''
        import lan_only
        import security_headers

        # ShadowMount+
        redir /sm+ /sm+/ 308
        handle_path /sm+/* {
            reverse_proxy ${cfg.ipv4}:10101
        }
        handle /api/v1/* {
            reverse_proxy ${cfg.ipv4}:10101
        }

        # Ps5Library
        redir /ps5library* http://${cfg.ipv4}:9999/

        # Catch-all Webkit-Autoloader
         redir /webkit* http://${cfg.ipv4}:8084/

        handle {
          reverse_proxy ${cfg.ipv4}:${toString cfg.port}
        }

      '';
    }
  ];
}
