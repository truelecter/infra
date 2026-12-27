{inputs, ...}: {
  flake.modules.nixos."security/sops" = {lib, ...}: {
    imports = [inputs.sops-nix.nixosModules.sops];

    sops.gnupg.sshKeyPaths = lib.mkDefault [
      "/etc/ssh/ssh_host_rsa_key"
    ];
  };

  flake.modules.darwin."security/sops" = {lib, ...}: {
    imports = [inputs.sops-nix.darwinModules.sops];

    sops.gnupg.sshKeyPaths = lib.mkDefault [
      "/etc/ssh/ssh_host_rsa_key"
    ];

    users = {
      knownGroups = ["keys"];
      groups.keys = {
        name = "keys";
        gid = 30001;
        members = ["root"];
        description = "Required by sops-nix";
      };
    };
  };
}
