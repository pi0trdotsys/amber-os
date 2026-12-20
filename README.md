# AMBER-OS

Lekkie, klikalne laboratorium terminalowe na MacBooku Air 11" (MacBookAir6,1, Early 2014, 4 GB RAM)
z Arch Linuxem i Niri. Wyglad: bursztynowy panel retro-urzadzenia przemyslowego z lat 80.

## Stan

| Etap | Co | Stan |
|---|---|---|
| 1 | Arch Linux (UEFI, systemd-boot, ext4, zram) | gotowe |
| 2 | Wi-Fi Broadcom BCM4360 (`broadcom-wl-dkms`) | gotowe |
| 3 | Niri + foot + mako + zsh/starship, klikalny Waybar, aplety, wlogout | gotowe |
| 4 | Testy sprzetu | jasnosc OK; uspienie/wybudzanie, gesty: do zrobienia |
| 5 | Motyw AMBER: DSEG7, tapeta-terminal, neovim | czesciowo (paleta foot, starship: do zrobienia) |
| 6 | Waybar jako panel: zegar 7-seg, diody LED, CPU/RAM/temp/siec | gotowe |
| 7 | Narzedzia labu: ansible, narzedzia sieciowe, monitoring | czesciowo (tmux, neovim, btop) |

Zuzycie RAM (2026-12-20, Niri + Waybar + aplety + 1 okno foot, bez przegladarki): ok. 460 MiB.

## Paleta

| Rola | Kolor |
|---|---|
| obudowa | `#090B0A` |
| panel | `#171A15` |
| bursztyn | `#FFB000` |
| swiatlo | `#FFD36A` |
| dioda OK | `#527B35` |
| alarm | `#D64B32` |

## Widgety przemyslowe (plan, etapy 5-6)

Waybar 7-seg i tapeta-terminal: gotowe (2026-12-20).

**Waybar jako panel urzadzenia** (`config/waybar/`)
Konfiguracja napisana (2026-12-20), wymaga fontu `ttf-dseg` z AUR.
- zegar w foncie DSEG7 Classic (siedmiosegmentowy) w "wpuszczonym okienku" panelu,
- kanaly `[LED] ETYKIETA wartosc`: NET, VOL, LCD, BAT, CPU, RAM, TMP; wartosci na 7-seg,
  ze stala szerokoscia (pusta cyfra DSEG `!`), wiec pasek nie "skacze",
- diody LED: zielona = OK, bursztynowa = BUSY, czerwona = ERROR, ciemna = wylaczone;
  progi przez `states` / `format-<stan>` Waybara (CPU 60/90%, RAM 70/90%, BAT 25/10%, TMP 85°C),
  bez skryptow i dodatkowych demonow,
- "zgaszone" segmenty `88:88` pod cyframi: nie da sie w jednym polu tekstowym Waybara (wymaga nakladania warstw), pominiete.

**Ekran glowny / tapeta** (`assets/wallpaper.png`, generator `bin/make-wallpaper.py`, python-pillow)
- monochromatyczny bursztynowy terminal SKALA z BSCHU-4 (1984): ekran tekstowy na siatce znakow,
  czcionka bez antyaliasingu, etykiety po rosyjsku,
- kartogram mocy kanalow RBMK (cyfry 0-9, `+` prety SUZ, inwersja = odchylenie), tabela parametrow bloku,
  trend mocy, tablica sygnalizacji (AZ-5 zgaszone), dziennik zdarzen, linia polecen z kursorem,
- CRT fizycznie: beczka (mesh transform), linie skanowania, plamka i poswiata luminoforu, ziarno,
  wypalony slad poprzedniego ekranu, pasek przydzwieku 50 Hz, zaokraglona maska kineskopu,
- statyczna: nie kosztuje RAM ani CPU. Poprzednia wersja: `*-v1`.

**Powiadomienia** (mako): krotkie komunikaty diagnostyczne w stylu `BAT0 51% Charging | zdrowie 85%`.

## Uklad repo

```
config/niri/config.kdl     Niri: uklad pl, touchpad, ramki, autostart, skroty
config/foot/foot.ini       terminal
config/waybar/             pasek: klikalne Wi-Fi, BT, dzwiek, jasnosc, bateria, menu, zasilanie
config/wlogout/            menu zasilania
zsh/zshrc                  powloka + starship
config/nvim/init.lua       neovim bez wtyczek: paleta AMBER, LSP pylsp + ruff
config/mpv/mpv.conf        hwdec=auto
assets/wallpaper.png       tapeta (bin/make-wallpaper.py)
bin/amber-battery          raport baterii -> mako
link.sh                    linki z ~/.config i ~ do repo (istniejace pliki -> *.bak)
CLAUDE.md                  kontekst i zasady pracy
```

## Instalacja w dwoch krokach

```bash
./install-apps.sh   # aplikacje, portal udostepniania ekranu, kamera FaceTime HD (AUR)
./install-base.sh   # fonty, archiwa, czytnik dokumentow, pass/keyring, zapora, SSH, konserwacja, ansible
```

## Odtworzenie (podstawy)

```bash
sudo pacman -S --needed niri xwayland-satellite foot foot-terminfo mako libnotify fuzzel \
  swaybg swaylock swayidle xdg-desktop-portal-gtk polkit-gnome pipewire pipewire-pulse wireplumber \
  brightnessctl grim slurp wl-clipboard zsh zsh-completions zsh-autosuggestions zsh-syntax-highlighting \
  starship ttf-jetbrains-mono-nerd thunar thunar-volman gvfs udisks2 pavucontrol bluez bluez-utils \
  blueman network-manager-applet waybar nwg-drawer wdisplays nwg-look tlp thermald tmux neovim btop fastfetch
sudo systemctl enable --now bluetooth.service tlp.service thermald.service
# wlogout z AUR: git clone https://aur.archlinux.org/wlogout.git && cd wlogout && makepkg -sri
chsh -s /usr/bin/zsh
./link.sh
niri-session      # z tty1
```

Specyfika tego MacBooka: jasnosc wymaga parametru jadra `acpi_backlight=native`
(w `/boot/loader/entries/arch.conf`); bez niego i915 pomija `intel_backlight`,
a `acpi_video0` nie steruje panelem.

## Skroty (Mod = Cmd)

| Skrot | Akcja |
|---|---|
| `Mod+Enter` | terminal (foot) |
| `Mod+D` | uruchamianie (fuzzel) |
| `Mod+Q` | zamknij okno |
| `Mod+Alt+L` | blokada |
| `Mod+Shift+S` | zrzut ekranu do `~/zrzuty` |
| `Mod+Shift+/` | lista wszystkich skrotow |
| `Mod+Shift+E` | wyjscie z Niri |
