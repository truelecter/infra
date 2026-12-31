# Company-managed Mac.
{hmSuites, ...}: {
  imports =
    hmSuites.gpg-agent
    ++ hmSuites.darwin-gui
    ++ hmSuites.workstation
    ++ hmSuites.ai;

  home.stateVersion = "26.11";

  programs.oh-my-pi.enable = false;

  # The company installs Grok Build (formerly Cursor) and Claude Code.
  programs.cursor.package = null;
  programs.paseo.settings.agents.providers = {
    claude.enabled = true;
    grok.enabled = true;
  };

  # Apps with a profile add themselves to the Dock there, ahead of these.
  targets.darwin.defaults."com.apple.dock".persistent-apps = [
    "/Applications/Slack.app"
    "/System/Applications/Mail.app"
    "/System/Applications/Calendar.app"
  ];
}
