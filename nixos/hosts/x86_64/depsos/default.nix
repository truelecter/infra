{
  suites,
  profiles,
  catalog,
  ...
}: {
  imports =
    suites.base
    ++ [profiles.nixos.services.minecraft-server]
    ++ [
      profiles.nixos.nix.remote-builder
      profiles.nixos.services.https-certificate-issuer
      profiles.nixos.services.catalog-vhosts

      ./hardware-configuration.nix
      ./traffic-limit.nix

      ./db/postgres.nix
      ./db/mongo.nix

      ./vpn/tailscale-exit-node.nix

      ./zabbix.nix

      ./bots/pandora
      ./bots/asf.nix

      ./nginx.nix

      ./nix-cache
      ./nix-builder.nix

      ./sso.nix

      ./minecraft-servers
    ];

  networking.networkmanager = {
    enable = false;
  };

  # Cloudflare pulls NARs from nix-proxy over links with ~6% loss, where cubic
  # caps each connection at a few hundred KB/s. BBR doesn't back off on loss.
  boot.kernelModules = ["tcp_bbr"];
  boot.kernel.sysctl = {
    "net.core.default_qdisc" = "fq";
    "net.ipv4.tcp_congestion_control" = "bbr";
  };

  # we are in tight free space situation
  nix.settings = let
    MB = 1024 * 1024;
  in {
    min-free = 100 * MB;
    max-free = 500 * MB;
  };

  services.journald.settings.Journal.SystemMaxUse = "512M";

  systemd.services.NetworkManager-wait-online.enable = false;
  services.openssh.ports = [22 catalog.hosts.depsos.ssh.port];

  system.stateVersion = "22.05";
}
