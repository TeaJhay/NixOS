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
        enableReload = false;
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
            handle /robots.txt {
              header Content-Type text/plain
              respond <<TXT
                User-agent: __usage_ai-training
                User-agent: AddSearchBot
                User-agent: AgentDataBot
                User-agent: AgentTimes
                User-agent: AGI Agent
                User-agent: AI2Bot
                User-agent: AI2Bot-DeepResearchEval
                User-agent: Ai2Bot-Dolma
                User-agent: aiHitBot
                User-agent: AIWebIndex
                User-agent: amazon-kendra
                User-agent: amazon-QBusiness
                User-agent: Amazonbot
                User-agent: AmazonBuyForMe
                User-agent: Amzn-SearchBot
                User-agent: Amzn-User
                User-agent: Andibot
                User-agent: Anomura
                User-agent: anthropic-ai
                User-agent: ApifyBot
                User-agent: ApifyWebsiteContentCrawler
                User-agent: Applebot
                User-agent: Applebot-Extended
                User-agent: Aranet-SearchBot
                User-agent: atlassian-bot
                User-agent: Awario
                User-agent: AzureAI-SearchBot
                User-agent: bedrockbot
                User-agent: bigsur.ai
                User-agent: BixelBot
                User-agent: Bravebot
                User-agent: Brightbot
                User-agent: Brightbot 1.0
                User-agent: BuddyBot
                User-agent: Bytespider
                User-agent: CartAI Agentic Commerce
                User-agent: CCBot
                User-agent: Channel3Bot
                User-agent: ChatGLM-Spider
                User-agent: ChatGPT Agent
                User-agent: ChatGPT-User
                User-agent: ClarityBot
                User-agent: Claude-Agent
                User-agent: Claude-Code
                User-agent: Claude-SearchBot
                User-agent: Claude-User
                User-agent: Claude-Web
                User-agent: ClaudeBot
                User-agent: CledaraBot
                User-agent: Cloudflare-AutoRAG
                User-agent: CloudflareBrowserRenderingCrawler
                User-agent: CloudVertexBot
                User-agent: Code
                User-agent: Codex
                User-agent: cohere-ai
                User-agent: cohere-training-data-crawler
                User-agent: Cotoyogi
                User-agent: CragCrawler
                User-agent: Crawl4AI
                User-agent: Crawlspace
                User-agent: Cursor
                User-agent: Datenbank Crawler
                User-agent: DeepSeekBot
                User-agent: Devin
                User-agent: Diffbot
                User-agent: Diffbot-User
                User-agent: Dot
                User-agent: DoubaoBot
                User-agent: DuckAssistBot
                User-agent: Echobot Bot
                User-agent: EchoboxBot
                User-agent: ElevenlabsBot
                User-agent: ElevenlabsCrawler
                User-agent: ERNIEBot
                User-agent: ExaBot
                User-agent: ExaSearchBot
                User-agent: ExaUser
                User-agent: FacebookBot
                User-agent: facebookexternalhit
                User-agent: Factset_spyderbot
                User-agent: FirecrawlAgent
                User-agent: FreeSerpAIBot
                User-agent: FriendlyCrawler
                User-agent: GeistHaus-PageFetcher
                User-agent: Gemini-Deep-Research
                User-agent: GeneralRetrievalBot
                User-agent: Google-Agent
                User-agent: Google-CloudVertexBot
                User-agent: Google-Extended
                User-agent: Google-Firebase
                User-agent: Google-Gemini-CLI
                User-agent: Google-GeminiNotebook
                User-agent: Google-NotebookLM
                User-agent: GoogleAgent-Mariner
                User-agent: GoogleAgent-URLContext
                User-agent: GoogleOther
                User-agent: GoogleOther-Image
                User-agent: GoogleOther-Video
                User-agent: GPTBot
                User-agent: Grok Bot
                User-agent: GrokAppAndroid
                User-agent: GrokBot
                User-agent: Haiku-SearchBot
                User-agent: HarkBot
                User-agent: HatchFeed
                User-agent: HenkBot
                User-agent: Hunyuan
                User-agent: iAskBot
                User-agent: iaskspider
                User-agent: iaskspider/2.0
                User-agent: ICC-Crawler
                User-agent: ImagesiftBot
                User-agent: imageSpider
                User-agent: img2dataset
                User-agent: Instinct
                User-agent: ISSCyberRiskCrawler
                User-agent: kagi-fetcher
                User-agent: Kangaroo Bot
                User-agent: KeenableBot
                User-agent: Kimi-Agent
                User-agent: Kimi-SearchBot
                User-agent: Kimi-User
                User-agent: KimiBot
                User-agent: KlaviyoAIBot
                User-agent: KunatoCrawler
                User-agent: laion-huggingface-processor
                User-agent: LAIONDownloader
                User-agent: LCC
                User-agent: Lightpanda
                User-agent: Liner-User
                User-agent: LinerBot
                User-agent: Linguee Bot
                User-agent: LinkupBot
                User-agent: Manus-User
                User-agent: meta-externalagent
                User-agent: Meta-ExternalAgent
                User-agent: meta-externalfetcher
                User-agent: Meta-ExternalFetcher
                User-agent: meta-webindexer
                User-agent: MiniMaxAgent
                User-agent: MistralAI-Index
                User-agent: MistralAI-Training
                User-agent: MistralAI-User
                User-agent: MistralAI-User/1.0
                User-agent: MoonshotBot
                User-agent: Mozilla-Tabstack
                User-agent: Muse
                User-agent: MyCentralAIScraperBot
                User-agent: NagetBot
                User-agent: nbot
                User-agent: netEstate Imprint Crawler
                User-agent: newsai
                User-agent: NotebookLM
                User-agent: NovaAct
                User-agent: OAI-AdsBot
                User-agent: OAI-SearchBot
                User-agent: omgili
                User-agent: omgilibot
                User-agent: OpenAI
                User-agent: opencode
                User-agent: Operator
                User-agent: PanguBot
                User-agent: Panscient
                User-agent: panscient.com
                User-agent: Payhawk Invoice Fetching Agent
                User-agent: Perplexity-User
                User-agent: PerplexityBot
                User-agent: PetalBot
                User-agent: PhindBot
                User-agent: Poggio-Citations
                User-agent: Poseidon Research Crawler
                User-agent: qodercli
                User-agent: QualifiedBot
                User-agent: Querit-SearchBot
                User-agent: QueritBot
                User-agent: QuillBot
                User-agent: quillbot.com
                User-agent: QwenBot
                User-agent: Reflectionbot
                User-agent: SBIntuitionsBot
                User-agent: Scout
                User-agent: Scrapy
                User-agent: ScryBot
                User-agent: SemrushBot-OCOB
                User-agent: SemrushBot-SWA
                User-agent: Shap-User
                User-agent: ShapBot
                User-agent: Sidetrade indexer bot
                User-agent: Sofya-User
                User-agent: SofyaBot
                User-agent: Spider
                User-agent: SunriseTranscriptionReach
                User-agent: TavilyBot
                User-agent: Terra Cotta
                User-agent: TerraCotta
                User-agent: Thinkbot
                User-agent: TikTokSpider
                User-agent: Timpibot
                User-agent: TongyiBot
                User-agent: Trae
                User-agent: TwinAgent
                User-agent: UseAI
                User-agent: VelenPublicWebCrawler
                User-agent: WARDBot
                User-agent: Webzio-Extended
                User-agent: webzio-extended
                User-agent: wpbot
                User-agent: WRTNBot
                User-agent: xAI-Grok
                User-agent: YaK
                User-agent: YandexAdditional
                User-agent: YandexAdditionalBot
                User-agent: YiBot
                User-agent: YiyanBot
                User-agent: YouBot
                User-agent: ZanistaBot
                Disallow: /
                TXT 200
            }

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
            restartTriggers = [config.environment.etc."caddy/caddy_config".source];
          };
          podman-caddy-ui-frontend = {
            after = ["create-caddy-ui-network.service"];
            requires = ["create-caddy-ui-network.service"];
            restartTriggers = [config.environment.etc."caddy/caddy_config".source];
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
