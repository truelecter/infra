# What the system profiles give a managed host, for homes on machines that only have Nix and
# Home Manager.
{
  lib,
  pkgs,
  flake,
  ...
}: let
  fonts = import ../common/_files/fonts.nix {inherit pkgs;};
in {
  programs.home-manager.enable = true;

  home = {
    packages =
      fonts
      ++ [pkgs.gnupg];

    shellAliases = {
      hms = "home-manager switch --flake";
    };
  };

  services.gpg-agent = {
    enable = true;
    enableSshSupport = true;
  };

  # Only what the Nix daemon accepts from an untrusted user. Substituters, builders and trusted
  # users belong to /etc/nix/nix.conf, which Home Manager can't write.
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
      nixpkgs.to = flake.lib.lockedRef "nixpkgs";
      l.to = flake.lib.lockedRef "latest";
    };
  };
}
