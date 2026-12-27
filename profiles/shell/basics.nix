{lib, ...}: let
  packages = pkgs:
    with pkgs; [
      coreutils
      curl
      wget
      git
      jq
      neovim
      openssh_hpn
      rsync
      file
      gnused
      findutils
    ];

  aliases = {
    # quick cd
    ".." = "cd ..";
    "..." = "cd ../..";
    "cd.." = "cd ..";

    # internet ip
    # TODO: explain this hard-coded IP address
    myip = "dig +short myip.opendns.com @208.67.222.222 2>&1";

    mn = ''
      manix "" | grep '^# ' | sed 's/^# \(.*\) (.*/\1/;s/ (.*//;s/^# //' | sk --preview="manix '{}'" | xargs manix
    '';
    top = "btm";

    mkdir = "mkdir -pv";
    cp = "cp -iv";
    mv = "mv -iv";

    ll = "ls -l";
    la = "ls -la";

    path = "printf \\\"%b\\\\n\\\" \\\"\\\${PATH//:/\\\\\\n}\\\"";

    issh = "ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null";

    nix-cleanup = "nix-collect-garbage -d && sudo nix-collect-garbage -d";
  };

  variables = {
    # Use custom `less` colors for `man` pages.
    LESS_TERMCAP_md = "$(tput bold 2> /dev/null; tput setaf 2 2> /dev/null)";
    LESS_TERMCAP_me = "$(tput sgr0 2> /dev/null)";
  };
in {
  flake.modules =
    lib.genAttrs ["nixos" "darwin"] (_: {
      "shell/basics" = {
        lib,
        pkgs,
        ...
      }: {
        environment = {
          systemPackages = packages pkgs;
          shellAliases = aliases;

          pathsToLink = ["/share/zsh"];

          variables =
            variables
            // {
              # vim as default editor
              EDITOR = "vim";
              VISUAL = "vim";

              # Don't clear the screen after quitting a `man` page.
              MANPAGER = lib.mkDefault "less -X";
            };
        };
      };
    })
    // {
      # For homes without a system profile.
      homeManager."shell/basics" = {pkgs, ...}: {
        home = {
          # programs.neovim installs its own build.
          packages = lib.subtractLists [pkgs.neovim] (packages pkgs);
          sessionVariables = variables;
        };

        # Any other module's alias wins, as over the system-wide ones.
        programs.zsh.shellAliases = lib.mapAttrs (_: lib.mkDefault) aliases;
      };
    };
}
