{self, ...}: {
  flake.modules.homeManager."shell/ssh" = let
    hostnames = builtins.attrNames self.deploy.nodes;
  in {
    home.file = {
      ".ssh/config" = {
        text = ''
          Include ~/.ssh/config.local

          Host ${builtins.concatStringsSep " " hostnames}
            User truelecter
            ForwardAgent yes

          Host depsos
            Port ${toString self.catalog.hosts.depsos.ssh.port}
        '';
      };
    };
  };
}
