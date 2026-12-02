{
  lib,
  pkgs,
  ...
}: {
  boot = {
    supportedFilesystems = ["vfat" "ext4"];

    loader = {
      grub.enable = false;
      generic-extlinux-compatible = {
        enable = true;
        configurationLimit = lib.mkDefault 5;
      };
    };

    consoleLogLevel = 7;

    initrd.availableKernelModules = [
      "xhci_hcd"
      "xhci_pci"

      "usbhid"
      "usb_storage"

      "sdhci_pci"
      "mmc_block"

      "vc4"
      "pcie_brcmstb" # required for the pcie bus to work
      "reset-raspberrypi" # required for vl805 firmware to load
    ];
  };

  boot.kernelParams = ["console=serial0,115200n8" "console=tty1"];

  # glibc's arm64 UAPI headers (linux-headers 7.3+) use __u128, which tools/ in the
  # 6.18.64 vendor kernel lacks. Drop once the vendor kernel is 6.18.65+, which has it.
  boot.kernelPatches = [
    rec {
      name = "tools-add-128-bit-integer-types-for-aarch64";
      patch = pkgs.fetchpatch {
        name = name + ".patch";
        url = "https://github.com/torvalds/linux/commit/10a47fb67340bca274276faf855d7d460afd9a7a.patch";
        hash = "sha256-w6ZnvodW2kS3bqtZVvVN5qDt1Zc7fJvnywki3MBsER0=";
      };
    }
  ];

  hardware.enableRedistributableFirmware = true;

  # ensure these groups used by udev rules exist
  # as of raspberrypi-udev-rules-20250423
  users.extraGroups = {
    gpio = {};
    i2c = {};
    input = {};
    plugdev = {};
    spi = {};
    video = {};
  };

  services.udev.packages = [
    pkgs.raspberrypi-udev-rules
  ];

  systemd.tmpfiles.packages = [
    pkgs.raspberrypi-udev-rules
  ];

  # preffered the deviceTree from nixos-hardware
  boot.loader.generic-extlinux-compatible.useGenerationDeviceTree = lib.mkOverride 999 false;

  # from nixos-hardware
  hardware.raspberry-pi.firmware = {
    enable = lib.mkOverride 999 true;
    uboot = {
      enable = true;
      package = lib.mkOverride 999 pkgs.ubootRaspberryPiAarch64;
    };
  };
}
