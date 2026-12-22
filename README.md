# Keenan's NixOS Config

<img src="https://github.com/user-attachments/assets/29c276e4-7192-48e5-80eb-4f5189828b07">

Flake-based NixOS configuration for my machines, built on the
**dendritic pattern** ([flake-parts](https://flake.parts) +
[import-tree](https://github.com/denful/import-tree) +
[flake-file](https://github.com/denful/flake-file)). Inputs are pinned with
[tack](https://github.com/manic-systems/tack) instead of `flake.lock`.

My previous, non-dendritic config is located in the `main` branch of this repo.

## Overview

- My primary use-case is gaming, so a majority of the work went into making that work how I want it.
- Preference on bleeding edge software when (easily) possible. Mesa-git and other nightly builds.
- I tinker a lot, so I'm constantly experimenting with various settings.

## Features

- **Dendritic modules**
- **Patched nixpkgs** with open pull requests applied by
  [tack](https://github.com/manic-systems/tack), which flags them once merged.
- **Impermanence** with `tmpfs` root, persistent state on `btrfs` subvolumes,
  declared via the [preservation](https://github.com/nix-community/preservation)
  module and [disko](https://github.com/nix-community/disko). LUKS encrypted.
- **Hardening** with [nix-mineral](https://cynicsketch.github.io/nix-mineral/)
- **Secrets** with [sops-nix](https://github.com/Mic92/sops-nix)
- **Secure Boot** support and reproducible bare-metal installs via
  [nixos-anywhere](https://github.com/nix-community/nixos-anywhere) +
  [nixos-facter](https://github.com/nix-community/nixos-facter).
- **Home Manager**, **nix-flatpak**, **plasma-manager**, and tons of others.

## Hosts

| Host | Role |
| --------------- | ------------------------------------------------------------ |
| `nixos-desktop` | Primary gaming desktop |
| `nixos-laptop` | Laptop |
| `nixos-htpc` | Couch gaming box |
| `regret` | Server (Raspberry Pi 4B) |
| `remorse` | Server (Raspberry Pi 4B) |

## Repo structure

```
.
├── .tack/                    # pins.toml (generated), lock, resolver, vendored nixpkgs patches
├── modules/
│   ├── flake/                # flake-file, inputs, host builder, nixpkgs/overlays/patches,
│   │                         # pkgs-by-name, git-hooks + treefmt, devshell, lib, site data, host facts
│   ├── profiles/             # composite aspects: base, desktop, gaming, ...
│   ├── hosts/<host>/         # per-host overrides & imports, facts
│   ├── apps/                 # per-application aspects
│   ├── desktop-environments/
│   ├── system/               # boot, networking, hardening, preservation, secure boot, ...
│   ├── users/
├── pkgs/                     # custom packages
├── assets/                   # non-Nix files
└── doc/
```

## Acknowledgements

Massively inspired by [Tom Hesse's Nix config](https://codeberg.org/tomhesse/nix-config).

Thanks to many people that have given me ideas and bits of code.

- [PopeRigby](https://codeberg.org/PopeRigby/config)
- [kiriwalawren](https://github.com/kiriwalawren/dotnix)
- [antnemr](https://codeberg.org/antnemr/nix-config)
- [Multipixelone](https://github.com/Multipixelone/infra)
- [hallettj](https://github.com/hallettj/home.nix)
- [DaRacci](https://github.com/DaRacci/nix-config)

Thanks to others for maintaining flakes and resources I utilize.

- [Chaotic Nyx](https://www.nyx.chaotic.cx/)
- [ProverbialPennance](https://github.com/ProverbialPennance) - [Just One More Repo](https://github.com/ProverbialPennance/just-one-more-repo)
- [powerofthe69](https://github.com/powerofthe69) - [nix-gaming-edge](https://github.com/powerofthe69/nix-gaming-edge)
- [bandithedoge](https://github.com/bandithedoge) - [NUR packages](https://github.com/bandithedoge/nur-packages)
- [Whovian9369](https://github.com/Whovian9369) - [nix-game-preservation](https://github.com/Whovian9369/nix-game-preservation) and [aaru](https://github.com/Whovian9369/aaru-nix-flake)
- [xddxdd](https://github.com/xddxdd) - [nix-cachyos-kernel](https://github.com/xddxdd/nix-cachyos-kernel)

Among many others. Thank you for your work!

- [mightyiam](https://github.com/mightyiam/dendritic) - Dendritic pattern

If you are not already, please consider contributing to the Nix ecosystem in any way you can!

## Disclaimer

Claude LLM was used for creating the following. Everything else is made by me. However, I also use it for rubberducking.

- [`doom-wad-extractor` script](modules/profiles/gaming/games/doom.nix)
- [`game-wrapper` script](pkgs/game-wrapper/package.nix)
- [fastfetch module](modules/apps/fastfetch.nix)
- `Remorse` downloader modules & [Mullvad tunnel](modules/system/mullvad-tunnel.nix)

## License

[MIT](./LICENSE)
