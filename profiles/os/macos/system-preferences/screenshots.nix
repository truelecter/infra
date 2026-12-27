{
  flake.modules.homeManager."os/macos/system-preferences" = {
    config,
    lib,
    ...
  }: let
    location = "${config.home.homeDirectory}/Documents/Captures";
  in {
    targets.darwin.defaults."com.apple.screencapture".location = location;

    # macOS falls back to the desktop when the folder is missing.
    home.activation.createCapturesDir = lib.hm.dag.entryAfter ["writeBoundary"] ''
      run mkdir -p ${lib.escapeShellArg location}
    '';
  };
}
