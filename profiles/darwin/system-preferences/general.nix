# System-wide preferences, written as root. The per-user ones are in
# profiles/home/darwin/system-preferences.
{config, ...}: {
  system.defaults = {
    smb = {
      NetBIOSName = config.networking.hostName;
      ServerDescription = config.networking.hostName;
    };

    # Prevent incessant nagging when opening downloaded apps. Per user, but kept here so that
    # standalone Home Manager configurations on managed machines don't turn quarantine off.
    LaunchServices.LSQuarantine = false;

    # Keep macOS up to date.
    SoftwareUpdate.AutomaticallyInstallMacOSUpdates = true;

    loginwindow = {
      DisableConsoleAccess = true;
      GuestEnabled = false;
      # Text to be shown on the login window. Default "\\U03bb".
      # LoginwindowText = null;
      PowerOffDisabledWhileLoggedIn = false;
      RestartDisabled = false;
      RestartDisabledWhileLoggedIn = false;
      SHOWFULLNAME = false;
      ShutDownDisabled = false;
      ShutDownDisabledWhileLoggedIn = false;
      SleepDisabled = true;
    };
  };
}
