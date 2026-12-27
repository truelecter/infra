{
  flake.modules.darwin."apps/one-password" = {pkgs, ...}: {
    homebrew.casks = ["1password"];

    environment.systemPackages = [pkgs._1password-cli];

    # Because of 1Password requirements
    system.activationScripts.postActivation.text = ''
      cp ${pkgs._1password-cli}/bin/op /usr/local/bin/op
    '';
  };

  flake.modules.homeManager = {
    "apps/one-password" = {pkgs, ...}: {
      home.packages = [pkgs._1password-cli];
    };

    "apps/one-password-zen".programs.zen-browser.policies.ExtensionSettings."{d634138d-c276-4fc8-924b-40a0ea21d284}" = {
      install_url = "https://addons.mozilla.org/firefox/downloads/latest/1password-x-password-manager/latest.xpi";
      installation_mode = "force_installed";
    };
  };
}
