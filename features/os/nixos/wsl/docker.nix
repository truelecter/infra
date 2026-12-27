{
  flake.modules.nixos."os/nixos/wsl/docker" = {
    # wsl = {
    #   docker-desktop.enable = true;
    # };

    virtualisation.docker.enable = true;
  };
}
