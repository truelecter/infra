# `<node>.xata` from the router even when other resolvers come first.
{self, ...}: let
  inherit (self) catalog;
in {
  flake.modules.darwin."networking/lan-dns" = {lib, ...}: let
    inherit (catalog.networks) x290;
  in {
    environment.etc."resolver/${x290.domain}".text = lib.concatMapStrings (ns: "nameserver ${ns}\n") x290.nameservers;
  };
}
