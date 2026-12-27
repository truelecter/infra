{
  suites,
  profiles,
  ...
}: {
  imports =
    suites.base
    ++ suites._3d-printing
    ++ [
      profiles.nixos.os.nixos.zfs
      ./hardware-configuration.nix
      ./wifi.nix
      ./wifi-watchdog.nix
      ./network-switch.nix
      ./3dprint
      ./home-assistant
      ./ide.nix
      ./bluetooth.nix
      ./topology.nix
      ./unifi-os-server.nix
      ./nas-wake.nix
    ];

  networking.firewall.enable = false;

  system.stateVersion = "24.11";
}
