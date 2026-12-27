{self, ...}: {
  flake.modules.nixos."services/https-certificate-issuer" = {
    config,
    lib,
    ...
  }: {
    imports = [
      self.features.nixos.services.acme
      self.features.nixos.security.sops
    ];

    # Prefer DNS-01 challenges over HTTP-01
    # See https://github.com/NixOS/nixpkgs/issues/210807 for this hack explanation
    options.services.nginx.virtualHosts = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule {
        config.acmeRoot = lib.mkDefault null;
      });
    };

    config = {
      security.acme.defaults = {
        environmentFile = config.sops.secrets.cloudflare.path;
        dnsProvider = "cloudflare";
      };

      services.nginx = {
        recommendedTlsSettings = true;
      };

      users.groups.acme.members = ["nginx"];

      sops.secrets.cloudflare = {
        sopsFile = "${self}/secrets/cloudflare.env";
        key = "";
        format = "dotenv";
      };
    };
  };
}
