{self, ...}: {
  flake.modules.nixos."security/wifi-secrets" = {
    imports = [self.features.nixos.security.sops];

    users.groups.wpa_supplicant = {};

    sops.secrets = {
      xata-password-env = {
        key = "wireless290Env";
        sopsFile = "${self}/secrets/wifi.yaml";
        mode = "0440";
        group = "wpa_supplicant";
      };
      xata-password = {
        key = "wireless290Pw";
        sopsFile = "${self}/secrets/wifi.yaml";
      };
    };
  };
}
