{
  self,
  inputs,
  lib,
  ...
}: let
  inherit (self) profiles;

  hmSuites = self.lib.buildSuites (suites: {
    base = with profiles.homeManager; [
      system.base
      dev.git
      shell.direnv
      shell.zsh
      shell.tmux
      shell.nvim
    ];

    develop = with profiles.homeManager; [
      dev.aws
      dev.k8s
      dev.lang.terraform
      dev.lang.nix
      dev.lang.go
      dev.lang.python
      dev.lang.rust
    ];

    # Not for company-managed machines.
    personal = with profiles.homeManager; [
      dev.git-identity
      shell.ssh
      apps.one-password-zen
    ];

    gpg-agent = [
      profiles.homeManager.security.gpg-agent
    ];

    darwin-gui = with profiles.homeManager; [
      apps.zen
      apps.sublime-text
      shell.ghostty
      os.macos.tools
      security.gpg
      os.macos.system-preferences
      apps.bettercmdtab
    ];

    workstation =
      (with profiles.homeManager; [
        dev.ide.cursor
        dev.agent-tools
      ])
      ++ suites.base
      ++ suites.develop;

    ai = [
      profiles.homeManager.dev.ai
    ];

    android = [
      profiles.homeManager.dev.android
    ];

    # What the system configuration gives a managed host. Added to `homeConfigurations`, homes
    # don't import it.
    systemless = with profiles.homeManager; [
      nix.home-manager
      nix.settings
      shell.basics
    ];

    systemless-darwin =
      suites.systemless
      ++ (with profiles.homeManager; [
        system.fonts
        apps.sublime-text-systemless
      ]);

    server-dev = suites.develop ++ [inputs.nixos-vscode-server.homeModules.default];
  });

  # Option modules every home gets. Profiles are picked by suites, users and hosts instead.
  sharedModules = [
    self.homeModules.catppuccin
    self.homeModules.duti
    inputs.ai.homeModules.oh-my-pi
    inputs.ai.homeModules.paseo
    inputs.ai.homeModules.searxng
    self.homeModules.universal-vscode-setup
    self.homeModules.win-gpg-agent-passtrough
    self.homeModules.zen-browser
  ];

  homes = {
    darwin = self.lib.rakeLeaves ./users/darwin;
    linux = self.lib.rakeLeaves ./users/linux;
  };

  mkHome = {
    system,
    homeRoot,
    suites,
  }: username: module:
    inputs.home.lib.homeManagerConfiguration {
      pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [self.overlays.common];
        config.allowUnfree = true;
      };

      extraSpecialArgs = {
        inherit hmSuites;
      };

      modules =
        sharedModules
        ++ suites
        ++ [
          module
          {
            home = {
              inherit username;
              homeDirectory = "${homeRoot}/${username}";
            };
          }
        ];
    };

  mkHomes = platform: args:
    lib.mapAttrs' (username: module:
      lib.nameValuePair "${username}@${platform}" (mkHome args username module))
    homes.${platform};
in {
  # Homes by platform, for the hosts to attach to their accounts.
  flake.homes = homes;

  # The same homes on their own, for machines without a system configuration.
  flake.homeConfigurations =
    mkHomes "darwin" {
      system = "aarch64-darwin";
      homeRoot = "/Users";
      suites = hmSuites.systemless-darwin;
    }
    // mkHomes "linux" {
      system = "x86_64-linux";
      homeRoot = "/home";
      suites = hmSuites.systemless;
    };

  flake.modules =
    lib.genAttrs ["nixos" "darwin"] (_: {
      home-manager.home-manager = {
        inherit sharedModules;
        useUserPackages = true;
        useGlobalPkgs = true;
        backupFileExtension = ".bak";

        extraSpecialArgs = {
          inherit hmSuites;
        };
      };
    })
    // {
      homeManager = self.lib.rakeLeaves ./modules;
    };
}
