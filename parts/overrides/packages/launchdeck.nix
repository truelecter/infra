{
  rustPlatform,
  lib,
  sources,
  ...
}:
rustPlatform.buildRustPackage {
  pname = "launchdeck";
  version = lib.removePrefix "v" sources.launchdeck.version;
  inherit (sources.launchdeck) src;

  cargoLock = sources.launchdeck.cargoLock."Cargo.lock";

  # The build sandbox has no /bin/echo.
  checkFlags = ["--skip=create::tests::invalid_argument_quoting_is_rejected"];

  meta = {
    description = "TUI for launchd and Homebrew services";
    homepage = "https://github.com/sderosiaux/launchdeck";
    license = with lib.licenses; [mit asl20];
    mainProgram = "launchdeck";
    platforms = lib.platforms.darwin;
  };
}
