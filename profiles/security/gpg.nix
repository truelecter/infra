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

    "security/gpg-agent" = {pkgs, ...}: {
      home.packages = [pkgs.gnupg];

      services.gpg-agent = {
        enable = true;
        enableSshSupport = true;
      };
    };
  };
}
