{
  flake.modules.homeManager."shell/ghostty" = {
    pkgs,
    lib,
    config,
    ...
  }:
    lib.mkMerge [
      (
        lib.mkIf (builtins.hasAttr "catppuccin" config) {
          catppuccin.ghostty.enable = true;
        }
      )
      {
        programs.ghostty = {
          enable = true;

          settings = {
            font-family = "IosevkaTerm Nerd Font Mono";
            font-size = 16;
            auto-update = "off";

            keybind = [
              "shift+enter=text:\\n"
            ];

            background = "#000000";
          };
        };
      }
      (
        lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
          targets.darwin.defaults."com.apple.dock".persistent-apps = lib.mkOrder 110 [
            "${config.home.homeDirectory}/Applications/Home Manager Apps/Ghostty.app"
          ];

          programs.ghostty = {
            package = pkgs.ghostty-bin;

            settings = {
              fullscreen = true;

              keybind = [
                "global:cmd+\\=toggle_quick_terminal"
                "global:cmd+§=toggle_quick_terminal"
              ];

              bell-features = "no-attention,no-title";
            };
          };
        }
      )
    ];
}
