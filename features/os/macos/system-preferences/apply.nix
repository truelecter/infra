{
  flake.modules.homeManager."os/macos/system-preferences" = {lib, ...}: {
    # Home Manager only writes the values. This applies them now instead of at the next login.
    home.activation.applyDarwinDefaults = lib.hm.dag.entryAfter ["setDarwinDefaults"] ''
      run /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u || true
      for app in Dock Finder SystemUIServer; do
        run /usr/bin/killall -qu "$USER" "$app" || true
      done
    '';
  };
}
