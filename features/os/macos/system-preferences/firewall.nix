{
  flake.modules.darwin."os/macos/system-preferences" = {
    networking.applicationFirewall = {
      enableStealthMode = true;
      allowSignedApp = false;
      allowSigned = true;
    };
  };
}
