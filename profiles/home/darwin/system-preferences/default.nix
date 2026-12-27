{lib, ...}: {
  imports = [
    ./dock.nix
    ./finder.nix
    ./general.nix
    ./keyboard.nix
    ./screenshots.nix
    ./trackpad.nix
  ];

  # Home Manager only writes the values. This applies them now instead of at the next login.
  home.activation.applyDarwinDefaults = lib.hm.dag.entryAfter ["setDarwinDefaults"] ''
    run /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u || true
    for app in Dock Finder SystemUIServer; do
      run /usr/bin/killall -qu "$USER" "$app" || true
    done
  '';
}
