{self, ...}: {
  flake.modules.nixos.cm4 = {
    imports = [
      self.features.nixos.rpi4
    ];

    hardware.deviceTree.filter = "bcm2711-rpi-cm4.dtb";

    boot.initrd.availableKernelModules = [
      "sdhci_iproc"
    ];
  };
}
