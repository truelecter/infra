{
  self,
  inputs,
  lib,
  ...
}: let
  inherit (self) features users;

  suites = self.lib.buildSuites (_: {
    base = with features.darwin; [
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
      features.darwin.apps.sublime-text
    ];

    system-preferences = [
      features.darwin.os.macos.system-preferences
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
        inherit inputs features suites users;
        inherit (self) catalog overlays;
      };
      modules =
        [
          home.darwinModules.home-manager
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
