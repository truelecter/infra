{
  flake.modules.darwin."macos/system-preferences" = {
    networking.applicationFirewall = {
      enableStealthMode = true;
      allowSignedApp = false;
      allowSigned = true;
    };
  };
}
