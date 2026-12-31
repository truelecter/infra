let
  username = "gha-builder";
  key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL5gBk/gVG6wVBdZrtOcGu6TPZCtGCOkgZMndSA3tS7j";
in {
  flake.modules = {
    nixos."nix/github-actions-builder" = {
      users.users.${username} = {
        isNormalUser = true;
        openssh.authorizedKeys.keys = [key];
      };

      nix.settings.trusted-users = [username];
    };

    darwin."nix/github-actions-builder" = {config, ...}: {
      users = {
        knownUsers = [username];
        users.${username} = {
          uid = 398;
          # staff
          gid = 20;
          createHome = true;
          home = "/Users/${username}";
          shell = "/bin/zsh";
          # The key only talks to the Nix daemon: no shell, no forwarding.
          openssh.authorizedKeys.keys = [
            ''restrict,command="${config.nix.package}/bin/nix-daemon --stdio" ${key}''
          ];
        };
      };

      nix.settings.trusted-users = [username];

      system.activationScripts.postActivation.text = ''
        # Allow the CI builder to access ssh
        dseditgroup -o edit -a ${username} -t user com.apple.access_ssh
      '';
    };
  };
}
