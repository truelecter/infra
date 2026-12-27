# Shell basics shared by the system profile (../core.nix) and standalone homes
# (profiles/home/standalone.nix).
{pkgs}: {
  packages = with pkgs; [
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
}
