{hmSuites, ...}: let
  # Bedrock model ids with a thinking level: `opus55 "high"`.
  bedrock = id: level: "amazon-bedrock/global.${id}:${level}";
  opus56 = bedrock "anthropic.claude-opus-5-6";
  opus48 = bedrock "anthropic.claude-opus-4-8";
  sonnet56 = bedrock "anthropic.claude-sonnet-5-6";
  fable52 = bedrock "anthropic.claude-fable-5-2";
  gpt6 = name: bedrock "openai.gpt-6-${name}";
in {
  imports =
    hmSuites.gpg-agent
    ++ hmSuites.darwin-gui
    ++ hmSuites.workstation
    ++ hmSuites.ai
    ++ hmSuites.personal
    ++ hmSuites.android;

  home.stateVersion = "25.11";

  # OMP on Amazon Bedrock: the roles routed to in profiles/dev/ai.nix, mapped to models.
  programs.oh-my-pi = {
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
        # Opus 4.8 on Bedrock has no `xhigh` in the omp catalog.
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
      model = "amazon-bedrock/global.anthropic.claude-haiku-5-5";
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
