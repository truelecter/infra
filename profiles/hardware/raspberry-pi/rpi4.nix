{
  inputs,
  self,
  ...
}: {
  flake.modules.nixos."hardware/raspberry-pi/rpi4" = {
    pkgs,
    lib,
    ...
  }: {
    imports = [
      self.profiles.nixos.hardware.raspberry-pi.base
      inputs.nixos-hardware.nixosModules.raspberry-pi-4
    ];

    boot = {
      # mk slightly higher priority than the default
      kernelPackages = lib.mkOverride 999 pkgs.linuxPackages_rpi4;
    };

    # from nixos-hardware
    hardware.raspberry-pi.firmware.uboot.package = pkgs.ubootRaspberryPi4_64bit;
    hardware.deviceTree.filter = lib.mkOverride 999 "bcm2711-rpi-4-b.dtb";
  };
}
