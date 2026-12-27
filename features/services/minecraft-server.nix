{
  inputs,
  self,
  ...
}: {
  flake.modules.nixos."services/minecraft-server" = {
    imports = [
      inputs.yanms.nixosModules.default
      self.features.nixos.security.sops
    ];

    users.groups.minecraft-servers-backup = {};

    sops.secrets = {
      minecraft-restic-pw-file = {
        key = "mc-restic-pw";
        sopsFile = "${self}/secrets/minecraft-server.yaml";
        mode = "0440";
        group = "minecraft-servers-backup";
      };

      minecraft-restic-env-file = {
        key = "mc-restic-env";
        sopsFile = "${self}/secrets/minecraft-server.yaml";
        mode = "0440";
        group = "minecraft-servers-backup";
      };
    };
  };
}
