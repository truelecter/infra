{inputs, ...}: {
  perSystem = {
    config,
    lib,
    pkgs,
    ...
  }: {
    devshells.default = {
      imports = ["${inputs.devshell}/extra/git/hooks.nix"];

      packages = [pkgs.conform];

      git.hooks = {
        enable = true;

        pre-commit.text = ''
          mapfile -d "" files < <(git diff --cached --name-only --diff-filter=d -z)
          if ((''${#files[@]})); then
            exec ${lib.getExe config.treefmt.build.wrapper} --fail-on-change --no-cache "''${files[@]}"
          fi
        '';

        # Allows WIP, fixup! and squash! commits locally, and merge commits.
        commit-msg.text = ''
          if git rev-parse -q --verify MERGE_HEAD >/dev/null ||
            head -n 1 "$1" | grep -Eq '^(WIP|wip)(:.*)?$|fixup!|squash!'; then
            exit 0
          fi
          exec ${lib.getExe pkgs.conform} enforce --commit-msg-file "$1"
        '';
      };
    };
  };
}
