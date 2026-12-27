{
  flake.modules.nixos."wsl/docker" = {
    # wsl = {
    #   docker-desktop.enable = true;
    # };

    virtualisation.docker.enable = true;
  };
}
