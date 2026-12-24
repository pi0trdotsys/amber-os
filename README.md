<div align="center">

<img src="docs/banner.svg" width="100%" alt="">

# AMBER-OS

**A light, clickable Arch Linux desktop for a 2014 MacBook Air, dressed as the amber terminal of a 1980s control room.**

🇬🇧 English · [🇵🇱 Polski](README.pl.md)

[![CI](https://github.com/pi0trdotsys/amber-os/actions/workflows/ci.yml/badge.svg)](https://github.com/pi0trdotsys/amber-os/actions/workflows/ci.yml)
![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?logo=archlinux&logoColor=white)
[![License](https://img.shields.io/github/license/pi0trdotsys/amber-os)](LICENSE)

[Install](#getting-started) · [Shortcuts](#using-the-desktop) · [Report a problem](https://github.com/pi0trdotsys/amber-os/issues)

</div>

AMBER-OS turns an old laptop with 4 GB of RAM into a full everyday computer: browser, camera, microphone, screen sharing, a document reader and a database tool. It is also a terminal lab for SSH, Git, Python, Ansible and server administration.

These are my own configs for Arch Linux and the [Niri](https://github.com/YaLTeR/niri) window manager, not ready-made dotfiles. Two rules hold it together: reliability before effects, and no background program without a reason. Heavy work such as Docker runs on other machines.

## Screenshots

<p align="center">
  <img src="docs/screenshot-desktop.png" alt="Desktop with the SKALA terminal wallpaper, the Waybar panel at the top and three notifications" width="100%"><br>
  <sub>The desktop: a reactor control terminal as wallpaper, Waybar as an instrument panel, notifications in the corner</sub>
</p>

| Terminals | Power menu |
|:---:|:---:|
| <img src="docs/screenshot-terminals.png" alt="Two foot terminals side by side, one with fastfetch and one with btop" width="100%"> | <img src="docs/screenshot-power-menu.png" alt="Full-screen power menu with amber icons" width="100%"> |
| foot, starship, fastfetch and btop in the amber theme | wlogout |

<p align="center">
  <img src="docs/waybar-left.png" alt="Left half of the Waybar panel" width="100%"><br>
  <img src="docs/waybar-right.png" alt="Right half of the Waybar panel" width="100%"><br>
  <sub>The panel at 2×: each channel is an LED, a label and a value in a seven-segment font</sub>
</p>

## Features

- **About 490 MiB of RAM** for the whole desktop without a browser (measured), so 4 GB is enough for daily work.
- **Works with the mouse.** The application menu, the panel channels and the power menu are clickable, not only bound to keys.
- **A panel that reads like a machine.** Green LED means OK, amber busy, red error, dark off.
- **Privacy light.** A red plate appears while something records the microphone or shares the screen.
- **MacBook keys.** Brightness, keyboard light, volume and media keys work and show a short message on the screen.
- **Battery guard.** A notice at 15%, a critical one at 8%, and the laptop suspends at 4%.
- **Idle rules that respect SSH.** An idle laptop suspends only on battery. On mains power it stays reachable.
- **One palette everywhere,** from window borders to the terminal, GTK and Qt programs, and the lock screen.
- **Careful installer.** Each script lists its changes and asks first. Existing files are kept as backups.

## Getting started

### What you need

- A MacBook Air 11″ from early 2014. Other computers can use most of the configs, but the camera driver, the backlight settings and the keyboard light are specific to this model.
- Arch Linux already installed, with a network connection and a user who can use `sudo`.
- The desktop programs. **The install scripts do not add these,** so install them first: niri, waybar, foot, mako, fuzzel, swaybg, swaylock, swayidle, nwg-drawer, wlogout (AUR), xwayland-satellite, zsh with zsh-autosuggestions and zsh-syntax-highlighting, starship, tmux, neovim, btop, fastfetch, thunar, brightnessctl, playerctl, wl-clipboard, pavucontrol, wdisplays, blueman, network-manager-applet, polkit-gnome, PipeWire with WirePlumber, JetBrains Mono Nerd Font and the DSEG7 font (`ttf-dseg` from the AUR).

### Install

Clone the repository to `~/amber`. The scripts and configs expect that path.

```bash
git clone https://github.com/pi0trdotsys/amber-os.git ~/amber
cd ~/amber
./install-apps.sh    # applications, screen-sharing portal, FaceTime HD camera (AUR)
./install-base.sh    # fonts, archives, document reader, passwords, firewall, SSH, maintenance, Ansible
./install-theme.sh   # GTK and Qt theme, Papirus icons with amber folders, Bibata Amber cursor
./install-keys.sh    # media keys for mpv, power key opens the power menu
systemctl --user enable --now amber-battery-guard.timer   # battery guard
niri-session         # start the desktop from tty1
```

Run the scripts as a normal user, without `sudo`. Their messages are in Polish and they ask `[t/N]`: answer `t` or `y` to continue. The first three also write a log to `~/.cache`.

`link.sh` links the configs into `~/.config`; `install-base.sh` and `install-theme.sh` run it for you. An existing file is moved to `*.bak-DATE`, never deleted. Before `install-base.sh` edits a system file such as `/etc/fstab`, it explains the change and keeps a copy with the ending `.bak-amber-DATE`.

> [!IMPORTANT]
> Screen brightness needs the kernel parameter `acpi_backlight=native` in `/boot/loader/entries/arch.conf`.
> Without it the graphics driver skips `intel_backlight`, and `acpi_video0` does not control the panel.

> [!NOTE]
> Some configs contain the full path `/home/piotr` (Niri, swaylock, wlogout, qt5ct and qt6ct), because those
> programs do not expand `~`. Replace it if your user name is different: `grep -rn /home/piotr config`.

### Update

The configs are links into the repository, so pulling the changes is enough. Run `link.sh` again to add links for new files.

```bash
cd ~/amber && git pull && ./link.sh
```

## Hardware

| Part | Model |
|---|---|
| Laptop | MacBook Air 11″ Early 2014 (`MacBookAir6,1`) |
| Processor and graphics | Intel Core i5-4260U (Haswell), Intel HD 5000 |
| Memory | 4 GB, swap on zram |
| Wi-Fi | Broadcom BCM4360 (`broadcom-wl-dkms`) |
| Camera | FaceTime HD (`facetimehd-dkms` from the AUR) |
| System | Arch Linux, UEFI, systemd-boot, ext4, NetworkManager |

## Using the desktop

### Panel

| Channel | Shows | Click |
|---|---|---|
| `APPS` | application menu | opens nwg-drawer |
| privacy | red plate while the microphone records or the screen is shared | |
| `UPD` | pending updates, checked every hour: 0 green, 1–49 amber, 50 or more red | left: `pacman -Syu`, right: check now |
| `FW` `VPN` | firewall rules loaded, active VPN connection | left: firewall rules, right: connection editor |
| `NET` | Wi-Fi signal | left: choose a network, right: connection editor |
| Bluetooth | number of connected devices | Bluetooth manager |
| `VOL` | volume | left: mixer, right: mute, scroll: change |
| `LCD` | screen brightness | left: display settings, scroll: change |
| `BAT` (`CHG` when charging) | battery: warning at 25%, critical at 10% | left: battery report, right: btop |
| `CPU` `RAM` `TMP` | load (amber at 60%, red at 90%), memory (70% and 90%), temperature (red at 85 °C) | btop |
| clock, ⏻ | time in a seven-segment font, power menu | date, wlogout |

The colour thresholds for battery, load and memory are Waybar `states`, so they need no extra scripts.

### Function keys

With `Fn` the top row works as plain F1–F12.

| Key | Action |
|---|---|
| F1 / F2 | screen brightness ±5%, never below 2% |
| F3 / F4 | window overview / application menu |
| F5 / F6 | keyboard light ±10% |
| F7 / F8 / F9 | previous / play or pause / next (mpv, termusic and other MPRIS players) |
| F10 / F11 / F12 | mute / quieter / louder |
| power key | power menu; hold it for a hard power-off |

### Shortcuts

`Mod` is the Cmd key. `Mod+Shift+/` shows the full list on the screen.

| Shortcut | Action |
|---|---|
| `Mod+Return` / `Mod+D` | terminal / run a program |
| `Mod+Q` / `Mod+O` | close the window / window overview |
| `Mod+F` / `Mod+V` | maximize the column / float the window |
| `Mod+P` | copy a password from `pass` |
| `Mod+Ctrl+V` | clipboard history |
| `Mod+Shift+S` | screenshot of a selected area |
| `Mod+Alt+L` / `Mod+Shift+E` | lock the screen / leave Niri |

### Idle and battery

- The screen locks after 5 minutes. After 6 minutes the screen and the keyboard light go off.
- After 15 minutes the laptop suspends, but only on battery. On mains power it stays reachable over SSH.
- Closing the lid suspends the laptop. `install-base.sh` asks whether to turn that off on mains power.
- The screen is locked before every suspend.
- The battery guard checks the charge once a minute: notice at 15%, critical at 8%, suspend at 4%.

## Theme

| Role | Colour |
|---|---|
| case | `#090B0A` |
| panel | `#171A15` |
| amber | `#FFB000` |
| light | `#FFD36A` |
| LED OK | `#527B35` |
| alarm | `#D64B32` |

The same palette is used in Niri borders, Waybar, foot (16 colours), starship, tmux, btop, lazygit, neovim, fuzzel, mako, swaylock, wlogout, nwg-drawer, GTK 3 and 4 (adw-gtk3 with named colours), Qt 5 and 6 (qt5ct and qt6ct, Fusion), zathura and qutebrowser. Icons are Papirus-Dark with yellow folders, the cursor is Bibata Modern Amber, text is set in JetBrains Mono Nerd Font and numbers in DSEG7.

**The wallpaper** ([`assets/wallpaper.png`](assets/wallpaper.png)) is an amber SKALA terminal from a 1984 reactor control room: channel power map, unit parameters, trend, alarm panel and event log. [`bin/make-wallpaper.py`](bin/make-wallpaper.py) draws it with Pillow and adds what a real tube would: barrel distortion, scan lines, phosphor glow, grain, a burnt-in trace of an earlier screen, a 50 Hz hum band and rounded corners. It is a still image, so the CRT effect costs no memory or processor time.

## Tech stack

| Area | Programs |
|---|---|
| Desktop | Niri (set up on version 26.04), Waybar, fuzzel, mako, swaybg, swaylock, swayidle, nwg-drawer, wlogout, xwayland-satellite |
| Terminal | foot, zsh, starship, tmux, neovim (pylsp and ruff), btop, fastfetch, yazi, lazygit |
| Applications | qutebrowser, swayimg, mpv, termusic, zathura (PDF, EPUB, DjVu, CBZ), zeal, glow, geany, thunar |
| Data and passwords | duckdb, pgcli, sqlitebrowser, pass, cliphist |
| System | PipeWire, NetworkManager, bluez and blueman, tlp, thermald, nftables, gnome-keyring, polkit-gnome |
| Screen sharing | xdg-desktop-portal-gnome (ScreenCast for Niri) |

## Development

```
amber/
├─ config/          niri, waybar, foot, mako, fuzzel, gtk, qt, nvim and more (linked into ~/.config)
├─ bin/             function keys, idle rules, battery guard, Waybar modules, wallpaper generator
├─ zsh/zshrc        shell
├─ assets/          wallpaper
├─ docs/            banner and screenshots
├─ install-*.sh     installation in steps (sudo only where needed)
└─ link.sh          links the configs
```

[CI](.github/workflows/ci.yml) runs `shellcheck` on every shell script and `ruff` on the Python files. In an Arch Linux container it checks the configs with the real programs (`niri validate`, `foot --check-config`, `fuzzel --check-config`) and parses the Waybar, starship, lazygit, GTK and Qt files. actionlint and zizmor check the workflows, CodeQL scans Python and the workflows, OSV-Scanner and dependency review watch the dependencies, and Dependabot updates them.

```bash
pip install -r requirements-dev.txt
ruff check . && ruff format --check .
```

## Project status

This is the setup of one laptop, built for my own use. CI does not test the hardware (brightness, keys, camera, sleep); that is checked by hand. Menus, notifications and script messages are in Polish.

| Stage | State |
|---|---|
| Arch, Wi-Fi, Niri, panel, applications, firewall, SSH | done |
| Amber theme, battery guard, function keys, keyboard light | done |
| Sleep and wake, touchpad gestures, a real meeting (camera, microphone, screen sharing) | to test |
| Lab: Ansible inventory, backups with restic | planned |

## License

[MIT](LICENSE)
