{hmSuites, ...}: {
  imports = hmSuites.personal ++ hmSuites.darwin-gui ++ hmSuites.base;

  home.stateVersion = "25.11";
}
