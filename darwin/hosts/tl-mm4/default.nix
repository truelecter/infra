{
  inputs,
  profiles,
  suites,
  homes,
  ...
}: {
  imports =
    suites.base
    ++ suites.editors
    ++ suites.system-preferences
    ++ [
      profiles.darwin.nix.remote-builder
      profiles.darwin.nix.build-machines
      profiles.darwin.nix.github-actions-builder
      profiles.darwin.apps.parsec
      profiles.darwin.security.truelecter-ssh-keys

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
  home-manager.users.truelecter = homes.darwin.truelecter;
}
