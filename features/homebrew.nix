{inputs, ...}: {
  # For homes without nix-darwin, which manages Homebrew on the darwin hosts.
  flake.modules.homeManager.homebrew = {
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
