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
  cfg = config.homelab.caddy;
  host = config.sys.services;
  inherit (config.security.nix-secrets) secrets;
in {
  imports = [
    (mkModule {
      name = "caddy";
      description = "Fast and extensible multi-platform HTTP/1-2-3 web server with automatic HTTPS";
      type = "services";
    })
  ];
  config = mkMerge [
    (mkIf (host.caddy.enable or false) {
      services.caddy = {
        enable = true;
        environmentFile = secrets."${hostName}/env".path;
        email = "admin@doesntcompute.site";
        package = pkgs.caddy.withPlugins {
          plugins = [
            # NOTE: pinned for hash
            "github.com/caddy-dns/cloudflare@v0.2.4"
            "github.com/mholt/caddy-l4@v0.1.2"
          ];
          # TODO: INVESTIGATE HASH
          hash = "sha256-jxRPv3/EzuwJcwItmORW9H1qmgkOjkD0zeS+8Z6gcAk=";
        };
        logFormat = lib.mkForce ''
           output file /var/log/caddy/access.log {
             roll_size 50mb
          	  roll_keep 5
           }
           format console
           level  INFO
        '';
        globalConfig = ''
          metrics
          	admin 0.0.0.0:2019
          	email admin@doesntcompute.site
          	acme_dns cloudflare {env.CLOUDFLARE_API_TOKEN}
        '';
        extraConfig = ''
                    (lan_only) {
          	@outside not remote_ip 10.0.0.0/8
          	abort @outside
          }

          (security_headers) {
          	header {
          		X-Content-Type-Options "nosniff"
          		X-Frame-Options "SAMEORIGIN"
          		Referrer-Policy "strict-origin-when-cross-origin"
          	}
          }

          (AI_Block) {
              @aibots {
                header_regexp User-Agent "(?i)\b(AddSearchBot|AgentDataBot|AgentTimes|AGI\ Agent|AI2Bot|AI2Bot-DeepResearchEval|Ai2Bot-Dolma|aiHitBot|AIWebIndex|amazon-kendra|amazon-QBusiness|Amazonbot|AmazonBuyForMe|Amzn-SearchBot|Amzn-User|Andibot|Anomura|anthropic-ai|ApifyBot|ApifyWebsiteContentCrawler|Applebot|Applebot-Extended|Aranet-SearchBot|atlassian-bot|Awario|AzureAI-SearchBot|bedrockbot|bigsur\.ai|BixelBot|Bravebot|Brightbot|Brightbot\ 1\.0|BuddyBot|Bytespider|CartAI\ Agentic\ Commerce|CCBot|Channel3Bot|ChatGLM-Spider|ChatGPT\ Agent|ChatGPT-User|ClarityBot|Claude-Agent|Claude-Code|Claude-SearchBot|Claude-User|Claude-Web|ClaudeBot|CledaraBot|Cloudflare-AutoRAG|CloudflareBrowserRenderingCrawler|CloudVertexBot|Code|Codex|cohere-ai|cohere-training-data-crawler|Cotoyogi|CragCrawler|Crawl4AI|Crawlspace|Cursor|Datenbank\ Crawler|DeepSeekBot|Devin|Diffbot|Diffbot-User|Dot|DoubaoBot|DuckAssistBot|Echobot\ Bot|EchoboxBot|ElevenlabsBot|ElevenlabsCrawler|ERNIEBot|ExaBot|ExaSearchBot|ExaUser|FacebookBot|facebookexternalhit|Factset_spyderbot|FirecrawlAgent|FreeSerpAIBot|FriendlyCrawler|GeistHaus-PageFetcher|Gemini-Deep-Research|GeneralRetrievalBot|Google-Agent|Google-CloudVertexBot|Google-Extended|Google-Firebase|Google-Gemini-CLI|Google-GeminiNotebook|Google-NotebookLM|GoogleAgent-Mariner|GoogleAgent-URLContext|GoogleOther|GoogleOther-Image|GoogleOther-Video|GPTBot|Grok\ Bot|GrokAppAndroid|GrokBot|Haiku-SearchBot|HarkBot|HatchFeed|HenkBot|Hunyuan|iAskBot|iaskspider|iaskspider/2\.0|ICC-Crawler|ImagesiftBot|imageSpider|img2dataset|Instinct|ISSCyberRiskCrawler|kagi-fetcher|Kangaroo\ Bot|KeenableBot|Kimi-Agent|Kimi-SearchBot|Kimi-User|KimiBot|KlaviyoAIBot|KunatoCrawler|laion-huggingface-processor|LAIONDownloader|LCC|Lightpanda|Liner-User|LinerBot|Linguee\ Bot|LinkupBot|Manus-User|meta-externalagent|Meta-ExternalAgent|meta-externalfetcher|Meta-ExternalFetcher|meta-webindexer|MiniMaxAgent|MistralAI-Index|MistralAI-Training|MistralAI-User|MistralAI-User/1\.0|MoonshotBot|Mozilla-Tabstack|Muse|MyCentralAIScraperBot|NagetBot|nbot|netEstate\ Imprint\ Crawler|newsai|NotebookLM|NovaAct|OAI-AdsBot|OAI-SearchBot|omgili|omgilibot|OpenAI|opencode|Operator|PanguBot|Panscient|panscient\.com|Payhawk\ Invoice\ Fetching\ Agent|Perplexity-User|PerplexityBot|PetalBot|PhindBot|Poggio-Citations|Poseidon\ Research\ Crawler|qodercli|QualifiedBot|Querit-SearchBot|QueritBot|QuillBot|quillbot\.com|QwenBot|Reflectionbot|SBIntuitionsBot|Scout|Scrapy|ScryBot|SemrushBot-OCOB|SemrushBot-SWA|Shap-User|ShapBot|Sidetrade\ indexer\ bot|Sofya-User|SofyaBot|Spider|SunriseTranscriptionReach|TavilyBot|Terra\ Cotta|TerraCotta|Thinkbot|TikTokSpider|Timpibot|TongyiBot|Trae|TwinAgent|UseAI|VelenPublicWebCrawler|WARDBot|Webzio-Extended|webzio-extended|wpbot|WRTNBot|xAI-Grok|YaK|YandexAdditional|YandexAdditionalBot|YiBot|YiyanBot|YouBot|ZanistaBot)\b"
                not path /robots.txt
              }
            respond @aibots 403
          }
        '';
      };
      environment.extraInit = ''
        export DOCKER_HOST="unix://$XDG_RUNTIME_DIR/podman/podman.sock"
      '';
      virtualisation = {
        oci-containers = {
          backend = "podman";
          containers = {
            caddy-ui-backend = {
              environment = {
                CADDY_UI_EXTERNAL_URL = "http://${cfg.ipv4}:${toString cfg.port}, https://${cfg.url}";
                TZ = "Australia/Brisbane";
              };
              image = "docker.io/zackwag/caddy-ui-backend:latest";
              podman.user = "admin";
              ports = ["3001:3001"];
              autoStart = true;
              extraOptions = ["--network=caddy-ui" "--pull=newer"];
              volumes = [
                "/run/podman/podman.sock:/var/run/docker.sock"
                "/podman/caddy/ui:/etc/caddy-ui"
                "/podman/caddy/data:/data/caddy"
                "/etc/caddy/caddy_config:/etc/caddy/Caddyfile"
                "/podman/caddy/logs:/var/log/caddy"
              ];
            };
            caddy-ui-frontend = {
              dependsOn = ["caddy-ui-backend"];
              podman.user = "admin";
              image = "docker.io/zackwag/caddy-ui-frontend:latest";
              autoStart = true;
              ports = ["9877:80"];
              extraOptions = [
                "--network=caddy-ui"
                "--dns-option=ndots:0"
                "--pull=newer"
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
          "d /podman/caddy 0755 admin users -"
          "d /podman/caddy/logs 0755 admin users -"
          "d /podman/caddy/data 0755 admin users -"
          "d /podman/caddy/config 0755 admin users -"
          "d /podman/caddy/ui 0755 admin users -"
        ];
        services = {
          create-caddy-ui-network = {
            wantedBy = ["multi-user.target"];
            before = [
              "podman-caddy-ui-backend.service"
              "podman-caddy-ui-frontend.service"
            ];
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
            };
            script = ''
              ${pkgs.podman}/bin/podman network exists caddy-ui || \
                ${pkgs.podman}/bin/podman network create --subnet 172.30.0.0/24 caddy-ui
            '';
          };
          podman-caddy-ui-backend = {
            after = ["create-caddy-ui-network.service"];
            requires = ["create-caddy-ui-network.service"];
          };
          podman-caddy-ui-frontend = {
            after = ["create-caddy-ui-network.service"];
            requires = ["create-caddy-ui-network.service"];
          };
        };
      };
      networking.firewall = {
        allowedTCPPorts = [80 2019 443 3001 9877];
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
