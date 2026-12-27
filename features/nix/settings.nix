{
  lib,
  self,
  ...
}: {
  flake.modules =
    lib.genAttrs ["nixos" "darwin"] (_: {
      "nix/settings" = {lib, ...}: {
        nix = {
          settings = let
            GB = 1024 * 1024 * 1024;
          in {
            # Prevents impurities in builds
            sandbox = lib.mkDefault true;

            # Give root user and wheel group special Nix privileges.
            trusted-users = ["root"];

            keep-outputs = lib.mkDefault false;
            keep-derivations = lib.mkDefault true;
            builders-use-substitutes = true;
            experimental-features = ["flakes" "nix-command"];
            fallback = true;
            warn-dirty = false;
            require-sigs = false;

            # Some free space
            min-free = lib.mkDefault (5 * GB);
          };

          # Improve nix store disk usage
          gc = {
            automatic = true;
            options = "--delete-older-than 7d";
          };

          nixPath = [
            "nixpkgs=flake:nixpkgs"
            "home-manager=flake:home"
          ];
        };
      };
    })
    // {
      # For homes without a system profile. Only what the Nix daemon accepts from an untrusted user:
      # substituters, builders and trusted users belong to /etc/nix/nix.conf, which Home Manager
      # can't write.
      homeManager."nix/settings" = {
        lib,
        pkgs,
        ...
      }: {
        nix = {
          package = lib.mkDefault pkgs.nix;

          settings = {
            experimental-features = ["flakes" "nix-command"];
            fallback = true;
            warn-dirty = false;
          };

          gc = {
            automatic = true;
            options = "--delete-older-than 7d";
          };

          registry = {
            nixpkgs.to = self.lib.lockedRef "nixpkgs";
            l.to = self.lib.lockedRef "latest";
          };
        };
      };
    };
}
