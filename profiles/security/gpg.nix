{
  flake.modules.homeManager = {
    "security/gpg" = {
      config,
      lib,
      pkgs,
      ...
    }: let
      pinentry = pkgs.writeShellScript "pinentry-credential-store" ''
        export CREDENTIAL_STORE_PINENTRY_FALLBACK=${pkgs.pinentry_mac}/${pkgs.pinentry_mac.binaryPath}
        exec ${lib.getExe pkgs.credential-store-pinentry} "$@"
      '';
    in {
      home.file = {
        # services.gpg-agent writes this file itself.
        ".gnupg/gpg-agent.conf" = lib.mkIf (!config.services.gpg-agent.enable) {
          text = "pinentry-program ${pinentry}\n";
        };
        ".gnupg/scdaemon.conf".text = "disable-ccid";
      };

      services.gpg-agent.extraConfig = "pinentry-program ${pinentry}";
    };

    "security/gpg-agent" = {
      lib,
      pkgs,
      ...
    }: {
      home.packages = [pkgs.gnupg];

      services.gpg-agent = {
        enable = true;
        enableSshSupport = true;
      };

      # Home Manager runs `gpg-agent --supervised`, which can't use launchd sockets and exits.
      launchd.agents.gpg-agent.config = {
        ProgramArguments = lib.mkForce [(lib.getExe' pkgs.gnupg "gpg-connect-agent") "/bye"];
        Sockets = lib.mkForce null;
      };
    };
  };
}
