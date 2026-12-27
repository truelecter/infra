{lib, ...}: let
  username = "andrii.panasiuk";
in {
  imports = [
    (import ./__common-gui.nix {inherit username;})
  ];

  home-manager.users.${username} = {
    imports = [../standalone/apanasiuk.nix];

    # Tunnelblick plugin for this machine's work VPN.
    programs.paseo.plugins.vpn = {};

    targets.darwin.defaults."com.apple.dock".persistent-apps = lib.mkAfter [
      "/Applications/Cisco/Cisco Secure Client.app"
    ];
  };
}
