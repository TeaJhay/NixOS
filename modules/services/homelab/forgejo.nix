{
  lib,
  pkgs,
  self,
  config,
  hostName,
  ...
}: let
  inherit (lib.modules) mkMerge mkIf;
  inherit (self.lib) mkModule;
  cfg = config.homelab.forgejo;
  host = config.sys.services;
  secrets = config.security.nix-secrets.secrets;
in {
  imports = [
    (mkModule {
      name = "forgejo";
      description = "self-hosted lightweight software forge";
      type = "services";
    })
  ];
  config = mkMerge [
    (mkIf (host.forgejo.enable or false) {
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
            LEVEL = "Trace";
          };
          service = {
            DISABLE_REGISTRATION = true;
            DEFAULT_ALLOW_CREATE_ORGANIZATION = true;
            DEFAULT_ENABLE_TIMETRACKING = true;
            # TODO: Re-enable once mail setup
            ENABLE_NOTIFY_MAIL = true;
            REGISTER_EMAIL_CONFIRM = true;
          };
          openid = {
            ENABLE_OPENID_SIGNIN = true;
          };
          oauth2_client = {
            USERNAME = "email";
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
    {
      services.caddy.virtualHosts.${cfg.url}.extraConfig = ''
        import lan_only
        import security_headers
        reverse_proxy ${cfg.ipv4}:${toString cfg.port}
      '';
    }
  ];
}
