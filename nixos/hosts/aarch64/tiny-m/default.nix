{
  profiles,
  suites,
  ...
}: {
  imports =
    suites.base
    ++ suites.klipper-printer
    ++ [profiles.nixos.hardware.raspberry-pi.cm4]
    ++ [
      ./hardware-configuration.nix
      ./klipper
      ./network.nix
    ];

  printer = {
    name = "Tiny-M";
    wifi.cm4ExternalAntenna = true;
  };

  system.stateVersion = "24.11";

  users.users.truelecter = {
    extraGroups = ["video" "gpio"];
  };
}
