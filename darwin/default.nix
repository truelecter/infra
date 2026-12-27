{
  self,
  inputs,
  lib,
  ...
}: let
  inherit (self) features profiles users;

  suites = self.lib.buildSuites profiles (profiles: _suites: {
    base = with profiles; [
      common.core
      features.darwin.shell-basics
      common.caches
      features.darwin.fonts
      common.networking.tailscale

      darwin.core
      darwin.security.pam
      features.darwin.one-password
      features.darwin.telegram
      darwin.secrets
      darwin.lan-dns
    ];

    editors = [
      features.darwin.sublime-text
    ];

    system-preferences = with profiles.darwin.system-preferences; [
      firewall
      general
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
        inherit inputs features profiles suites users;
        inherit (self) catalog overlays;
      };
      modules =
        [
          home.darwinModules.home-manager
          inputs.nix-homebrew.darwinModules.nix-homebrew
        ]
        ++ [
          (
            {lib, ...}: {
              networking.hostName = lib.mkDefault hostname;

              # Locked refs keep the nixpkgs sources out of the closure, see lib/locked-ref.nix.
              nix.registry.nixpkgs.to = self.lib.lockedRef "nixpkgs";
              nix.registry.l.to = self.lib.lockedRef "latest";

              nixpkgs = {
                hostPlatform = system;

                overlays = [self.overlays.darwin];

                config.allowUnfree = true;
              };
            }
          )
        ]
        ++ [configuration];
    };
  };
in {
  # Shared by the darwin hosts and the standalone homes (home/default.nix).
  flake.overlays.darwin = lib.composeManyExtensions [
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
