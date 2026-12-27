{self, ...}: {
  flake.modules.homeManager."dev/ide/cursor" = {
    config,
    pkgs,
    lib,
    ...
  }: {
    imports = [
      self.features.homeManager.dev.ide.base
    ];

    home.shellAliases = {
      cursor = "~/.config/path/cursor";
      code = "~/.config/path/cursor";
    };

    home.file = let
      cursor = lib.getExe pkgs.code-cursor;
    in {
      ".config/path/cursor" = {
        executable = true;
        source = cursor;
      };
      ".config/path/code" = {
        executable = true;
        source = cursor;
      };
    };

    programs.cursor = {
      enable = true;
    };

    targets.darwin.defaults = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      "com.apple.dock".persistent-apps = lib.mkOrder 120 [
        "${config.home.homeDirectory}/Applications/Home Manager Apps/Cursor.app"
      ];
    };
  };
}
