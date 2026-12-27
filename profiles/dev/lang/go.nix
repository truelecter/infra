{
  flake.modules.homeManager."dev/lang/go" = {
    programs.vscode-universal.profiles.default = {
      extensions = [
        "golang.go"
      ];
    };
  };
}
