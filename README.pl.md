<div align="center">

<img src="docs/banner.svg" width="100%" alt="">

# AMBER-OS

**Lekki, klikalny pulpit Arch Linuksa na MacBooka Air z 2014 roku, w stylu bursztynowego terminala ze sterowni z lat 80.**

[🇬🇧 English](README.md) · 🇵🇱 Polski

[![CI](https://github.com/pi0trdotsys/amber-os/actions/workflows/ci.yml/badge.svg)](https://github.com/pi0trdotsys/amber-os/actions/workflows/ci.yml)
![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?logo=archlinux&logoColor=white)
[![Licencja](https://img.shields.io/github/license/pi0trdotsys/amber-os)](LICENSE)

[Instalacja](#jak-zacząć) · [Skróty](#obsługa-pulpitu) · [Zgłoś problem](https://github.com/pi0trdotsys/amber-os/issues)

</div>

AMBER-OS robi ze starego laptopa z 4 GB RAM pełnoprawny komputer na co dzień: przeglądarka, kamera, mikrofon, udostępnianie ekranu, czytnik dokumentów i program do baz danych. To także terminalowe laboratorium do SSH, Gita, Pythona, Ansible i administracji serwerami.

To moje własne konfiguracje Arch Linuksa i menedżera okien [Niri](https://github.com/YaLTeR/niri), a nie gotowe dotfiles. Trzymają się dwóch zasad: niezawodność przed efektami i żadnego programu w tle bez powodu. Ciężka praca, na przykład Docker, działa na innych maszynach.

## Zrzuty ekranu

<p align="center">
  <img src="docs/screenshot-desktop.png" alt="Pulpit z tapetą-terminalem SKALA, panelem Waybar u góry i trzema powiadomieniami" width="100%"><br>
  <sub>Pulpit: terminal sterowni reaktora jako tapeta, Waybar jako panel urządzenia, powiadomienia w rogu</sub>
</p>

| Terminale | Menu zasilania |
|:---:|:---:|
| <img src="docs/screenshot-terminals.png" alt="Dwa terminale foot obok siebie, jeden z fastfetch, drugi z btop" width="100%"> | <img src="docs/screenshot-power-menu.png" alt="Pełnoekranowe menu zasilania z bursztynowymi ikonami" width="100%"> |
| foot, starship, fastfetch i btop w bursztynowym motywie | wlogout |

<p align="center">
  <img src="docs/waybar-left.png" alt="Lewa połowa panelu Waybar" width="100%"><br>
  <img src="docs/waybar-right.png" alt="Prawa połowa panelu Waybar" width="100%"><br>
  <sub>Panel w powiększeniu 2×: każdy kanał to dioda, etykieta i wartość w siedmiosegmentowym foncie</sub>
</p>

## Funkcje

- **Około 490 MiB RAM** na cały pulpit bez przeglądarki (zmierzone), więc 4 GB wystarcza do codziennej pracy.
- **Działa myszą.** Menu aplikacji, kanały panelu i menu zasilania można klikać, nie tylko wywoływać skrótami.
- **Panel jak w maszynie.** Zielona dioda to OK, bursztynowa zajęte, czerwona błąd, ciemna wyłączone.
- **Kontrolka prywatności.** Czerwona plakietka pojawia się, gdy coś nagrywa mikrofon albo udostępnia ekran.
- **Klawisze MacBooka.** Jasność, podświetlenie klawiatury, głośność i odtwarzanie działają i pokazują krótki komunikat na ekranie.
- **Ochrona baterii.** Komunikat przy 15%, krytyczny przy 8%, a przy 4% laptop się usypia.
- **Bezczynność, która nie zrywa SSH.** Bezczynny laptop usypia się tylko na baterii. Na zasilaczu pozostaje dostępny.
- **Jedna paleta wszędzie:** od ramek okien, przez terminal, programy GTK i Qt, po ekran blokady.
- **Ostrożny instalator.** Każdy skrypt wypisuje zmiany i najpierw pyta. Istniejące pliki zostają jako kopie.

## Jak zacząć

### Czego potrzebujesz

- MacBook Air 11″ z początku 2014 roku. Na innym komputerze zadziała większość konfiguracji, ale sterownik kamery, ustawienia jasności i podświetlenie klawiatury są dla tego modelu.
- Zainstalowany Arch Linux z dostępem do sieci i użytkownikiem, który może używać `sudo`.
- Programy pulpitu. **Skrypty instalacyjne ich nie dodają,** więc zainstaluj je wcześniej: niri, waybar, foot, mako, fuzzel, swaybg, swaylock, swayidle, nwg-drawer, wlogout (AUR), xwayland-satellite, zsh z zsh-autosuggestions i zsh-syntax-highlighting, starship, tmux, neovim, btop, fastfetch, thunar, brightnessctl, playerctl, wl-clipboard, pavucontrol, wdisplays, blueman, network-manager-applet, polkit-gnome, PipeWire z WirePlumberem, JetBrains Mono Nerd Font i font DSEG7 (`ttf-dseg` z AUR).

### Instalacja

Sklonuj repozytorium do `~/amber`. Tej ścieżki oczekują skrypty i konfiguracje.

```bash
git clone https://github.com/pi0trdotsys/amber-os.git ~/amber
cd ~/amber
./install-apps.sh    # aplikacje, portal udostępniania ekranu, kamera FaceTime HD (AUR)
./install-base.sh    # fonty, archiwa, czytnik dokumentów, hasła, zapora, SSH, konserwacja, Ansible
./install-theme.sh   # motyw GTK i Qt, ikony Papirus z bursztynowymi folderami, kursor Bibata Amber
./install-keys.sh    # klawisze odtwarzania dla mpv, przycisk zasilania otwiera menu
systemctl --user enable --now amber-battery-guard.timer   # ochrona baterii
niri-session         # start pulpitu z tty1
```

Skrypty uruchamiaj jako zwykły użytkownik, bez `sudo`. Każdy pyta `[t/N]`: `t` albo `y` oznacza zgodę. Pierwsze trzy zapisują też log w `~/.cache`.

`link.sh` linkuje konfiguracje do `~/.config`; `install-base.sh` i `install-theme.sh` uruchamiają go same. Istniejący plik trafia do `*.bak-DATA`, nic nie jest kasowane. Zanim `install-base.sh` zmieni plik systemowy, na przykład `/etc/fstab`, opisuje zmianę i zostawia kopię z końcówką `.bak-amber-DATA`.

> [!IMPORTANT]
> Jasność ekranu wymaga parametru jądra `acpi_backlight=native` w `/boot/loader/entries/arch.conf`.
> Bez niego sterownik grafiki pomija `intel_backlight`, a `acpi_video0` nie steruje panelem.

> [!NOTE]
> Część konfiguracji zawiera pełną ścieżkę `/home/piotr` (Niri, swaylock, wlogout, qt5ct i qt6ct), bo te
> programy nie rozwijają `~`. Przy innej nazwie użytkownika podmień ją: `grep -rn /home/piotr config`.

### Aktualizacja

Konfiguracje to linki do repozytorium, więc wystarczy pobrać zmiany. `link.sh` uruchom ponownie, żeby dodać linki do nowych plików.

```bash
cd ~/amber && git pull && ./link.sh
```

## Sprzęt

| Część | Model |
|---|---|
| Laptop | MacBook Air 11″ Early 2014 (`MacBookAir6,1`) |
| Procesor i grafika | Intel Core i5-4260U (Haswell), Intel HD 5000 |
| Pamięć | 4 GB, swap na zram |
| Wi-Fi | Broadcom BCM4360 (`broadcom-wl-dkms`) |
| Kamera | FaceTime HD (`facetimehd-dkms` z AUR) |
| System | Arch Linux, UEFI, systemd-boot, ext4, NetworkManager |

## Obsługa pulpitu

### Panel

| Kanał | Pokazuje | Kliknięcie |
|---|---|---|
| `APPS` | menu aplikacji | otwiera nwg-drawer |
| prywatność | czerwona plakietka, gdy mikrofon nagrywa albo ekran jest udostępniany | |
| `UPD` | liczba aktualizacji, sprawdzana co godzinę: 0 zielona, 1–49 bursztynowa, 50 i więcej czerwona | lewy: `pacman -Syu`, prawy: sprawdź teraz |
| `FW` `VPN` | załadowane reguły zapory, aktywne połączenie VPN | lewy: reguły zapory, prawy: edytor połączeń |
| `NET` | sygnał Wi-Fi | lewy: wybór sieci, prawy: edytor połączeń |
| Bluetooth | liczba połączonych urządzeń | menedżer Bluetooth |
| `VOL` | głośność | lewy: mikser, prawy: wycisz, kółko: zmiana |
| `LCD` | jasność ekranu | lewy: ustawienia ekranu, kółko: zmiana |
| `BAT` (`CHG` podczas ładowania) | bateria: ostrzeżenie przy 25%, stan krytyczny przy 10% | lewy: raport baterii, prawy: btop |
| `CPU` `RAM` `TMP` | obciążenie (bursztyn od 60%, czerwień od 90%), pamięć (70% i 90%), temperatura (czerwień od 85 °C) | btop |
| zegar, ⏻ | godzina w siedmiosegmentowym foncie, menu zasilania | data, wlogout |

Progi kolorów baterii, obciążenia i pamięci to `states` Waybara, więc nie wymagają dodatkowych skryptów.

### Klawisze funkcyjne

Z `Fn` górny rząd działa jako zwykłe F1–F12.

| Klawisz | Działanie |
|---|---|
| F1 / F2 | jasność ekranu ±5%, nigdy poniżej 2% |
| F3 / F4 | przegląd okien / menu aplikacji |
| F5 / F6 | podświetlenie klawiatury ±10% |
| F7 / F8 / F9 | poprzedni / odtwórz lub pauza / następny (mpv, termusic i inne odtwarzacze MPRIS) |
| F10 / F11 / F12 | wycisz / ciszej / głośniej |
| przycisk zasilania | menu zasilania; przytrzymanie wyłącza laptopa na siłę |

### Skróty

`Mod` to klawisz Cmd. `Mod+Shift+/` pokazuje pełną listę na ekranie.

| Skrót | Działanie |
|---|---|
| `Mod+Return` / `Mod+D` | terminal / uruchom program |
| `Mod+Q` / `Mod+O` | zamknij okno / przegląd okien |
| `Mod+F` / `Mod+V` | rozszerz kolumnę / okno pływające |
| `Mod+P` | skopiuj hasło z `pass` |
| `Mod+Ctrl+V` | historia schowka |
| `Mod+Shift+S` | zrzut zaznaczonego obszaru |
| `Mod+Alt+L` / `Mod+Shift+E` | zablokuj ekran / wyjdź z Niri |

### Bezczynność i bateria

- Po 5 minutach ekran się blokuje, a po 6 minutach gaśnie razem z podświetleniem klawiatury.
- Po 15 minutach laptop usypia, ale tylko na baterii. Na zasilaczu zostaje dostępny po SSH.
- Zamknięcie klapy usypia laptopa. `install-base.sh` pyta, czy wyłączyć to na zasilaczu.
- Przed każdym uśpieniem ekran jest blokowany.
- Ochrona baterii co minutę sprawdza poziom: komunikat przy 15%, krytyczny przy 8%, uśpienie przy 4%.

## Motyw

| Rola | Kolor |
|---|---|
| obudowa | `#090B0A` |
| panel | `#171A15` |
| bursztyn | `#FFB000` |
| światło | `#FFD36A` |
| dioda OK | `#527B35` |
| alarm | `#D64B32` |

Tę samą paletę mają ramki Niri, Waybar, foot (16 kolorów), starship, tmux, btop, lazygit, neovim, fuzzel, mako, swaylock, wlogout, nwg-drawer, GTK 3 i 4 (adw-gtk3 z nazwanymi kolorami), Qt 5 i 6 (qt5ct i qt6ct, Fusion), zathura i qutebrowser. Ikony to Papirus-Dark z żółtymi folderami, kursor to Bibata Modern Amber, tekst jest w JetBrains Mono Nerd Font, a liczby w DSEG7.

**Tapeta** ([`assets/wallpaper.png`](assets/wallpaper.png)) to bursztynowy terminal SKALA ze sterowni reaktora z 1984 roku: kartogram mocy kanałów, parametry bloku, trend, tablica sygnalizacji i dziennik zdarzeń. [`bin/make-wallpaper.py`](bin/make-wallpaper.py) rysuje ją w Pillow i dodaje to, co zrobiłby prawdziwy kineskop: beczkę, linie skanowania, poświatę luminoforu, ziarno, wypalony ślad poprzedniego ekranu, pasek przydźwięku 50 Hz i zaokrąglone rogi. To nieruchomy obraz, więc efekt CRT nie zajmuje pamięci ani procesora.

## Technologie

| Obszar | Programy |
|---|---|
| Pulpit | Niri (konfigurowane na wersji 26.04), Waybar, fuzzel, mako, swaybg, swaylock, swayidle, nwg-drawer, wlogout, xwayland-satellite |
| Terminal | foot, zsh, starship, tmux, neovim (pylsp i ruff), btop, fastfetch, yazi, lazygit |
| Aplikacje | qutebrowser, swayimg, mpv, termusic, zathura (PDF, EPUB, DjVu, CBZ), zeal, glow, geany, thunar |
| Dane i hasła | duckdb, pgcli, sqlitebrowser, pass, cliphist |
| System | PipeWire, NetworkManager, bluez i blueman, tlp, thermald, nftables, gnome-keyring, polkit-gnome |
| Udostępnianie ekranu | xdg-desktop-portal-gnome (ScreenCast dla Niri) |

## Dla deweloperów

```
amber/
├─ config/          niri, waybar, foot, mako, fuzzel, gtk, qt, nvim i inne (linkowane do ~/.config)
├─ bin/             klawisze funkcyjne, bezczynność, ochrona baterii, moduły Waybara, generator tapety
├─ zsh/zshrc        powłoka
├─ assets/          tapeta
├─ docs/            baner i zrzuty ekranu
├─ install-*.sh     instalacja krokami (sudo tylko tam, gdzie trzeba)
└─ link.sh          linkuje konfiguracje
```

[CI](.github/workflows/ci.yml) uruchamia `shellcheck` na wszystkich skryptach powłoki i `ruff` na plikach Pythona. W kontenerze Arch Linux sprawdza konfiguracje prawdziwymi programami (`niri validate`, `foot --check-config`, `fuzzel --check-config`) i parsuje pliki Waybara, starship, lazygit, GTK i Qt. Workflowy sprawdzają actionlint i zizmor, CodeQL skanuje Pythona i workflowy, OSV-Scanner i dependency review pilnują zależności, a aktualizuje je Dependabot.

```bash
pip install -r requirements-dev.txt
ruff check . && ruff format --check .
```

## Status projektu

To konfiguracja jednego laptopa, zrobiona na własny użytek. CI nie testuje sprzętu (jasność, klawisze, kamera, uśpienie); to sprawdzam ręcznie. Menu, powiadomienia i komunikaty skryptów są po polsku.

| Etap | Stan |
|---|---|
| Arch, Wi-Fi, Niri, panel, aplikacje, zapora, SSH | gotowe |
| Bursztynowy motyw, ochrona baterii, klawisze funkcyjne, podświetlenie klawiatury | gotowe |
| Uśpienie i wybudzanie, gesty touchpada, prawdziwe spotkanie (kamera, mikrofon, udostępnianie ekranu) | do sprawdzenia |
| Lab: inwentarz Ansible, kopie zapasowe w restic | w planach |

## Licencja

[MIT](LICENSE)
