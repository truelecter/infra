{
  flake.modules.homeManager."os/macos/system-preferences" = {lib, ...}: let
    off = {enabled = false;};
    on = {enabled = true;};
    # Cmd+Space: ASCII space, key code 49, Command modifier.
    cmdSpace = {
      type = "standard";
      parameters = [32 49 1048576];
    };
  in {
    targets.darwin.defaults = {
      NSGlobalDomain = {
        # Use F1, F2, etc. keys as standard function keys.
        "com.apple.keyboard.fnState" = true;

        # Repeat a held key instead of showing the accent menu.
        ApplePressAndHoldEnabled = false;
        InitialKeyRepeat = 10;
        KeyRepeat = 2;

        NSAutomaticCapitalizationEnabled = false;
        NSAutomaticDashSubstitutionEnabled = false;
        NSAutomaticPeriodSubstitutionEnabled = false;
        NSAutomaticQuoteSubstitutionEnabled = false;
        NSAutomaticSpellingCorrectionEnabled = false;

        # No input source bubble next to the text cursor.
        TSMLanguageIndicatorEnabled = false;
      };

      # Written as one value: shortcuts missing here fall back to macOS defaults.
      "com.apple.symbolichotkeys".AppleSymbolicHotKeys =
        # Accessibility zoom and contrast.
        lib.genAttrs (map toString (lib.range 15 26)) (_: off)
        // {
          # Select previous input source.
          "60" = on // {value = cmdSpace;};
          # Select next source in Input menu.
          "61" = off // {value = cmdSpace;};
          # Spotlight, gives Cmd+Space to the input source switch.
          "64" = off // {value = cmdSpace;};
          # Mission Control: move between spaces.
          "79" = on;
          "80" = on;
          "81" = on;
          "82" = on;
          "164" =
            off
            // {
              value = {
                type = "standard";
                parameters = [65535 65535 0];
              };
            };
        };
    };
  };
}
