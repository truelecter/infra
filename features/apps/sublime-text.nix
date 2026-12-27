{self, ...}: let
  cask.homebrew.casks = ["sublime-text"];
in {
  flake.modules.darwin.sublime-text = {
    imports = [cask];

    home-manager.sharedModules = [self.features.homeManager.sublime-text];
  };

  flake.modules.homeManager = {
    # File associations.
    sublime-text.tl.services.duti = {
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
    sublime-text-standalone.imports = [
      self.features.homeManager.homebrew
      self.features.homeManager.sublime-text
      cask
    ];
  };
}
