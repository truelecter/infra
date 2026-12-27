{self, ...}: {
  flake.modules.nixos."hardware/raspberry-pi/cm4" = {
    imports = [
      self.features.nixos.hardware.raspberry-pi.rpi4
    ];

    hardware.deviceTree.filter = "bcm2711-rpi-cm4.dtb";

    boot.initrd.availableKernelModules = [
      "sdhci_iproc"
    ];
  };
}
