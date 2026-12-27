{
  flake.modules.homeManager.lang-go = {
    programs.vscode-universal.profiles.default = {
      extensions = [
        "golang.go"
      ];
    };
  };
}
