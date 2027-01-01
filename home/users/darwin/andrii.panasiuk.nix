{
  hmSuites,
  lib,
  ...
}: let
  # LiteLLM model ids with a thinking level: `opus56 "high"`.
  litellm = id: level: "litellm/global.${id}:${level}";
  opus56 = litellm "anthropic.claude-opus-5-6";
  opus48 = litellm "anthropic.claude-opus-4-8";
  sonnet56 = litellm "anthropic.claude-sonnet-5-6";
  fable52 = litellm "anthropic.claude-fable-5-2";
  gpt6 = name: litellm "openai.gpt-6-${name}";
in {
  imports =
    hmSuites.gpg-agent
    ++ hmSuites.darwin-gui
    ++ hmSuites.workstation
    ++ hmSuites.ai
    ++ hmSuites.personal
    ++ hmSuites.android;

  home.stateVersion = "25.11";

  # OMP on a LiteLLM proxy: the roles routed to in profiles/dev/ai.nix, mapped to models.
  # LITELLM_BASE_URL and LITELLM_API_KEY come from ~/.omp/agent/.env.
  programs.oh-my-pi = {
    # On its default LiteLLM route OMP ignores cacheRetention for Claude (5 minute cache) and
    # offers no `max`. Binding controls are off by default for LiteLLM; without them Claude answers
    # 400 when earlier context changes, instead of dropping the affected thinking blocks.
    models.providers.litellm.modelOverrides =
      lib.genAttrs (map (name: "global.anthropic.claude-${name}") [
        "opus-5-6"
        "opus-4-8"
        "sonnet-5-6"
        "fable-5-2"
        "haiku-5-5"
      ]) (_: {
        api = "anthropic-messages";
        thinking = {
          mode = "anthropic-adaptive";
          efforts = ["low" "medium" "high" "xhigh" "max"];
        };
        compat.supportsLongCacheRetention = true;
        compat.supportsThinkingBindingControls = true;
      });

    settings = {
      modelRoles = {
        default = opus56 "high";
        slow = opus56 "xhigh";
        plan = opus56 "xhigh";
        task = opus56 "medium";
        smol = sonnet56 "low";
        tiny = sonnet56 "low";
        commit = gpt6 "luna" "low";
        review = gpt6 "astra" "high";
        secreview = gpt6 "sol" "high";
        frontier = fable52 "high";
        deep-research = fable52 "max";
        gsd-deep = opus56 "xhigh";
        gsd-heavy = opus56 "high";
        gsd-exec = opus56 "medium";
        gsd-standard = sonnet56 "high";
        gsd-light = sonnet56 "medium";
        gsd-review = gpt6 "astra" "high";
        gsd-security = gpt6 "sol" "high";
      };

      retry.fallbackChains = {
        default = [(opus48 "high")];
        slow = [(opus48 "max")];
        plan = [(opus48 "max")];
        task = [(opus48 "medium")];
        deep-research = [(opus56 "max") (opus48 "max")];
        gsd-deep = [(opus48 "max")];
        gsd-heavy = [(opus48 "high")];
        gsd-exec = [(opus48 "medium")];
      };
    };
  };

  # Per user: the model Paseo generates agent titles, branch names, commit and PR text with (the
  # thinking level goes in thinkingOptionId, not in the model id). The rest of programs.paseo is
  # in profiles/dev/ai.nix.
  programs.paseo.settings.agents.metadataGeneration.providers = [
    {
      provider = "omp";
      model = "litellm/global.anthropic.claude-haiku-5-5";
      thinkingOptionId = "low";
    }
  ];

  programs.paseo.settings.agents.providers = {
    claude.enabled = false;
    grok.enabled = false;
  };

  programs.paseo.plugins = {
    # Not in profiles/dev/ai.nix: corporate VPNs use Tailscale's address range too, and the daemon
    # would listen there.
    tailscale-listener = {};
    # Tunnelblick plugin for this machine's work VPN.
    vpn = {};
  };

  # Apps with a profile add themselves to the Dock there, ahead of these.
  targets.darwin.defaults."com.apple.dock".persistent-apps = [
    "/Applications/Slack.app"
    "/System/Applications/Mail.app"
    "/System/Applications/Calendar.app"
    "/Applications/Cisco/Cisco Secure Client.app"
  ];
}
