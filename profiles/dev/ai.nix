{self, ...}: {
  # For any coding agent, whoever installs it.
  flake.modules.homeManager."dev/agent-tools" = {pkgs, ...}: {
    home.packages = with pkgs; [
      openspec
      ripgrep
      nodejs
      fd
      (python3.withPackages (ps: [ps.pip]))
      uv
    ];

    # Claude Code's and Grok's own installers put their commands here.
    home.sessionPath = ["$HOME/.local/bin"];
  };

  flake.modules.homeManager."dev/ai" = {
    config,
    pkgs,
    lib,
    ...
  }: let
    searxngServer = config.services.searxng.settings.server;
    ompEnabled = config.programs.oh-my-pi.enable;

    gsdAgents = role: names: lib.genAttrs (map (name: "gsd-${name}") names) (_: "@${role}");
  in {
    imports = [self.profiles.homeManager.dev.agent-tools];

    # Local SearXNG backs OMP's web_search; JSON output is what OMP's provider queries.
    services.searxng = {
      enable = ompEnabled;
      settings = {
        server = {
          bind_address = "127.0.0.1";
          port = 8888;
        };
        search.formats = ["html" "json"];
        # The 3 s default drops every engine at once on a slow network; OMP waits up to 60 s.
        outgoing.request_timeout = 6.0;
      };
    };

    programs.oh-my-pi = {
      enable = lib.mkDefault true;

      # Loaded in this order. aws-profile does nothing unless OMP_BEDROCK_AWS_PROFILE is set, and
      # must run before anything calls Bedrock.
      extensions = with pkgs.omp-extensions; [
        aws-profile
        mcp-ready
        paseo-tools
        say
        # Terse replies; mode per session with /caveman full|high|ultracave|off.
        caveman
        gsd
      ];

      # Default mode of the caveman extension for every new session and subagent.
      environment.OMP_CAVEMAN_MODE = "ultracave";

      mutableSettings = true;

      settings = {
        # Local SearXNG first. Its default scraped engines (DuckDuckGo, Brave, Startpage) block
        # bots, and plain Google answers 403 (upstream disables it), so queries go to engines that
        # answer. Exa and Parallel work without an API key and take over when SearXNG is down or
        # returns nothing.
        modelRoles.web = "web/searxng";
        retry.fallbackChains.web = ["web/exa" "web/parallel"];
        searxng = {
          endpoint = "http://${searxngServer.bind_address}:${toString searxngServer.port}";
          engines = "google cse, bing, yahoo, github, wikipedia";
        };

        providers.cacheRetention = "long";

        # checkpoint/rewind let the agent drop exploration it no longer needs from its context.
        checkpoint.enabled = true;
        # Structural search next to ast_edit (on by default).
        astGrep.enabled = true;
        # Diagnostics after edits too, not only after whole-file writes.
        lsp.diagnosticsOnEdit = true;
        # Idle recaps only show in the terminal UI; agents mostly run in Paseo.
        recap.enabled = false;
        # Auto QA reports (xd://report_issue) go nowhere without consent, and with it they would send
        # local paths and internal URLs out; either way agents spend turns writing them.
        dev.autoqa = false;
        # The caveman extension and the writing-style rule set the tone, so OMP's personality block
        # only adds tokens.
        personality = "none";
        # A turn that ends with open todos gets a reminder that starts another turn, even when the
        # open items wait on the user.
        todo.reminders = false;
        # No TTSR: a rule that interrupts a stream and retries makes OMP send an early `agent_end`,
        # which Paseo's OMP provider takes as the turn's end and fails after its idle deadline.
        ttsr.enabled = false;

        # GSD skills that can't work with the store install (update, surface), don't fit this setup,
        # or only list other commands. GSD hooks call code-review, validate-phase, secure-phase,
        # ui-review, ui-phase, and ai-integration-phase by name, so those stay visible.
        skills.ignoredSkills = [
          "gsd-update"
          "gsd-surface"
          "gsd-ultraplan-phase"
          "gsd-profile-user"
          "gsd-inbox"
          "gsd-mempalace-*"
          "gsd-ns-*"
          "gsd-workspace"
          "gsd-workstreams"
          "gsd-thread"
          "gsd-graphify"
          "gsd-sketch"
          "gsd-stats"
        ];

        tools = {
          approvalMode = "write";
          # The `i` intent field on every tool call only shows in OMP's terminal status line;
          # Paseo ignores it.
          intentTracing = false;
          # Paseo retitling without an approval card: `set_title` (paseo-tools extension)
          # and the Paseo `update_agent` tool on the agent itself.
          approval.set_title = "allow";
          approval.update_agent = "allow";
          # Switching Paseo's browser_* tools on or off only changes this session's tool set.
          approval.enable_browser_tools = "allow";
        };

        bash.direnvLoadTimeoutMs = 120000;

        task = {
          isolation.enabled = true;
          agentModelOverrides =
            {
              reviewer = "@review";
              security-reviewer = "@secreview";
            }
            // gsdAgents "gsd-deep" ["planner" "project-researcher" "debugger"]
            // gsdAgents "gsd-heavy" ["phase-researcher" "verifier"]
            // gsdAgents "gsd-exec" ["code-fixer" "executor"]
            // gsdAgents "gsd-review" ["code-reviewer" "plan-checker"]
            // gsdAgents "gsd-security" ["security-auditor"]
            // gsdAgents "gsd-light" [
              "codebase-mapper"
              "integration-checker"
              "nyquist-auditor"
              "pattern-mapper"
              "research-synthesizer"
              "ui-checker"
            ]
            // gsdAgents "gsd-standard" [
              "advisor-researcher"
              "ai-researcher"
              "assumptions-analyzer"
              "debug-session-manager"
              "doc-classifier"
              "doc-synthesizer"
              "doc-verifier"
              "doc-writer"
              "dom-verifier"
              "domain-researcher"
              "eval-auditor"
              "eval-planner"
              "framework-selector"
              "intel-updater"
              "mempalace-curator"
              "roadmapper"
              "ui-auditor"
              "ui-researcher"
              "user-profiler"
            ];
        };

        mcp.startupTimeoutMs = 15000;
        startup.quiet = true;
        theme.dark = "dark-catppuccin";
        statusLine.preset = "default";
      };

      rules = ./_files/omp/rules;
      skills = ./_files/omp/skills;
      agents = ./_files/omp/agents;
    };

    # Paseo daemon settings merged into ~/.paseo/config.json, and its plugins (from the ai input).
    # `daemon.hostnames` is left to the tailscale-listener plugin, which writes it. Per user: the
    # Claude Code and Grok Build providers, and the model for title generation
    # (`agents.metadataGeneration`), next to the user's OMP models.
    programs.paseo = {
      enable = true;
      desktop.enable = true;
      pluginDev.enable = true;
      pinWorkspace.enable = true;

      settings = {
        daemon = {
          listen = "127.0.0.1:6767";
          mcp.injectIntoAgents = true;
          browserTools.enabled = true;
          enableTerminalAgentHooks = true;
          # Empty on purpose: the retitle rules live in the `set_title` tool of the paseo-tools OMP
          # extension. The sync keeps keys missing here, so clear it.
          appendSystemPrompt = "";
          terminalProfiles = lib.optionals ompEnabled [
            {
              id = "profile_mum3f4d9_qfk51hlr8v";
              name = "omp";
              command = "omp";
              args = ["{{{prompt}}}"];
            }
          ];
          cors.allowedOrigins = ["https://app.paseo.sh"];
          relay.enabled = false;
        };
        app.baseUrl = "https://app.paseo.sh";
        pluginsEnabled = true;
        agents = {
          providers = {
            grok = {
              extends = "acp";
              label = "Grok Build";
              description = "SpaceXSI's coding agent, formerly Cursor";
              command = ["grok" "agent" "stdio"];
              env = {};
            };
            codex.enabled = false;
            copilot.enabled = false;
            pi.enabled = false;
            omp.enabled = ompEnabled;
            opencode.enabled = false;
          };
          skills.selection = {
            mode = "custom";
            skills = ["paseo" "paseo-help" "paseo-plugin"];
          };
        };
      };

      plugins = {
        agent-history = {};
        backlog = {};
        beautiful-chat = {};
        catppuccin-mocha = {};
        gsd-watch = lib.mkIf ompEnabled {};
        omp-usage = lib.mkIf ompEnabled {};
        project-groups = {};
        # macOS only: it samples top, vm_stat, and lsof (the package doesn't exist on Linux).
        system-health = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {};
        todowrite2-tasks.enabled = false;
        workspace-title-sync = {};
      };
    };

    targets.darwin.defaults = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      "com.apple.dock".persistent-apps = lib.mkOrder 130 [
        "${config.home.homeDirectory}/Applications/Home Manager Apps/Paseo.app"
      ];
    };
  };
}
