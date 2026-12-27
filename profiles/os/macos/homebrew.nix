{inputs, ...}: {
  flake.modules.darwin."os/macos/homebrew" = {config, ...}: {
    imports = [inputs.nix-homebrew.darwinModules.nix-homebrew];

    # Homebrew itself comes from the nix-homebrew flake input, so its version
    # moves with flake.lock instead of going stale against the cask API.
    # Taps are pinned too: every tap in `homebrew.taps` needs a matching
    # `nix-homebrew.taps` entry, `brew tap` no longer works imperatively.
    nix-homebrew = {
      enable = true;
      user = config.system.primaryUser;
      autoMigrate = true;
      mutableTaps = false;
      taps = {
        "homebrew/homebrew-core" = inputs.homebrew-core;
        "homebrew/homebrew-cask" = inputs.homebrew-cask;
      };
    };

    homebrew = {
      enable = true;
      taps = [
        "homebrew/core"
        "homebrew/cask"
      ];
      # Anything not declared in nix gets uninstalled, app data included.
      onActivation.cleanup = "zap";
    };
  };

  # For homes without nix-darwin.
  flake.modules.homeManager."os/macos/homebrew" = {
    imports = [inputs.home-manager-brew.homeManagerModules.default];

    homebrew = {
      # The installer needs a terminal and sudo, see README.md.
      brewInstall = false;
      update = false;
      upgrade = false;
      # The filter fails the activation when no package is installed yet.
      ignoreMasChanges = false;
    };
  };
}
