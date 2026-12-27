{
  self,
  inputs,
  lib,
  ...
}: let
  inherit (self) features users;

  suites = self.lib.buildSuites (_: {
    base = with features.darwin; [
      base
      nix-settings
      shell-basics
      caches
      fonts
      tailscale
      homebrew
      sops
      sudo-touch-id
      one-password
      telegram
      lan-dns
    ];

    editors = [
      features.darwin.sublime-text
    ];

    system-preferences = [
      features.darwin.system-preferences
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
        inherit (self) profiles;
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
