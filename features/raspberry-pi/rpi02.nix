{
  inputs,
  self,
  ...
}: {
  flake.modules.nixos.rpi02 = {pkgs, ...}: {
    imports = [
      self.features.nixos.rpi-base
      inputs.nixos-hardware.nixosModules.raspberry-pi-3
    ];

    boot.kernelPackages = pkgs.linuxPackages_rpi02;

    hardware.raspberry-pi.firmware.uboot.package = pkgs.ubootRaspberryPi3_64bit;
  };
}
