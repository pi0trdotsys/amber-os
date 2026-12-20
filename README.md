<p align="center">
  <img src="docs/banner.svg" alt="AMBER-OS" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-MacBook_Air_11″_2014-FFB000?style=flat-square&labelColor=111111" alt="platform">
  <img src="https://img.shields.io/badge/Arch_Linux-rolling-FFD36A?style=flat-square&labelColor=111111&logo=archlinux&logoColor=FFD36A" alt="Arch Linux">
  <img src="https://img.shields.io/badge/niri-26.04-FFB000?style=flat-square&labelColor=111111" alt="niri">
  <img src="https://img.shields.io/badge/desktop_RAM-~490_MiB-527B35?style=flat-square&labelColor=111111" alt="RAM">
  <img src="https://img.shields.io/badge/license-MIT-A1A1A1?style=flat-square&labelColor=111111" alt="license">
</p>

<p align="center">
  <code>ARCH LINUX + NIRI ──────▸ 1984 CONTROL PANEL</code><br>
  <sub>A light, clickable desktop for a 2014 MacBook Air 11″ (4 GB RAM), dressed as the amber terminal of an industrial control room. Own configs, no ready-made dotfiles.</sub>
</p>

<p align="center"><sub><a href="README.pl.md">Polski</a> &nbsp;·&nbsp; English</sub></p>

<br>

## `01` &nbsp;What it is

A terminal lab for SSH, Git, Python, Ansible and server administration that is also a full everyday computer:
browser, camera, microphone, screen sharing for meetings, a document reader and a database tool.
Heavy work (Docker, containers) runs on other machines, not here.

```
look      amber monochrome, LED status dots, seven-segment readouts, thin amber window borders
budget    whole desktop without a browser: 500-900 MB RAM, measured ~490 MiB
rule      reliability before effects; no daemon without a reason; CRT only on the wallpaper
```

## `02` &nbsp;Look

<p align="center">
  <img src="docs/screenshot-desktop.png" alt="Desktop: SKALA wallpaper, Waybar panel, mako notifications" width="100%">
</p>
<p align="center"><sub>desktop: SKALA terminal wallpaper with CRT, Waybar as an instrument panel, mako notifications (OK · OSD · critical)</sub></p>

<p align="center">
  <img src="docs/screenshot-terminals.png" alt="foot with fastfetch and btop" width="49%">
  <img src="docs/screenshot-power-menu.png" alt="wlogout power menu" width="49%">
</p>
<p align="center"><sub>foot + starship + fastfetch, btop with the amber theme &nbsp;·&nbsp; power menu (wlogout)</sub></p>

<p align="center">
  <img src="docs/waybar-left.png" alt="Waybar, left half" width="100%"><br>
  <img src="docs/waybar-right.png" alt="Waybar, right half" width="100%">
</p>
<p align="center"><sub>Waybar at 2×: every channel is <code>[LED] LABEL value</code>, values in the DSEG7 seven-segment font</sub></p>

## `03` &nbsp;Hardware

| | |
|---|---|
| Model | MacBook Air 11″ Early 2014 (`MacBookAir6,1`) |
| CPU / GPU | Intel Core i5-4260U (Haswell) / Intel HD 5000 |
| RAM | 4 GB, swap on zram |
| Wi-Fi | Broadcom BCM4360 (`broadcom-wl-dkms`) |
| Camera | FaceTime HD (`facetimehd-dkms` from the AUR) |
| System | Arch Linux, UEFI, systemd-boot, ext4, NetworkManager |

> [!IMPORTANT]
> Screen brightness needs the kernel parameter `acpi_backlight=native` (in `/boot/loader/entries/arch.conf`).
> Without it i915 skips `intel_backlight` and `acpi_video0` does not drive the panel.

## `04` &nbsp;Install

```bash
git clone https://github.com/pi0trdotsys/amber-os.git ~/amber
cd ~/amber
./install-apps.sh    # applications, screen-sharing portal, FaceTime HD camera (AUR)
./install-base.sh    # fonts, archives, document reader, pass + keyring, firewall, SSH, maintenance, ansible
./install-theme.sh   # GTK/Qt theme, Papirus icons with amber folders, Bibata Amber cursor
./install-keys.sh    # mpv-mpris, power key -> power menu
niri-session         # from tty1
```

Each script says what it will change and asks before it starts, then writes a log to `~/.cache`.
`link.sh` links the configs into `~/.config`; an existing file is moved to `*.bak-DATE`, never deleted.

> [!NOTE]
> A few configs contain the absolute path `/home/piotr` (Niri autostart and binds, swaylock, wlogout, qt5ct/qt6ct),
> because those programs do not expand `~`. Replace it when you use another user name.

## `05` &nbsp;Desktop

**Waybar as an instrument panel.** LED: green = OK, amber = BUSY, red = ERROR, dark = off.
Thresholds are done with Waybar `states`, so there are no extra scripts or daemons for them.

