{
  lib,
  pkgs,
  ...
}: let
  shell = import ./_files/shell.nix {inherit pkgs;};
in {
  environment = {
    systemPackages = shell.packages;
    shellAliases = shell.aliases;

    pathsToLink = ["/share/zsh"];

    variables =
      shell.variables
      // {
        # vim as default editor
        EDITOR = "vim";
        VISUAL = "vim";

        # Don't clear the screen after quitting a `man` page.
        MANPAGER = lib.mkDefault "less -X";
      };
  };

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
}
