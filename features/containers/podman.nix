{
  flake.modules.nixos."containers/podman" = {
    virtualisation.podman = {
      enable = true;
      dockerCompat = true;
    };
  };
}
