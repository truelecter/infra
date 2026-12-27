# Every .nix file below `dir`, except those with a path component that starts with `_`.
{lib, ...}: dir:
lib.filter (
  path: let
    relative = lib.removePrefix (toString dir) (toString path);
  in
    lib.hasSuffix ".nix" relative && !lib.hasInfix "/_" relative
) (lib.filesystem.listFilesRecursive dir)
