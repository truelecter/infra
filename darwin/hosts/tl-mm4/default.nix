{
  inputs,
  features,
  suites,
  users,
  ...
}: {
  imports =
    suites.base
    ++ suites.editors
    ++ suites.system-preferences
    ++ [
      features.darwin.nix.remote-builder
      features.darwin.nix.build-machines
      features.darwin.apps.parsec

      users.darwin.truelecter

      ./aarch-builder.nix
    ];

  _module.args = {
    nixpkgs = inputs.nixos;
  };

  services.openssh.enable = true;

  networking = {
    computerName = "TL-MM4";
    knownNetworkServices = [
      "Wi-Fi"
      "Thunderbolt Bridge"
      "Office VPN"
      "Community VPN"
      "Tailscale Tunnel"
    ];
  };

  nix-homebrew.taps."omlahore/homebrew-tap" = inputs.homebrew-omlahore-tap;

  homebrew = {
    taps = ["omlahore/tap"];
    brews = [
      {
        name = "omlahore/tap/removemacai";
        trusted = true;
      }
    ];
  };

  system.stateVersion = 5;

  system.primaryUser = "truelecter";
}
