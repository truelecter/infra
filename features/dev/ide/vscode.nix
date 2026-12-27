{self, ...}: {
  flake.modules.homeManager.vscode = {pkgs, ...}: {
    imports = [
      self.features.homeManager.ide-base
    ];

    programs.vscode = {
      enable = true;
      package = pkgs.vscode;
    };
  };
}
