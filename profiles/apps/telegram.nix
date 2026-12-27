{
  flake.modules.darwin."apps/telegram".homebrew.casks = ["telegram-desktop"];

  flake.modules.homeManager."apps/telegram" = {pkgs, ...}: {
    home.packages = [pkgs.telegram-desktop];
  };
}
