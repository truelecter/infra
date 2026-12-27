{lib, ...}: {
  flake.modules = lib.genAttrs ["nixos" "darwin"] (_: {
    tailscale = {
      services.tailscale = {
        enable = true;
      };
    };
  });
}
