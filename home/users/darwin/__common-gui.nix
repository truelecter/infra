{username}: {hmSuites, ...}: {
  home-manager.users.${username} = {
    imports = hmSuites.git ++ hmSuites.darwin-gui;

    home.stateVersion = "25.11";
  };

  users.groups.keys.members = [username];

  home-manager.backupFileExtension = ".bak";
}
