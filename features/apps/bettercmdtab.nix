{
  flake.modules.homeManager."apps/bettercmdtab" = {
    config,
    pkgs,
    ...
  }: {
    home.packages = [pkgs.bettercmdtab];

    # All keys: https://bettercmdtab.app/docs
    xdg.configFile."bettercmdtab/config.json".text = builtins.toJSON {
      layoutMode = "windowPreview";
      displayMode = "activeWindow";
      sortOrder = "mruWindows";
      showWindowlessApps = false;
      expandTabsAsWindows = true;
    };

    targets.darwin.defaults."pro.bettercmdtab.BetterCmdTab"."GitHubUpdater.checkInterval" = "manual";

    launchd.agents.bettercmdtab = {
      enable = true;
      config = {
        ProgramArguments = [
          "/usr/bin/open"
          "-g"
          "${config.home.homeDirectory}/Applications/Home Manager Apps/BetterCmdTab.app"
        ];
        RunAtLoad = true;
      };
    };
  };
}
