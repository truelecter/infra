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
    ++ suites.games
    ++ [
      profiles.darwin.security.yubikey

      profiles.common.remote-builder
      profiles.common.build-machines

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
