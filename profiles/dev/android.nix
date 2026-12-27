{
  flake.modules.homeManager."dev/android" = {pkgs, ...}: {
    home.packages = [
      pkgs.android-tools
    ];
  };
}
