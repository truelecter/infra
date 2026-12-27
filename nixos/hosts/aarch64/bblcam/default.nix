{
  suites,
  features,
  users,
  ...
}: {
  imports =
    [
      features.nixos.caches
      features.nixos.tailscale

      features.nixos.base
      features.nixos.root-password

      users.nixos.truelecter
    ]
    ++ suites._3d-printing
    ++ [features.nixos.rpi02]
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
