{
  # For homes that nothing else activates.
  flake.modules.homeManager."nix/home-manager" = {
    programs.home-manager.enable = true;

    home.shellAliases.hms = "home-manager switch --flake";
  };
}
