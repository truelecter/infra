{
  flake.modules.homeManager."os/macos/system-preferences" = {
    targets.darwin.defaults = {
      NSGlobalDomain = {
        AppleFontSmoothing = 0;

        AppleInterfaceStyle = "Dark";
        AppleInterfaceStyleSwitchesAutomatically = false;

        # Tab moves focus between all controls.
        AppleKeyboardUIMode = 3;

        AppleMeasurementUnits = "Centimeters";
        AppleMetricUnits = true;
        AppleTemperatureUnit = "Celsius";

        AppleShowAllExtensions = true;
        AppleShowAllFiles = true;
        AppleShowScrollBars = "Always";

        # Disable automatic termination of "inactive" apps.
        NSDisableAutomaticTermination = true;
        NSDocumentSaveNewDocumentsToCloud = false;
        NSNavPanelExpandedStateForSaveMode = true;
        NSNavPanelExpandedStateForSaveMode2 = true;
        NSScrollAnimationEnabled = true;
        NSTableViewDefaultSizeMode = 1;
        NSTextShowsControlCharacters = true;
        NSWindowResizeTime = 0.001;
        PMPrintingExpandedStateForPrint = true;
        PMPrintingExpandedStateForPrint2 = true;

        # Whether to hide the menu bar.
        _HIHideMenuBar = false;

        # No feedback sound when the volume changes.
        "com.apple.sound.beep.feedback" = 0;

        "com.apple.springing.enabled" = true;
        "com.apple.springing.delay" = 0.1;
      };

      "com.apple.ActivityMonitor" = {
        IconType = 5;
        ShowCategory = 101;
      };
    };
  };

  # System-wide preferences, written as root.
  flake.modules.darwin."os/macos/system-preferences" = {config, ...}: {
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
  };
}