| Channel | Shows | Click |
|---|---|---|
| `APPS` | application menu | nwg-drawer |
| privacy | red plate while the mic records or the screen is shared | |
| `UPD` | pending updates (`checkupdates`, hourly): 0 green, 1-49 amber, 50+ red | left: `pacman -Syu`, right: check now |
| `FW` `VPN` | nftables rules loaded · active NetworkManager VPN | left: ruleset, right: VPN connections |
| `NET` | Wi-Fi signal | left: `nmtui`, right: connection editor |
| `VOL` `LCD` | volume · screen brightness | pavucontrol · wdisplays, scroll changes the value |
| `CHG` | battery, warning 25%, critical 10% | left: battery report, right: btop |
| `CPU` `RAM` `TMP` | load 60/90%, memory 70/90%, coretemp 85 °C | |
| clock · ⏻ | DSEG7 clock · power menu | wlogout |

**Function keys** (`bin/amber-osd`, a short OSD bar in mako; with `Fn` they are plain F1-F12):

| Key | Action |
|---|---|
| F1 / F2 | screen brightness ±5%, never below 2% |
| F3 / F4 | Niri overview · application menu |
| F5 / F6 | keyboard backlight ±10% |
| F7 / F8 / F9 | previous / play-pause / next (MPRIS: mpv, termusic) |
| F10 / F11 / F12 | mute / volume down / up |
| power key | power menu; hold for a hard power-off |

**Idle and battery.** `bin/amber-idle` (swayidle): lock after 5 min, screen and keyboard light off after 6 min,
suspend after 15 min on battery only (on AC the laptop stays reachable over SSH).
`amber-battery-guard.timer` checks the battery once a minute: notice at 15%, critical at 8%, suspend at 4%.

## `06` &nbsp;Theme

| Role | Colour |
|---|---|
| case | `#090B0A` |
| panel | `#171A15` |
| amber | `#FFB000` |
| light | `#FFD36A` |
| LED OK | `#527B35` |
| alarm | `#D64B32` |

One palette everywhere: Niri borders, Waybar, foot (16 colours), starship, tmux, btop, lazygit, neovim, fuzzel, mako,
swaylock, wlogout, nwg-drawer, GTK 3/4 (adw-gtk3 + named colours), Qt 5/6 (qt5ct/qt6ct, Fusion), zathura, qutebrowser.
Papirus-Dark icons with yellow folders, Bibata Modern Amber cursor, JetBrains Mono Nerd Font, DSEG7 for numbers.

**Wallpaper** (`assets/wallpaper.png`, generated by [`bin/make-wallpaper.py`](bin/make-wallpaper.py), Pillow):
a monochrome amber SKALA terminal from a 1984 reactor control room - channel power map, unit parameters, trend,
alarm panel, event log. The CRT is physical: barrel distortion, scanlines, phosphor bloom, grain, burn-in of an
earlier screen, a 50 Hz hum band and a rounded tube mask. Static, so it costs no RAM or CPU.

## `07` &nbsp;Software

```
desktop   niri · waybar · fuzzel · mako · swaybg · swaylock · swayidle · nwg-drawer · wlogout · xwayland-satellite
shell     foot · zsh + starship · tmux · neovim (LSP: pylsp, ruff) · btop · fastfetch · yazi · lazygit
apps      qutebrowser · swayimg · mpv · termusic · zathura (PDF/EPUB/DjVu/CBZ) · zeal · glow · geany
data      duckdb · pgcli · sqlitebrowser · pass · cliphist
system    pipewire · NetworkManager · bluez + blueman · tlp · thermald · nftables · gnome-keyring · polkit-gnome
sharing   xdg-desktop-portal-gnome (ScreenCast for Niri)
```

## `08` &nbsp;For developers

```
amber/
├─ config/          niri, waybar, foot, mako, fuzzel, gtk, qt, nvim, ... (linked into ~/.config by link.sh)
├─ bin/             amber-osd, amber-idle, amber-battery-guard, Waybar modules, wallpaper generator
├─ zsh/zshrc        shell
├─ assets/          wallpaper
├─ docs/            banner, screenshots
├─ install-*.sh     installation in steps (sudo only where needed, each one asks first)
└─ CLAUDE.md        project context and working rules
```

CI (`.github/workflows/ci.yml`) runs `shellcheck` on every shell script, `ruff` on the Python files, and in an
Arch Linux container checks the configs with the real programs: `niri validate`, `foot --check-config`,
`fuzzel --check-config`, plus Waybar JSONC, TOML, YAML and INI parsing. Workflows are linted with actionlint and
zizmor, CodeQL scans Python and Actions, Dependabot keeps the pinned Actions up to date.

## `09` &nbsp;Status

| Stage | State |
|---|---|
| Arch, Wi-Fi, Niri, Waybar panel, apps, firewall, SSH | done |
| AMBER theme, battery guard, function keys, keyboard light | done |
| Sleep / wake, touchpad gestures, meeting test (camera, mic, screen sharing) | to test |
| Lab: Ansible inventory, backups (restic) | planned |

## `10` &nbsp;License

MIT, see [`LICENSE`](LICENSE).
