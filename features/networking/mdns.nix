# `<host>.local` over mDNS for hosts on the home LAN.
{self, ...}: let
  inherit (self) catalog;
in {
  flake.modules.nixos."networking/mdns" = {
    lib,
    config,
    ...
  }: let
    onLan = catalog.hosts.${config.networking.hostName}.net ? x290;
  in
    lib.mkIf onLan {
      services.avahi = {
        enable = true;
        nssmdns4 = true;
        settings.publish = {
          disable-publishing = false;
          publish-addresses = true;
        };
      };

      # One mDNS stack: avahi's.
      services.resolved.settings.Resolve.MulticastDNS = lib.mkIf config.services.resolved.enable false;
    };
}
