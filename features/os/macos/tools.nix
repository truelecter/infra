{
  flake.modules.homeManager."os/macos/tools" = {pkgs, ...}: {
    home = {
      packages = with pkgs; [
        duti
        iproute2mac
        launchdeck
      ];

      shellAliases = {
        empty-trash = "sudo rm -frv /Volumes/*/.Trashes; \
        sudo rm -frv ~/.Trash; \
        sudo rm -frv /private/var/log/asl/*.asl; \
        sqlite3 ~/Library/Preferences/com.apple.LaunchServices.QuarantineEventsV* 'delete from LSQuarantineEvent'";

        clear-dns-cache = "sudo dscacheutil -flushcache; \
        sudo killall -HUP mDNSResponder";
      };

      sessionVariables = {
        LSCOLORS = "gxfxcxdxcxegedabagccbd";
      };
    };
  };
}
