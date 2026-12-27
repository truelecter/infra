{
  suites,
  profiles,
  users,
  ...
}: {
  imports =
    suites.base
    ++ suites.editors
    ++ suites.system-preferences
    ++ [
      profiles.darwin.security.gpg

      profiles.darwin.nix.remote-builder
      profiles.darwin.nix.build-machines

      users.darwin."andrii.panasiuk"

      # ./aarch-builder.nix
    ];

  networking = {
    computerName = "Andrii.Panasiuk";
    knownNetworkServices = [
      "Wi-Fi"
      "Thunderbolt Bridge"
      "Office VPN"
      "Community VPN"
      "Tailscale Tunnel"
    ];
  };

  homebrew.casks = [
    "tunnelblick"
  ];

  ids.gids.nixbld = 350;

  system.stateVersion = 4;

  system.primaryUser = "andrii.panasiuk";
}
