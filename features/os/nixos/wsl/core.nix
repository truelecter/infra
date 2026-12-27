{inputs, ...}: {
  flake.modules.nixos."os/nixos/wsl/core" = {pkgs, ...}: {
    imports = [inputs.nixos-wsl.nixosModules.wsl];

    wsl = {
      enable = true;

      startMenuLaunchers = true;
      # docker-native.enable = true;
      # docker-desktop.enable = true;
      interop.register = true;

      usbip.enable = true;
    };

    environment.systemPackages = [
      pkgs.dbus
    ];
  };
}
