{pkgs, ...}: {
  fonts.packages = import ./_files/fonts.nix {inherit pkgs;};
}
