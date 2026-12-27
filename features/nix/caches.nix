{
  lib,
  self,
  ...
}: {
  flake.modules = lib.genAttrs ["nixos" "darwin"] (_: {
    "nix/caches".nix.settings = import ./_caches.nix {inherit (self) catalog;};
  });
}
