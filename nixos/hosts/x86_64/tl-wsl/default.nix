{
  inputs,
  suites,
  features,
  profiles,
  pkgs,
  lib,
  ...
}: {
  imports =
    suites.wsl
    ++ [
      features.nixos.build-machines

      ./secrets.nix
      ./bluetooth.nix
    ];

  wsl = {
    defaultUser = "truelecter";
    wrapBinSh = true;

    extraBin = let
      bashWrapper = with pkgs;
        runCommand "nixos-wsl-bash-wrapper"
        {
          nativeBuildInputs = [makeWrapper];
        } ''
          makeWrapper ${bashInteractive}/bin/bash $out/bin/bash \
            --prefix PATH ':' ${lib.makeBinPath [systemd gnugrep coreutils gnutar gzip getconf gnused procps which gawk wget curl util-linux]}
        '';
    in [
      {
        name = "bash";
        src = "${bashWrapper}/bin/bash";
      }
    ];
  };

  programs.nix-ld.enable = true;

  system.stateVersion = "22.11";

  services.openssh.enable = true;

  systemd.services.wsl-eth0-mtu = {
    wantedBy = ["multi-user.target"];
    before = ["tailscaled.target"];
    after = ["network.target"];
    serviceConfig.Type = "oneshot";
    script = "${pkgs.iproute2}/bin/ip link set eth0 mtu 1500";
  };

  users.users.truelecter = {
    uid = 1001;
  };

  home-manager.users.truelecter = {
    imports = [
      inputs.nixos-vscode-server.homeModules.default
      ({hmSuites, ...}: {imports = hmSuites.develop;})
    ];
    services.vscode-server = {
      enable = true;
      installPath = ["$HOME/.vscode-server" "$HOME/.cursor-server"];
      nodejsPackage = pkgs.nodejs_22;
      # enableFHS = true;
    };

    tl.services.win-gpg-agent = {
      enable = true;
      gpgconf = "D:\\Soft\\Scoop\\user\\apps\\gnupg\\current\\bin\\gpgconf.exe";
      # sockets.ssh.assuan = true;
      sockets = {
        gpg.enable = false;
        extra.wslRelativePath = "S.gpg-agent";
      };
      provision = {
        enable = true;
        # https://github.com/baliestri/pinentry-for-windows/releases
        pinentryFallback = "C:\\Users\\truelecter\\AppData\\Local\\Programs\\pinentry-for-windows\\pfw.x64.exe";
      };
    };
  };

  environment = {
    systemPackages = [
      pkgs.nixd
      pkgs.alejandra
    ];

    # Fixes missing tool via ssh, as wsl only respects session started with wsl.exe
    extraInit = ''
      export PATH="$PATH:/usr/lib/wsl/lib"
    '';
  };

  # boot.binfmt.emulatedSystems = ["aarch64-linux"];
}
