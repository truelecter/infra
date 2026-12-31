{self, ...}: {
  flake.modules.homeManager."dev/ide/cursor" = {
    config,
    pkgs,
    lib,
    ...
  }: let
    cfg = config.programs.cursor;

    # `programs.cursor.package = null`: Cursor is installed and updated outside of Nix. New installs
    # are named Grok Build, but keep Cursor's settings and extensions folders.
    isExternal = cfg.package == null;
    externalApp = "/Applications/Grok Build.app";
    command =
      if isExternal
      then lib.escapeShellArg "${externalApp}/Contents/Resources/app/bin/cursor"
      else "~/.config/path/cursor";
  in {
    imports = [
      self.profiles.homeManager.dev.ide.base
    ];

    home.shellAliases = {
      cursor = command;
      code = command;
    };

    home.file = lib.mkMerge [
      (lib.mkIf (!isExternal) {
        ".config/path/cursor" = {
          executable = true;
          source = lib.getExe cfg.package;
        };
        ".config/path/code" = {
          executable = true;
          source = lib.getExe cfg.package;
        };
      })

      # Home Manager only does this for its own package: without the index, Cursor scans the
      # extensions directory at the next start and finds the linked ones.
      (lib.mkIf isExternal {
        ".cursor/extensions/.extensions-immutable.json" = {
          text = pkgs.vscode-utils.toExtensionJson cfg.profiles.default.extensions;
          onChange = "run rm -f .cursor/extensions/{extensions.json,.init-default-profile-extensions}";
        };
      })
    ];

    programs.cursor = {
      enable = true;
      profiles.default.enableUpdateCheck = lib.mkIf isExternal (lib.mkForce null);
    };

    targets.darwin.defaults = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      "com.apple.dock".persistent-apps = lib.mkOrder 120 [
        (
          if isExternal
          then externalApp
          else "${config.home.homeDirectory}/Applications/Home Manager Apps/Cursor.app"
        )
      ];
    };
  };
}
