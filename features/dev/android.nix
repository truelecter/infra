{
  flake.modules.homeManager.android = {pkgs, ...}: {
    home.packages = [
      pkgs.android-tools
    ];
  };
}
