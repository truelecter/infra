{
  lib,
  self,
  ...
}: let
  inherit (self) catalog;
in {
  flake.modules = lib.genAttrs ["nixos" "darwin"] (class: {
    "nix/build-machines" = {
      config,
      lib,
      ...
    }: let
      builder-username = "remote-builder";

      mkBuildMachine = {
        hostName,
        maxJobs,
        speedFactor ? maxJobs * 10,
        systems,
        supportedFeatures ? [
          "nixos-test"
          "benchmark"
          "kvm"
          "big-parallel"
        ],
      }: {
        inherit hostName maxJobs speedFactor systems supportedFeatures;

        sshUser = builder-username;
        sshKey = config.sops.secrets.remote-builder-pk.path;
      };
    in {
      imports = [self.profiles.${class}.security.sops];

      environment.etc."ssh/ssh_config.d/100-linux-builder.conf".text = ''
        Host mm4-builder
          User ${builder-username}
          Hostname tl-mm4
          HostKeyAlias mm4-builder
          Port ${toString catalog.hosts.tl-mm4.linuxBuilder.sshPort}
          IdentityFile ${config.sops.secrets.remote-builder-pk.path}
      '';

      nix = {
        distributedBuilds = true;

        buildMachines = map mkBuildMachine [
          {
            maxJobs = 10;
            hostName = "mm4-builder";
            systems = [
              "aarch64-linux"
            ];
          }
          {
            maxJobs = 10;
            hostName = "tl-mm4";
            systems = [
              "aarch64-darwin"
            ];
          }
          {
            maxJobs = 4;
            # Builds go to a separate store on the big /cache disk
            hostName = "depsos?remote-store=/cache/nix-builder";
            systems = [
              "x86_64-linux"
              "i686-linux"
            ];

            supportedFeatures =
              [
                "nixos-test"
                "benchmark"
              ]
              # do not build delegate big-parallel when on powerful wsl host
              ++ lib.optional (config.networking.hostName != "tl-wsl") "big-parallel";
          }
        ];
      };

      sops.secrets = {
        remote-builder-pk = {
          sopsFile = "${self}/secrets/ssh/remote-builder";
          format = "binary";
          group = "wheel";
        };
      };
    };
  });
}
