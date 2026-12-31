{self, ...}: let
  cask.homebrew.casks = ["sublime-text"];
in {
  flake.modules.darwin."apps/sublime-text" = cask;

  flake.modules.homeManager = {
    # File associations.
    "apps/sublime-text".tl.services.duti = {
      enable = true;
      associations = ''
        com.sublimetext.4 .md all
        com.sublimetext.4 .xml all
        com.sublimetext.4 public.json all
        com.sublimetext.4 public.plain-text all
        com.sublimetext.4 public.python-script all
        com.sublimetext.4 public.shell-script all
        com.sublimetext.4 public.source-code	all
        com.sublimetext.4 public.text all
        com.sublimetext.4 public.unix-executable all
      '';
    };

    # For homes without nix-darwin.
    "apps/sublime-text-systemless".imports = [
      self.profiles.homeManager.os.macos.homebrew
      cask
    ];
  };
}
