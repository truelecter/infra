{self, ...}: {
  flake.modules.homeManager."dev/ide/vscode" = {pkgs, ...}: {
    imports = [
      self.features.homeManager.dev.ide.base
    ];

    programs.vscode = {
      enable = true;
      package = pkgs.vscode;
    };
  };
}
