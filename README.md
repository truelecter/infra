<div align="center">
  <h1>truelecter's infra</h1>
  <img alt="hosts build" src="https://img.shields.io/github/actions/workflow/status/truelecter/infra/build-hosts.yaml?branch=master&event=push&style=for-the-badge&logo=github&label=hosts&labelColor=303446&color=40a02b" />
  <img alt="shells build" src="https://img.shields.io/github/actions/workflow/status/truelecter/infra/build-devshell.yaml?branch=master&event=push&style=for-the-badge&logo=github&label=shells&labelColor=303446&color=40a02b" />
  <img alt="nixos 26.11" src="https://img.shields.io/badge/NixOS-26.11-4bb7c9?style=for-the-badge&logo=nixos&logoColor=white&labelColor=303446" />
</div>

## Introduction

This repository contains the Nix code that builds my systems using flake-parts. None of these NixOS and Darwin configurations will work out of the box for you (unless you have my keys 😱).<br/>
This repo is intended for sharing some interesting parts of my infra and for some inspiration for how I was inspired myself based on other similar repos.<br/>

## Why Nix?

Nix allows for easy to manage, collaborative, reproducible deployments. This means that once something is setup and configured once, it works forever. If someone else shares their configuration, anyone can make use of it.

This flake is configured using [flake-parts](https://github.com/hercules-ci/flake-parts) for a modular approach.

## Repository Structure

- `/nixos` - NixOS configurations
  - `/nixos/hosts/x86_64` - x86_64 NixOS hosts
    - **tl-wsl** - WSL system
    - **depsos** - Server for publicly hosted services and Minecraft servers
    - **nas** - NAS with some multimedia stuff
    - **sirius** - Home Assistant and 3D printer coordination
  - `/nixos/hosts/aarch64` - aarch64 NixOS hosts
    - 3D Printers:
      - **voron** - Voron 2.4 300mm
      - **vzbot235** - VzBot 235
      - **tiny-m** - Tiny-M 150mm
    - **bblcam** - Camera for the Bambu printer
- `/darwin` - Darwin configurations
  - `/darwin/hosts` - aarch64-darwin hosts
    - **squadbook** - Main workstation
    - **tl-mm4** - aarch64-darwin and aarch64-linux builder
- `/home` - Home-manager configurations
  - `/home/users/darwin`, `/home/users/linux` - Self-contained homes, attached to accounts by the hosts. Can also be used on their own (`homeConfigurations`)
- `/parts` - flake-parts modules
  - `/parts/catalog` - Host catalog: networks, hosts, external devices, services and domains shared by host configs, deploy-rs, CI, topology and terranix (`nix eval --json .#catalog`)
  - `/parts/raspberry-pi` - Raspberry Pi specific configurations
  - `/parts/rockchip` - Rockchip SoC configurations
  - `/parts/k8s` - K3S wrappers and version pinning
- `/profiles` - Shared configuration, one file or folder per profile (see [Profiles](#profiles))
- `/lib` - Helper functions and utilities
- `/secrets` - Encrypted secrets (using sops-nix)
- `/shell` - Development shell configurations
- `/terranix` - Cloudflare DNS, Tailscale (policy file, MagicDNS, device tags) and the MikroTik router and AP through OpenTofu, partly derived from the host catalog

Some modules and packages come from my separate flakes:

- [`ai.nix`](https://github.com/truelecter/ai.nix) - AI agent tooling: oh-my-pi and Paseo, their extensions, plugins and Home Manager modules.
- [`klipper.nix`](https://github.com/truelecter/klipper.nix) - 3D printer stack: Klipper packages and plugins, `services.klipper`, KlipperScreen, camera-streamer.
- [`yanms.nix`](https://github.com/truelecter/yanms.nix) - Minecraft servers: the `services.yanms` module, modpacks and mod jars.

## Profiles

Every `.nix` file in `/profiles` is a flake-parts module that is loaded automatically, except paths starting with `_`. It publishes its part for each class it supports, named after its path:

```nix
{
  flake.modules.darwin."apps/telegram".homebrew.casks = ["telegram-desktop"];

  flake.modules.homeManager."apps/telegram" = {pkgs, ...}: {
    home.packages = [pkgs.telegram-desktop];
  };
}
```

Publishing doesn't enable anything. Suites (`nixos/default.nix`, `darwin/default.nix`, `home/default.nix`), hosts and users import profiles as `profiles.<class>.<category>.<name>`, for example `profiles.darwin.apps.telegram`. A profile that needs another one imports it the same way, through `self.profiles`. Configuration that only one host needs stays in that host's folder.

## Apply Configurations

### NixOS Hosts

For NixOS hosts, you can use [deploy-rs](https://github.com/serokell/deploy-rs) to deploy configurations:

```bash
deploy --skip-checks '.#<hostname>'
```

### Darwin Hosts

For macOS hosts running nix-darwin:

```bash
# First-time setup - bootstrap aarch64-linux builder
nix run github:nixos/nixpkgs/nixpkgs-23.11-darwin#darwin.linux-builder
nix build --builders 'builder@localhost aarch64-linux /etc/nix/builder_ed25519' .#darwinConfigurations.<hostname>.system

# Switch configuration (local)
darwin-rebuild switch --flake .#<hostname>

# Switch configuration (remote)
deploy --skip-checks '.#<hostname>'
```

### Home Manager Only

Every home in `/home/users` is also available as `<username>@darwin` or `<username>@linux` (x86_64), for machines without nix-darwin or NixOS, such as company-managed ones. It then also gets what the system configuration would provide (the `systemless` suites in `home/default.nix`).

On Macs, anything that needs root (firewall, login window, PAM) is left out. Apps missing from nixpkgs come from Homebrew: install it from <https://brew.sh> before the first switch. Homebrew packages that are not declared get uninstalled.

```bash
# First time
nix run github:nix-community/home-manager/release-26.11 -- switch -b bak --flake .#<username>@<platform>

# Later
home-manager switch -b bak --flake .#<username>@<platform>
```

### Cloudflare, Tailscale and MikroTik

Run from the repository root. The Cloudflare token, the Tailscale API key, the router password, the state passphrase and the public IPs come from `secrets/terraform.yaml`, the wifi passphrase from `secrets/wifi.yaml`. The state is committed, encrypted, in `terranix/state/terraform.tfstate`.

```bash
nix run .#infra.plan
nix run .#infra
```

## Development

A development shell is available with useful utilities:

```bash
nix develop
```

Entering the shell writes the config files generated from Nix (`.editorconfig`, `.conform.yaml`, `.github/settings.yml`, see `shell/files/`) and installs the git hooks: treefmt on commit and conform on the commit message. `nix fmt` formats the whole repository, and `nix flake check` fails when a generated file or the formatting is out of date.

## Resources

### Core

- [hercules-ci/flake-parts](https://github.com/hercules-ci/flake-parts) - Core of this flake.
- [LnL7/nix-darwin](https://github.com/LnL7/nix-darwin) - Darwin hosts management.
- [nix-community/NixOS-WSL](https://github.com/nix-community/NixOS-WSL) - WSL support for NixOS.
- [nix-community/home-manager](https://github.com/nix-community/home-manager) - Dotfiles and user management.
- [serokell/deploy-rs](https://github.com/serokell/deploy-rs) - Deployment tool for all the hosts.
- [Mic92/sops-nix](https://github.com/Mic92/sops-nix) - Secrets management.

### Repo management

- [numtide/devshell](https://github.com/numtide/devshell) - Shell environment for all the tools for this flake, and the git hooks.
- [mightyiam/files](https://github.com/mightyiam/files) - Repo config files generated from Nix.
- [numtide/treefmt-nix](https://github.com/numtide/treefmt-nix) - Formatters for `nix fmt` and the pre-commit hook.
- [berberman/nvfetcher](https://github.com/berberman/nvfetcher) - Source version management.

### Libraries

- [nix-community/haumea](https://github.com/nix-community/haumea) - Filesystem-based module system.
- [nixos/nixos-hardware](https://github.com/nixos/nixos-hardware) - Useful hardware-configuration modules.
- [nabam/nixos-rockchip](https://github.com/nabam/nixos-rockchip) - Useful modules for Rockchip SoCs.
- [nix-community/pyproject.nix](https://github.com/nix-community/pyproject.nix) - Python libraries fetching for certain packages.
- [nix-community/nix-vscode-extensions](https://github.com/nix-community/nix-vscode-extensions) - VSCode extensions management.
- [nix-community/nixos-vscode-server](https://github.com/nix-community/nixos-vscode-server) - VSCode server fixes for NixOS.

### Notable mentions

- [linyinfeng/dotfiles](https://github.com/linyinfeng/dotfiles) - Big inspiration for this flake structure and some library functions.

## Previous configurations

This is a third iteration of repository structure. You can find previous attempts here:

- [divnix/digga](https://github.com/divnix/digga)-based - [truelecter/infra@old-digga-config](https://github.com/truelecter/infra/tree/old-digga-config)
- [divnix/hive](https://github.com/divnix/hive)-based - [truelecter/infra@old-hive-config](https://github.com/truelecter/infra/tree/old-hive-config)
