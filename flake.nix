{
  description = "Infra Mk3.0 - The Parts";

  # nixpkgs & home-manager
  inputs = {
    latest.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixos.follows = "nixpkgs";

    darwin = {
      url = "github:LnL7/nix-darwin/nix-darwin-26.11";
      inputs = {
        nixpkgs.follows = "nixos";
      };
    };

    # Pins the Homebrew version; `nix flake update nix-homebrew` bumps brew.
    nix-homebrew = {
      url = "github:zhaofengli/nix-homebrew";
    };

    # Homebrew taps, pinned for nix-homebrew (mutableTaps = false). Bump the
    # core/cask taps together with nix-homebrew so brew understands their DSL.
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };

    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };

    homebrew-otsge-keg = {
      url = "github:otsge/homebrew-keg";
      flake = false;
    };

    homebrew-omlahore-tap = {
      url = "github:omlahore/homebrew-tap";
      flake = false;
    };

    home = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs = {
        nixpkgs.follows = "nixos";
      };
    };

    # Homebrew for homes without nix-darwin.
    home-manager-brew = {
      url = "github:koalalorenzo/home-manager-brew";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    home-unstable = {
      url = "github:nix-community/home-manager";
      inputs = {
        nixpkgs.follows = "latest";
      };
    };
  };

  # Library
  inputs = {
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs = {
        nixpkgs-lib.follows = "nixpkgs";
      };
    };

    flake-utils = {
      # For deduplication
      url = "github:numtide/flake-utils";
    };

    haumea = {
      url = "github:nix-community/haumea";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    devshell = {
      url = "github:numtide/devshell";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    # Its flake is for development only; shell/files imports `flake-module.nix` directly.
    files = {
      url = "github:mightyiam/files";
      flake = false;
    };

    terranix = {
      url = "github:terranix/terranix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
  };

  # Tools
  inputs = {
    nix-topology = {
      url = "github:oddlama/nix-topology";
      inputs = {
        nixpkgs.follows = "latest";
        flake-parts.follows = "flake-parts";
      };
    };

    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        utils.follows = "flake-utils";
      };
    };

    nixos-hardware = {
      url = "github:nixos/nixos-hardware";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    nixos-wsl = {
      # url = "github:nix-community/NixOS-WSL/73b681db219446267eb323763319d9438f26faf7";
      url = "github:nix-community/NixOS-WSL";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs = {
        nixpkgs.follows = "nixos";
      };
    };

    nixos-rockchip = {
      url = "github:nabam/nixos-rockchip";
      inputs = {
        utils.follows = "flake-utils";
        nixpkgsStable.follows = "nixos";
        nixpkgsUnstable.follows = "nixos";
      };
    };

    nixos-raspberrypi = {
      url = "github:nvmd/nixos-raspberrypi/develop";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    nixflix = {
      url = "github:kiriwalawren/nixflix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    nixos-vscode-server = {
      url = "github:nix-community/nixos-vscode-server";
      inputs = {
        flake-parts.follows = "flake-parts";
      };
    };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    nix4vscode = {
      url = "github:nix-community/nix4vscode";
      inputs = {
        nixpkgs.follows = "latest";
      };
    };

    nvfetcher = {
      url = "github:berberman/nvfetcher";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
      };
    };

    # Klipper and Kalico with plugins, firmware, Moonraker, Mainsail, KlipperScreen,
    # camera-streamer: overlay and NixOS modules (services.klipper replaces nixpkgs').
    klipper = {
      url = "github:truelecter/klipper.nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };

    yanms = {
      url = "github:truelecter/yanms.nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };

    # pinentry answering the OpenPGP card PIN from the macOS Keychain or Windows Credential Manager.
    credential-store-pinentry = {
      url = "github:truelecter/credential-store-pinentry";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };

    catppuccin = {
      url = "github:catppuccin/nix/release-26.11";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home";
      };
    };

    ncro = {
      url = "github:manic-systems/ncro";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs = {
        nixpkgs.follows = "latest";
        flake-parts.follows = "flake-parts";
        # bun2nix needs zig 0.15, which doesn't build on darwin with the clang 23 of `latest`.
        bun2nix.inputs.nixpkgs.follows = "nixpkgs";
      };
    };

    # OMP, its extensions and GSD, Paseo and its plugins, SearXNG: overlay and
    # Home Manager modules. Its own lock pins Paseo; the rest follows ours.
    ai = {
      url = "github:truelecter/ai.nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        latest.follows = "latest";
        flake-parts.follows = "flake-parts";
        llm-agents.follows = "llm-agents";
      };
    };

    # Disabled: sirius has no MT7927 card now. Also used in nixos/default.nix and sirius' wifi.nix.
    # Its v7.4 doesn't build: https://github.com/cmspam/mt7927-nixos/issues/8
    # mt7927 = {
    #   url = "github:cmspam/mt7927-nixos";
    #   inputs = {
    #     nixpkgs.follows = "nixpkgs";
    #   };
    # };
  };

  nixConfig = {
    extra-substituters = [
      "https://nix-proxy.tlctr.me"
    ];
    extra-trusted-public-keys = [
      "nix-proxy.tlctr.me:o0mf52dfc6glFzwRRquMmGaphNAidwF6L/q2IFyB9qk="
      "workflows:nGqDVYKhDZxnNXIemS1/Bq2+i1wwQ6GE/xG2OIiMNDw="
      "cuda-maintainers.cachix.org-1:0dq3bujKpuEPMCX6U4WylrUDZ9JyUG0VpVZa7CNfq5E="
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      "mic92.cachix.org-1:gi8IhgiT3CYZnJsaW7fxznzTkMUOn1RY4GmXdT/nXYQ="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "nrdxp.cachix.org-1:Fc5PSqY2Jm1TrWfm88l6cvGWwz3s93c6IOifQWnhNW4="
      "truelecter.cachix.org-1:bWHkQ/OM0MLHB9L6gftyaawCrEYkeZyygAcuojwslE0="
      "nabam-nixos-rockchip.cachix.org-1:BQDltcnV8GS/G86tdvjLwLFz1WeFqSk7O9yl+DR0AVM="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  outputs = inputs @ {flake-parts, ...}:
    flake-parts.lib.mkFlake {inherit inputs;} (
      {
        config,
        lib,
        self,
        ...
      }: let
        selfLib = import ./lib {inherit inputs lib;};
      in {
        # debug = true;

        systems = [
          "aarch64-darwin"
          "aarch64-linux"
          "x86_64-linux"
        ];

        flake = {
          lib =
            selfLib
            // {
              inherit (config) systems;
            };

          # `flake.modules` with names split at `/`: "apps/zen" is `features.<class>.apps.zen`.
          # The key makes a module imported twice apply once.
          features =
            lib.mapAttrs (class: modules:
              lib.foldl' lib.recursiveUpdate {} (lib.mapAttrsToList (name: module:
                  lib.setAttrByPath (lib.splitString "/" name) {
                    key = "features.${class}.${name}";
                    imports = [module];
                  })
                modules))
            self.modules;

          nixosModules = self.modules.nixos;
          homeModules = self.modules.homeManager;
        };

        imports =
          [
            inputs.flake-parts.flakeModules.modules

            ./parts/caches.nix
            ./parts/catalog
            ./parts/ci.nix
            ./parts/nixpkgs.nix
            ./parts/nixflix
            ./parts/overrides
            ./parts/raspberry-pi
            ./parts/rockchip
            ./parts/deploy-rs.nix
            ./parts/wsl
            ./parts/topology
            ./parts/universal-vscode-setup.nix
            ./parts/catppuccin.nix
            ./parts/zen-browser.nix

            ./shell

            ./nixos
            ./darwin
            ./home

            ./terranix
          ]
          ++ selfLib.importTree ./features;

        perSystem = {...}: {
          nixpkgs = {
            config = {
              allowUnfree = true;
            };
            overlays = [
              self.overlays.deploy-rs
              inputs.nvfetcher.overlays.default
              # inputs.nix4vscode.overlays.nix4vscode
              (_final: prev: {
                nix4vscode = inputs.nix4vscode.packages.${prev.stdenv.hostPlatform.system}.default;
              })
              self.overlays.latest-packages
            ];
          };
        };
      }
    );
}
