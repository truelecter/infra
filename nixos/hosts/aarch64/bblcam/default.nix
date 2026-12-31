{
  suites,
  profiles,
  ...
}: {
  imports =
    [
      profiles.nixos.nix.caches
      profiles.nixos.networking.tailscale

      profiles.nixos.os.nixos.base
      profiles.nixos.security.root-password
      profiles.nixos.os.nixos.truelecter
    ]
    ++ suites._3d-printing
    ++ [profiles.nixos.hardware.raspberry-pi.rpi02]
    ++ [
      ./hardware-configuration.nix
      ./camera.nix
      ./network.nix
      ./wifi.nix
      ./usb-eth.nix
      ./watchdog.nix
      # ./almost-perlless.nix
      ./unoom.nix
    ];

  networking.firewall.enable = false;

  system.stateVersion = "25.05";

  users.users.truelecter = {
    extraGroups = ["video" "gpio"];
  };
}
