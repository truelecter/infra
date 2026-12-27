{profiles, ...}: {
  homebrew.casks = ["sublime-text"];

  home-manager.sharedModules = [profiles.home.darwin.associations];
}
