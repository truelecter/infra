{self, ...}: {
  flake.modules.nixos."security/root-password" = {
    lib,
    config,
    ...
  }: {
    imports = [
      self.features.nixos.security.sops
    ];

    sops.secrets = {
      root-password = {
        key = "root-password";
        sopsFile = "${self}/secrets/nixos-common.yaml";
        neededForUsers = true;
      };
    };

    users.users.root = {
      uid = 0;
      hashedPasswordFile = config.sops.secrets.root-password.path;
    };
  };
}
