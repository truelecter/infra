{inputs, ...}: {
  imports = [
    "${inputs.files}/flake-module.nix"

    ./conform.nix
    ./editorconfig.nix
    ./github-actions.nix
    ./github-settings.nix
  ];

  perSystem = {
    config,
    lib,
    pkgs,
    ...
  }: {
    # Like `format.generate name value`, with a header naming the Nix source.
    _module.args.generatedFile = nixSource: format: name: value:
      pkgs.runCommand name {} ''
        { echo "# Generated from ${nixSource} by write-files; do not edit."; cat ${format.generate name value}; } > $out
      '';

    # Rewrites the generated files on shell entry; `nix flake check` fails when a
    # committed copy differs from its Nix source.
    devshells.default = {
      packages = [config.files.writer.drv];

      devshell.startup.files.text = lib.getExe config.files.writer.drv;
    };
  };
}
