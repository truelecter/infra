{
  inputs,
  self,
  ...
}: {
  flake.modules.nixos."hardware/raspberry-pi/rpi02" = {pkgs, ...}: {
    imports = [
      self.features.nixos.hardware.raspberry-pi.base
      inputs.nixos-hardware.nixosModules.raspberry-pi-3
    ];

    boot.kernelPackages = pkgs.linuxPackages_rpi02;

    hardware.raspberry-pi.firmware.uboot.package = pkgs.ubootRaspberryPi3_64bit;
  };
}
