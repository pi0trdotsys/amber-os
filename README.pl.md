<p align="center">
  <img src="docs/banner.svg" alt="AMBER-OS" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platforma-MacBook_Air_11″_2014-FFB000?style=flat-square&labelColor=111111" alt="platforma">
  <img src="https://img.shields.io/badge/Arch_Linux-rolling-FFD36A?style=flat-square&labelColor=111111&logo=archlinux&logoColor=FFD36A" alt="Arch Linux">
  <img src="https://img.shields.io/badge/niri-26.04-FFB000?style=flat-square&labelColor=111111" alt="niri">
  <img src="https://img.shields.io/badge/RAM_pulpitu-~490_MiB-527B35?style=flat-square&labelColor=111111" alt="RAM">
  <img src="https://img.shields.io/badge/licencja-MIT-A1A1A1?style=flat-square&labelColor=111111" alt="licencja">
</p>

<p align="center">
  <code>ARCH LINUX + NIRI ──────▸ PANEL STEROWNI 1984</code><br>
  <sub>Lekki, klikalny pulpit na MacBooka Air 11″ z 2014 roku (4 GB RAM) w stylu bursztynowego terminala z przemysłowej sterowni. Własne konfiguracje, bez gotowych dotfiles.</sub>
</p>

<p align="center"><sub>Polski &nbsp;·&nbsp; <a href="README.md">English</a></sub></p>

<br>

## `01` &nbsp;Co to jest

Terminalowe laboratorium do SSH, Gita, Pythona, Ansible i administracji serwerami, które jest też pełnoprawnym
komputerem na co dzień: przeglądarka, kamera, mikrofon, udostępnianie ekranu na spotkaniach, czytnik dokumentów
i program do baz danych. Ciężka praca (Docker, kontenery) działa na innych maszynach, nie tutaj.

```
wygląd    bursztynowy monochrom, diody LED stanu, odczyty siedmiosegmentowe, cienkie bursztynowe ramki okien
budżet    cały pulpit bez przeglądarki: 500-900 MB RAM, zmierzone ok. 490 MiB
zasada    niezawodność przed efektami; żadnego demona bez powodu; CRT tylko na tapecie
```

## `02` &nbsp;Wygląd

<p align="center">
  <img src="docs/screenshot-desktop.png" alt="Pulpit: tapeta SKALA, panel Waybar, powiadomienia mako" width="100%">
</p>
<p align="center"><sub>pulpit: tapeta-terminal SKALA z efektem CRT, Waybar jako panel urządzenia, powiadomienia mako (OK · OSD · krytyczne)</sub></p>

<p align="center">
  <img src="docs/screenshot-terminals.png" alt="foot z fastfetch i btop" width="49%">
  <img src="docs/screenshot-power-menu.png" alt="menu zasilania wlogout" width="49%">
</p>
<p align="center"><sub>foot + starship + fastfetch, btop w motywie amber &nbsp;·&nbsp; menu zasilania (wlogout)</sub></p>

<p align="center">
  <img src="docs/waybar-left.png" alt="Waybar, lewa połowa" width="100%"><br>
  <img src="docs/waybar-right.png" alt="Waybar, prawa połowa" width="100%">
</p>
<p align="center"><sub>Waybar w powiększeniu 2×: każdy kanał to <code>[LED] ETYKIETA wartość</code>, wartości w siedmiosegmentowym foncie DSEG7</sub></p>

## `03` &nbsp;Sprzęt

| | |
|---|---|
| Model | MacBook Air 11″ Early 2014 (`MacBookAir6,1`) |
| CPU / GPU | Intel Core i5-4260U (Haswell) / Intel HD 5000 |
| RAM | 4 GB, swap na zram |
| Wi-Fi | Broadcom BCM4360 (`broadcom-wl-dkms`) |
| Kamera | FaceTime HD (`facetimehd-dkms` z AUR) |
| System | Arch Linux, UEFI, systemd-boot, ext4, NetworkManager |

