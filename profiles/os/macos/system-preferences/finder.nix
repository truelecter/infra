{
  flake.modules.homeManager."os/macos/system-preferences" = {
    targets.darwin.defaults."com.apple.finder" = {
      AppleShowAllExtensions = true;
      AppleShowAllFiles = true;
      # Whether to display icons on the desktop.
      CreateDesktop = false;
      # Search the current folder by default.
      FXDefaultSearchScope = "SCcf";
      FXEnableExtensionChangeWarning = false;
      # List view.
      FXPreferredViewStyle = "Nlsv";
      QuitMenuItem = false;
      # home-manager declares this as `ShowPathBar`; Finder reads `ShowPathbar`.
      ShowPathbar = false;
      ShowStatusBar = true;
      _FXShowPosixPathInTitle = true;
    };
  };
}
