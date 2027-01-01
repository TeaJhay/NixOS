{
  lib,
  pkgs,
  self,
  config,
  hostName,
  ...
}: let
  inherit (lib.modules) mkMerge mkIf;
  inherit (lib.options) mkOption;
  inherit (lib.types) strMatching;
  inherit (self.lib) mkModule;
  cfg = config.homelab.forgejo;
  host = config.sys.services.forgejo;
  inherit (config.security.nix-secrets) secrets;
  assets = ./assets/forgejo;
in {
  _class = "nixos";
  imports = [
    (mkModule {
      name = "forgejo";
      description = "self-hosted lightweight software forge";
      type = "services";
      children = [
        {
          name = "runner";
          description = "forgejo Actions runner";
          extra = _: {
            uuid = mkOption {
              type = strMatching "[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}";
              example = "00000000-0000-0000-0000-000000000000";
              description = "UUID of the runner, as issued by the Forgejo instance";
            };
          };
        }
        {
          name = "customise";
          description = "forgejo customisations";
        }
      ];
    })
  ];
  config = mkMerge [
    # NOTE: Forgejo server
    (mkIf (host.enable or false) {
      services.forgejo = {
        enable = true;
        package = pkgs.forgejo;
        lfs.enable = true;
        database.type = "sqlite3";
        settings = {
          server = {
            DOMAIN = cfg.url;
            SSH_DOMAIN = "git-ssh.${cfg.baseDomain}";
            SSH_PORT = 22;
            ROOT_URL = "https://${cfg.url}/";
            HTTP_PORT = cfg.port;
            OFFLINE_MODE = true;
            ALLOW_DOMAIN_3RD_PARTY = true;
          };
          repository = {
            ENABLE_PUSH_CREATE_USER = true;
            ENABLE_PUSH_CREATE_ORG = true;
            DEFAULT_PUSH_CREATE_PRIVATE = true;
          };
          "repository.pull-request" = {
            DEFAULT_MERGE_STYLE = "merge";
          };
          "repository.signing" = {
            DEFAULT_TRUST_MODEL = "committer";
            FORMAT = "openpgp";
            SIGNING_NAME = "Forgejo";
            SIGNING_EMAIL = "forgejo@doesntcompute.site";
            INITIAL_COMMIT = "always";
            CRUD_ACTIONS = "pubkey";
            WIKI = "pubkey";
            MERGES = "commitssigned";
          };
          log = {
            LEVEL = "Info";
          };
          service = {
            DISABLE_REGISTRATION = false;
            ALLOW_ONLY_EXTERNAL_REGISTRATION = true;
            DEFAULT_ALLOW_CREATE_ORGANIZATION = true;
            DEFAULT_ENABLE_TIMETRACKING = true;
            ENABLE_NOTIFY_MAIL = true;
            REGISTER_EMAIL_CONFIRM = true;
          };
          oauth2_client = {
            USERNAME = "email";
            ENABLE_AUTO_REGISTRATION = true;
          };

          mailer = {
            ENABLED = true;
            FROM = "git@${cfg.baseDomain}";
            PROTOCOL = "smtp+starttls";
          };
        };
        secrets = {
          mailer = {
            PASSWD = secrets."${hostName}/passwd".path;
            SMTP_ADDR = secrets."${hostName}/smtpAddr".path;
            SMTP_PORT = secrets."${hostName}/smtpPort".path;
            USER = secrets."${hostName}/user".path;
          };
          "repository.signing" = {
            SIGNING_KEY = secrets."${hostName}/signingKey".path;
          };
          security = {
            INTERNAL_TOKEN = lib.mkForce secrets."${hostName}/InternalToken".path;
          };
          oauth2 = {
            JWT_SECRET = lib.mkForce secrets."${hostName}/jwtSecret".path;
          };
          server = {
            LFS_JWT_SECRET = lib.mkForce secrets."${hostName}/lfsJwtSecret".path;
          };
        };
      };
      networking.firewall = {
        allowedTCPPorts = [22 80 443 cfg.port];
      };
    })
    # NOTE: Forgejo runner
    (mkIf (host.runner.enable or false) {
      services.forgejo-runner = {
        instances.default = {
          enable = true;
          hostPackages = with pkgs; [
            bash
            coreutils
            curl
            gawk
            gnused
            nodejs
            wget
            openssh
            config.nix.package
          ];
          settings.runner.labels = [
            # Native Execution on the Host
            "native:host"
          ];
          secrets.server.connections."forgejo".token_url = secrets."${hostName}/${host.runner.uuid}".path; # Path to forgejo runner key.
          settings.server.connections.forgejo = {
            url = "https://${cfg.url}"; # Forgejo Instance URL
            uuid = "${host.runner.uuid}"; # NOTE: change this to match uuid of runner from forgejo interface
          };
        };
      };
    })

    (mkIf (host.customise.enable or false) {
      # NOTE: Forgejo customisation
      systemd.tmpfiles.rules = [
        "d '${config.services.forgejo.customDir}/templates' - forgejo forgejo - -"
        "d '${config.services.forgejo.customDir}/public' - forgejo forgejo - -"
        "d '${config.services.forgejo.customDir}/public/assets' - forgejo forgejo - -"
        "d '${config.services.forgejo.customDir}/public/assets/css' - forgejo forgejo - -"
        "d '${config.services.forgejo.customDir}/templates/custom' 0750 forgejo forgejo - -"
        "L+ '${config.services.forgejo.customDir}/public/assets/css/theme-custom.css' - forgejo forgejo - ${assets + "/theme-custom.css"}"
        "L+ '${config.services.forgejo.customDir}/templates/home.tmpl' - forgejo forgejo - ${assets + "/home.tmpl"}"
        "L+ '${config.services.forgejo.customDir}/templates/custom/extra_links_footer.tmpl' - - - - ${assets + "/footer.tmpl"}"
      ];
      systemd.services.forgejo.restartTriggers = [
        "${assets + "/home.tmpl"}"
        "${assets + "/footer.tmpl"}"
        "${assets + "/theme-custom.css"}"
      ];

      services.forgejo.settings.ui = {
        DEFAULT_THEME = "custom";
        THEMES = "forgejo-auto,forgejo-light,forgejo-dark,custom";
      };
    })
    {
      services.caddy.virtualHosts.${cfg.url}.extraConfig = ''
        import security_headers
        import AI_Block
        @docs header_regexp Origin ^https://([a-z0-9-]+\.)*doesntcompute\.site$
        header @docs {
            Access-Control-Allow-Origin "{http.request.header.Origin}"
            +Vary Origin
        }
        reverse_proxy ${cfg.ipv4}:${toString cfg.port}
      '';
    }
  ];
}
