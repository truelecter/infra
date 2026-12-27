# Homebrew for homes without nix-darwin, which manages it on the darwin hosts.
{profiles, ...}: {
  imports = [profiles.home.darwin.associations];

  homebrew = {
    casks = ["sublime-text"];

    # The installer needs a terminal and sudo, see README.md.
    brewInstall = false;
    update = false;
    upgrade = false;
    # The filter fails the activation when no package is installed yet.
    ignoreMasChanges = false;
  };
}
