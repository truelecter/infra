{
  flake.modules.darwin.telegram.homebrew.casks = ["telegram-desktop"];

  flake.modules.homeManager.telegram = {pkgs, ...}: {
    home.packages = [pkgs.telegram-desktop];
  };
}
