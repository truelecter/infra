{lib, ...}: {
  flake.modules = lib.genAttrs ["nixos" "darwin"] (_: {
    "networking/tailscale" = {
      services.tailscale = {
        enable = true;
      };
    };
  });
}
