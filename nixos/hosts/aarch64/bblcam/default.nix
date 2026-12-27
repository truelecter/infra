{
  suites,
  features,
  users,
  ...
}: {
  imports =
    [
      features.nixos.nix.caches
      features.nixos.networking.tailscale

      features.nixos.os.nixos.base
      features.nixos.security.root-password

      users.nixos.truelecter
    ]
    ++ suites._3d-printing
    ++ [features.nixos.hardware.raspberry-pi.rpi02]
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
