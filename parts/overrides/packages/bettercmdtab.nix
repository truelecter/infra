{
  stdenvNoCC,
  lib,
  sources,
  unzip,
  ...
}:
stdenvNoCC.mkDerivation {
  pname = "bettercmdtab";
  version = lib.head (lib.splitString "/" sources.bettercmdtab.version);
  inherit (sources.bettercmdtab) src;

  nativeBuildInputs = [unzip];

  sourceRoot = ".";

  dontConfigure = true;
  dontBuild = true;
  # Any change to the bundle breaks its signature.
  dontFixup = true;

  installPhase = ''
    mkdir -p $out/Applications
    cp -R BetterCmdTab.app $out/Applications/
  '';

  meta = {
    description = "Window switcher that replaces Cmd+Tab";
    homepage = "https://bettercmdtab.app";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.darwin;
    sourceProvenance = [lib.sourceTypes.binaryNativeCode];
  };
}
