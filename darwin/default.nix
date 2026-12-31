{
  self,
  inputs,
  lib,
  ...
}: let
  inherit (self) profiles homes;

  suites = self.lib.buildSuites (_: {
    base = with profiles.darwin; [
      os.macos.base
      nix.settings
      shell.basics
      nix.caches
      system.fonts
      networking.tailscale
      os.macos.homebrew
      security.sops
      security.sudo-touch-id
      apps.one-password
      apps.telegram
      networking.lan-dns
    ];

    editors = [
      profiles.darwin.apps.sublime-text
    ];

    system-preferences = [
      profiles.darwin.os.macos.system-preferences
    ];
  });

  mkHost = {
    hostname,
    arch ? "aarch64",
    configuration,
  }: let
    inherit (inputs) darwin home;
    system = "${arch}-darwin";
  in {
    ${hostname} = darwin.lib.darwinSystem {
      specialArgs = {
        inherit inputs profiles suites homes;
        inherit (self) catalog overlays;
      };
      modules =
        [
          home.darwinModules.home-manager
          profiles.darwin.home-manager
        ]
        ++ [
          (
            {
              config,
              lib,
              pkgs,
              ...
            }: let
              username = config.system.primaryUser;
            in {
              networking.hostName = lib.mkDefault hostname;

              users = {
                users.${username} = {
                  home = "/Users/${username}";
                  shell = pkgs.zsh;
                };
                groups.keys.members = [username];
              };

              # Locked refs keep the nixpkgs sources out of the closure, see lib/locked-ref.nix.
              nix.registry.nixpkgs.to = self.lib.lockedRef "nixpkgs";
              nix.registry.l.to = self.lib.lockedRef "latest";

              nixpkgs = {
                hostPlatform = system;

                overlays = [self.overlays.common];

                config.allowUnfree = true;
              };
            }
          )
        ]
        ++ [configuration];
    };
  };
in {
  # Shared by the darwin hosts and `homeConfigurations` (home/default.nix).
  flake.overlays.common = lib.composeManyExtensions [
    self.overlays.latest-packages
    self.overlays.common-external
    inputs.ai.overlays.default
    inputs.credential-store-pinentry.overlays.default
  ];

  flake.darwinConfigurations = lib.pipe ./hosts [
    self.lib.rakeLeaves
    (lib.mapAttrsToList (hostname: configuration: {inherit hostname configuration;}))
    (map mkHost)
    self.lib.merge
  ];
}
