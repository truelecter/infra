{self, ...}: {
  flake.modules.nixos."os/nixos/truelecter" = {pkgs, ...}: {
    imports = [self.profiles.nixos.security.truelecter-ssh-keys];

    users.users.truelecter = {
      isNormalUser = true;
      shell = pkgs.zsh;
      extraGroups = ["wheel" "docker"];
    };

    home-manager.users.truelecter = self.homes.linux.truelecter;
  };
}