> [!IMPORTANT]
> Jasność ekranu wymaga parametru jądra `acpi_backlight=native` (w `/boot/loader/entries/arch.conf`).
> Bez niego i915 pomija `intel_backlight`, a `acpi_video0` nie steruje panelem.

## `04` &nbsp;Instalacja

```bash
git clone https://github.com/pi0trdotsys/amber-os.git ~/amber
cd ~/amber
./install-apps.sh    # aplikacje, portal udostępniania ekranu, kamera FaceTime HD (AUR)
./install-base.sh    # fonty, archiwa, czytnik dokumentów, pass + keyring, zapora, SSH, konserwacja, ansible
./install-theme.sh   # motyw GTK/Qt, ikony Papirus z bursztynowymi folderami, kursor Bibata Amber
./install-keys.sh    # mpv-mpris, przycisk zasilania -> menu zasilania
niri-session         # z tty1
```

Każdy skrypt najpierw mówi, co zmieni, i pyta o zgodę, a przebieg zapisuje do logu w `~/.cache`.
`link.sh` linkuje konfiguracje do `~/.config`; istniejący plik przenosi do `*.bak-DATA`, niczego nie kasuje.

> [!NOTE]
> Kilka konfiguracji zawiera bezwzględną ścieżkę `/home/piotr` (autostart i skróty Niri, swaylock, wlogout,
> qt5ct/qt6ct), bo te programy nie rozwijają `~`. Przy innej nazwie użytkownika trzeba ją podmienić.

## `05` &nbsp;Pulpit

**Waybar jako panel urządzenia.** Dioda: zielona = OK, bursztynowa = BUSY, czerwona = ERROR, ciemna = wyłączone.
Progi to `states` Waybara, więc nie potrzebują dodatkowych skryptów ani demonów.

| Kanał | Pokazuje | Kliknięcie |
|---|---|---|
| `APPS` | menu aplikacji | nwg-drawer |
| prywatność | czerwona plakietka, gdy mikrofon nagrywa albo ekran jest udostępniany | |
| `UPD` | liczba aktualizacji (`checkupdates`, co godzinę): 0 zielona, 1-49 bursztynowa, 50+ czerwona | lewy: `pacman -Syu`, prawy: sprawdź teraz |
| `FW` `VPN` | reguły nftables załadowane · aktywny VPN NetworkManagera | lewy: reguły, prawy: połączenia VPN |
| `NET` | sygnał Wi-Fi | lewy: `nmtui`, prawy: edytor połączeń |
| `VOL` `LCD` | głośność · jasność ekranu | pavucontrol · wdisplays, kółko zmienia wartość |
| `CHG` | bateria, ostrzeżenie 25%, krytyczny 10% | lewy: raport baterii, prawy: btop |
| `CPU` `RAM` `TMP` | obciążenie 60/90%, pamięć 70/90%, coretemp 85 °C | |
| zegar · ⏻ | zegar DSEG7 · menu zasilania | wlogout |

**Klawisze funkcyjne** (`bin/amber-osd`, krótki pasek OSD w mako; z `Fn` działają jako zwykłe F1-F12):

| Klawisz | Akcja |
|---|---|
| F1 / F2 | jasność ekranu ±5%, nigdy poniżej 2% |
| F3 / F4 | przegląd okien Niri · menu aplikacji |
| F5 / F6 | podświetlenie klawiatury ±10% |
| F7 / F8 / F9 | poprzedni / odtwórz-pauza / następny (MPRIS: mpv, termusic) |
| F10 / F11 / F12 | wycisz / ciszej / głośniej |
| przycisk zasilania | menu zasilania; przytrzymanie = twarde wyłączenie |

**Bezczynność i bateria.** `bin/amber-idle` (swayidle): blokada po 5 min, wygaszenie ekranu i podświetlenia
klawiatury po 6 min, uśpienie po 15 min tylko na baterii (na zasilaczu laptop zostaje dostępny po SSH).
`amber-battery-guard.timer` co minutę sprawdza baterię: komunikat przy 15%, krytyczny przy 8%, uśpienie przy 4%.

