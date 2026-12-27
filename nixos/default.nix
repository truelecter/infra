{
  self,
  inputs,
  lib,
  ...
}: let
  inherit (self) profiles users;

  suites = self.lib.buildSuites (suites: {
    base =
      (with profiles.nixos; [
        os.nixos.base
        nix.settings
        shell.basics
        nix.caches
        networking.tailscale
        security.root-password
      ])
      ++ [users.nixos.truelecter];

    _3d-printing = with profiles.nixos; [
      networking.tailscale
      os.nixos.faster-linux
      os.nixos.minimize
      security.wifi-secrets
      {imports = [inputs.klipper.nixosModules.default];}
    ];

    klipper-printer = suites._3d-printing ++ [profiles.nixos.printer];

    wsl =
      suites.base
      ++ (with profiles.nixos; [
        os.nixos.wsl.core
        os.nixos.wsl.docker
        os.nixos.wsl.nvidia
      ]);
  });

  mkHost = {
    hostname,
    arch,
    configuration,
  }: let
    inherit (inputs) nix-topology ncro;
    system = "${arch}-linux";

    isLatest = self.catalog.hosts.${hostname}.nixpkgs == "latest";

    nixpkgsInput =
      if isLatest
      then "latest"
      else "nixpkgs";

    nixpkgs = inputs.${nixpkgsInput};

    home =
      if isLatest
      then inputs.home-unstable
      else inputs.home;
  in {
    ${hostname} = nixpkgs.lib.nixosSystem {
      specialArgs = {
        inherit inputs profiles suites users;
        inherit (self) catalog overlays;
      };
      modules =
        # commonNixosModules
        # ++
        [
          home.nixosModules.home-manager
          profiles.nixos.catppuccin
          nix-topology.nixosModules.default
          ncro.nixosModules.ncro
          # inputs.mt7927.nixosModules.default
        ]
        ++ [
          profiles.nixos.networking.topology
          profiles.nixos.networking.mdns
          (
            {lib, ...}: {
              topology.extractors = {
                services.enable = false;
                kea.enable = false;
                microvm.enable = false;
                nix-minecraft.enable = false;
                nixos-container.enable = false;
              };

              networking.hostName = lib.mkDefault hostname;

              # Locked refs keep the nixpkgs sources out of the closure, see lib/locked-ref.nix.
              nix.registry = {
                nixpkgs.to = self.lib.lockedRef nixpkgsInput;
                l.to = self.lib.lockedRef "latest";
              };

              nixpkgs = {
                hostPlatform = system;
                overlays = [
                  # inputs.nix-vscode-extensions.overlays.default
                  self.overlays.latest-packages
                  self.overlays.common-external
                  self.overlays.wsl
                  inputs.ai.overlays.default
                  inputs.credential-store-pinentry.overlays.default
                ];
                config.allowUnfree = true;
              };

              system.stateVersion = lib.mkDefault "23.05";
            }
          )
        ]
        ++ [configuration];
    };
  };
in {
  # Kernels used by two or more hosts of a system, built by CI before the hosts
  # (see parts/ci.nix), so each host substitutes the kernel instead of rebuilding
  # it. Only systems with NixOS hosts get it, so CI starts no job for the others.
  perSystem = {
    pkgs,
    system,
    ...
  }: let
    hosts =
      lib.filter
      (host: host.config.nixpkgs.hostPlatform.system == system)
      (lib.attrValues self.nixosConfigurations);

    kernelsByDrv =
      lib.groupBy
      (kernel: builtins.unsafeDiscardStringContext kernel.drvPath)
      (map (host: host.config.boot.kernelPackages.kernel) hosts);

    sharedKernels = lib.filterAttrs (_: kernels: lib.length kernels > 1) kernelsByDrv;
  in {
    ci = lib.optionalAttrs (hosts != []) {
      shared-kernels = pkgs.linkFarm "shared-kernels" (lib.mapAttrsToList (drv: kernels: {
          name = lib.removeSuffix ".drv" (baseNameOf drv);
          path = lib.head kernels;
        })
        sharedKernels);
    };
  };

  flake.nixosConfigurations = lib.pipe ./hosts [
    self.lib.rakeLeaves
    (lib.mapAttrsToList (arch: hosts: (lib.mapAttrsToList (hostname: configuration: {inherit arch hostname configuration;}) hosts)))
    lib.flatten
    (map mkHost)
    lib.mkMerge
  ];
}
