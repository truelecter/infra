{
  flake.modules.homeManager."os/macos/system-preferences" = let
    trackpad = {
      # 0 to enable Silent Clicking, 1 to disable.
      ActuationStrength = 1;
      # Tap to click.
      Clicking = true;
      # 0 for light clicking, 1 for medium, 2 for firm.
      FirstClickThreshold = 1;
      SecondClickThreshold = 1;
      TrackpadRightClick = true;
      TrackpadThreeFingerDrag = false;
    };
  in {
    targets.darwin = {
      defaults = {
        # Built-in and Bluetooth trackpads. nix-darwin's `system.defaults.trackpad`
        # writes both as well.
        "com.apple.AppleMultitouchTrackpad" = trackpad;
        "com.apple.driver.AppleBluetoothMultitouch.trackpad" = trackpad;

        NSGlobalDomain = {
          # Tap to click.
          "com.apple.mouse.tapBehavior" = 1;
          # Disable "Natural" scrolling direction.
          "com.apple.swipescrolldirection" = false;
          "com.apple.trackpad.enableSecondaryClick" = true;
          # Tracking speed, 0 to 3.
          "com.apple.trackpad.scaling" = 1.0;
          # Swipe between pages with two fingers.
          AppleEnableSwipeNavigateWithScrolls = true;
        };
      };

      # System Settings keeps this one per host too.
      currentHostDefaults.NSGlobalDomain."com.apple.mouse.tapBehavior" = 1;
    };
  };
}