## `06` &nbsp;Motyw

| Rola | Kolor |
|---|---|
| obudowa | `#090B0A` |
| panel | `#171A15` |
| bursztyn | `#FFB000` |
| światło | `#FFD36A` |
| dioda OK | `#527B35` |
| alarm | `#D64B32` |

Jedna paleta wszędzie: ramki Niri, Waybar, foot (16 kolorów), starship, tmux, btop, lazygit, neovim, fuzzel, mako,
swaylock, wlogout, nwg-drawer, GTK 3/4 (adw-gtk3 + nazwane kolory), Qt 5/6 (qt5ct/qt6ct, Fusion), zathura, qutebrowser.
Ikony Papirus-Dark z żółtymi folderami, kursor Bibata Modern Amber, JetBrains Mono Nerd Font, DSEG7 dla liczb.

**Tapeta** (`assets/wallpaper.png`, generator [`bin/make-wallpaper.py`](bin/make-wallpaper.py), Pillow):
monochromatyczny bursztynowy terminal SKALA ze sterowni reaktora z 1984 roku - kartogram mocy kanałów, parametry
bloku, trend, tablica sygnalizacji, dziennik zdarzeń. CRT jest fizyczny: beczka, linie skanowania, poświata
luminoforu, ziarno, wypalony ślad poprzedniego ekranu, pasek przydźwięku 50 Hz i zaokrąglona maska kineskopu.
Statyczna, więc nie kosztuje RAM ani CPU.

## `07` &nbsp;Oprogramowanie

```
pulpit       niri · waybar · fuzzel · mako · swaybg · swaylock · swayidle · nwg-drawer · wlogout · xwayland-satellite
powłoka      foot · zsh + starship · tmux · neovim (LSP: pylsp, ruff) · btop · fastfetch · yazi · lazygit
aplikacje    qutebrowser · swayimg · mpv · termusic · zathura (PDF/EPUB/DjVu/CBZ) · zeal · glow · geany
dane         duckdb · pgcli · sqlitebrowser · pass · cliphist
system       pipewire · NetworkManager · bluez + blueman · tlp · thermald · nftables · gnome-keyring · polkit-gnome
spotkania    xdg-desktop-portal-gnome (ScreenCast dla Niri)
```

## `08` &nbsp;Dla programistów

```
amber/
├─ config/          niri, waybar, foot, mako, fuzzel, gtk, qt, nvim, ... (link.sh linkuje do ~/.config)
├─ bin/             amber-osd, amber-idle, amber-battery-guard, moduły Waybara, generator tapety
├─ zsh/zshrc        powłoka
├─ assets/          tapeta
├─ docs/            baner, zrzuty ekranu
├─ install-*.sh     instalacja krokami (sudo tylko tam, gdzie trzeba; każdy pyta przed startem)
└─ CLAUDE.md        kontekst projektu i zasady pracy
```

CI (`.github/workflows/ci.yml`) uruchamia `shellcheck` na wszystkich skryptach powłoki i `ruff` na plikach Pythona,
a w kontenerze Arch Linux sprawdza konfiguracje prawdziwymi programami: `niri validate`, `foot --check-config`,
`fuzzel --check-config` oraz parsowanie JSONC Waybara, TOML, YAML i INI. Workflowy sprawdzają actionlint i zizmor,
CodeQL skanuje Pythona i Actions, Dependabot aktualizuje przypięte Actions.

## `09` &nbsp;Stan

| Etap | Stan |
|---|---|
| Arch, Wi-Fi, Niri, panel Waybar, aplikacje, zapora, SSH | gotowe |
| Motyw AMBER, ochrona baterii, klawisze funkcyjne, podświetlenie klawiatury | gotowe |
| Uśpienie / wybudzanie, gesty touchpada, test spotkania (kamera, mikrofon, ekran) | do sprawdzenia |
| Lab: inwentarz Ansible, kopie zapasowe (restic) | w planach |

## `10` &nbsp;Licencja

MIT, zobacz [`LICENSE`](LICENSE).
