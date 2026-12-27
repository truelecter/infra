{
  flake.modules.darwin."os/macos/base" = {
    lib,
    config,
    ...
  }: {
    programs.zsh.enable = true;

    environment = {
      # darwinConfig = "${self}/lib/compat";

      shellAliases = {
        nrb = "darwin-rebuild switch --flake";
      };
    };

    nix = {
      nixPath = [
        # TODO: This entry should be added automatically via FUP's
        # `nix.linkInputs` and `nix.generateNixPathFromInputs` options, but
        # currently that doesn't work because nix-darwin doesn't export packages,
        # which FUP expects.
        #
        # This entry should be removed once the upstream issues are fixed.
        #
        # https://github.com/LnL7/nix-darwin/issues/277
        # https://github.com/gytis-ivaskevicius/flake-utils-plus/issues/107
        "darwin=/etc/nix/inputs/darwin"
      ];

      settings = {
        # Administrative users on Darwin are part of this group.
        trusted-users = ["@admin"];

        sandbox = "relaxed";
        # ICU data for Bun/JSC `Intl.*`
        extra-sandbox-paths = [
          "/usr/share/icu"
        ];
      };
    };

    system.systemBuilderArgs = lib.mkIf (config.nix.settings.sandbox == "relaxed") {
      sandboxProfile = ''
        (allow file-read* file-write* process-exec mach-lookup (subpath "${builtins.storeDir}"))
      '';
    };
  };
}
