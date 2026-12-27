{
  hmSuites,
  sshKeys,
  ...
}: let
  username = "truelecter";
in {
  imports = [
    (import ./__common-gui.nix {inherit username;})
  ];

  home-manager.users.${username}.imports = hmSuites.base;

  users.users.${username} = {
    openssh.authorizedKeys.keys = sshKeys;
  };
}
