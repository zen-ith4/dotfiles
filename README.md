# dotfiles

![Desktop preview](assets/preview.png)

Hand-written Linux desktop configs (CachyOS / KDE Plasma + Caelestia shell).

Layout mirrors `$HOME`, so files restore to the same relative paths.

Included:
- `fish` (config + functions), `starship.toml`
- Caelestia: `caelestia/`, `Caelestia/`, `caelestia-kde/`, `hypr/`, `quickshell`-independent `environment.d/`
- Terminals: `foot/` (primary), `alacritty/`, `konsolerc`
- `fastfetch/`, `btop/`, `cava/`, `micro/`, `fuzzel/`, `rofi/`
- Theming: `qt5ct/`, `qt6ct/`, `Kvantum/`, `gtk-*/settings.ini`, `fontconfig/`, `xsettingsd/`
- KDE: `kdeglobals`, `kwinrc`, `kwinrulesrc`, `kglobalshortcutsrc`, `kxkbrc`, `kscreenlockerrc`, `plasmashellrc`, `plasma-*.desktop-appletsrc`, `mimeapps.list`, `user-dirs.dirs`
- App configs: VSCodium user settings/keybindings, Shelly, walksylib, skwd-wall-v2, input-remapper-2, autostart entries

Excluded on purpose: secrets, SSH, VPN/proxy, browser/messenger profiles, caches, logs, state, history, media and other binaries (see `.gitignore`).

## Restore

Preview first:

```sh
rsync -av --dry-run ~/dotfiles/ ~/
```

Then copy (does not delete anything):

```sh
rsync -av ~/dotfiles/ ~/
```

Restart the shell/apps to pick changes up.

## Packages

Regenerate the lists on this machine:

```sh
pacman -Qqen > pkglist-native.txt   # repo packages
pacman -Qqem > pkglist-aur.txt      # foreign/AUR packages
```

Install on a fresh system:

```sh
sudo pacman -S --needed - < pkglist-native.txt
# AUR helper, e.g.
yay -S --needed - < pkglist-aur.txt
```
