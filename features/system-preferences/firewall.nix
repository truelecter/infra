{
  flake.modules.darwin.system-preferences = {
    networking.applicationFirewall = {
      enableStealthMode = true;
      allowSignedApp = false;
      allowSigned = true;
    };
  };
}
