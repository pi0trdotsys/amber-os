# AMBER-OS: kontekst projektu

Pracujesz na MacBooku Air 11" Early 2014 (MacBookAir6,1 wg DMI, i5-4260U Haswell, 4 GB RAM, Intel HD 5000, Broadcom BCM4360 Wi-Fi).
Podswietlenie: wymaga acpi_backlight=native w /boot/loader/entries/arch.conf (dodane 2026-12-20) -> intel_backlight, dziala.
System: czysty Arch Linux, juz zainstalowany (UEFI, ext4, systemd-boot, NetworkManager, zram, broadcom-wl-dkms).
Uzytkownik: piotr, hostname: amber, brak LUKS. Jezyk rozmowy: polski.

## Cel
Lekkie terminalowe laboratorium: SSH, Git, Python, Ansible, skrypty, monitoring, administracja serwerami.
Docker i ciezkie kontenery uruchamiamy na innych maszynach, nie tutaj.
Zmiana zalozen (2026-12-20): ma to byc KLIKALNY desktop, nie tylko tiling z klawiatury.
Waybar z klikalnymi modulami (Wi-Fi, dzwiek, jasnosc, bateria), menu aplikacji (nwg-drawer), menu zasilania (wlogout), CSD wlaczone.
Wlasne srodowisko, nie gotowe dotfiles. Archcraft jest na innym laptopie (Sony VAIO Pro 13).

## Estetyka: AMBER-OS (retro, bursztynowy terminal lat 80.)
Palety:
- obudowa #090B0A, panel #171A15, bursztyn #FFB000, swiatlo #FFD36A
- dioda OK #527B35, alarm #D64B32
Elementy: Niri (scrollable tiling, bez zbednych animacji), Waybar jak urzadzenie przemyslowe,
zegar i wartosci w foncie DSEG7 (siedmiosegmentowy), diody LED (zielona OK, bursztynowa BUSY, czerwona ERROR),
cienkie bursztynowe obramowania okien, krotkie komunikaty diagnostyczne w powiadomieniach (mako).
Efekt CRT tylko na tapecie (swaybg), nie na calym interfejsie.

## Stos
niri, foot, waybar, fuzzel, mako, swaybg, swaylock, swayidle, zsh + starship, tmux, neovim, btop,
fastfetch, thunar (+ thunar-volman, gvfs, udisks2), JetBrains Mono Nerd Font, brightnessctl, grim, slurp, wl-clipboard,
xwayland-satellite, pavucontrol, bluez + blueman, network-manager-applet, nwg-drawer, nwg-look, wdisplays,
wlogout (AUR, budowany makepkg w ~/.cache/aur), polkit-gnome, tlp, thermald.
Aplikacje (niszowe, lekkie): qutebrowser, swayimg, mpv, termusic, zathura (PDF/EPUB/DjVu/CBZ), yazi, zeal, glow,
duckdb/pgcli/sqlitebrowser, geany + neovim (LSP pylsp/ruff), cliphist, pass. Kamera: facetimehd-dkms (AUR).
Udostepnianie ekranu: xdg-desktop-portal-gnome (ScreenCast dla Niri). Bezczynnosc: bin/amber-idle (swayidle).
Instalacja: ./install-apps.sh (aplikacje, kamera), ./install-base.sh (fonty, archiwa, czytnik, hasla, zapora, SSH, konserwacja, ansible).
Konfiguracje w repo: config/{niri,foot,waybar,wlogout,mpv,nvim,zathura,qutebrowser,xdg-desktop-portal,applications}, config/mimeapps.list,
zsh/zshrc, bin/; linki tworzy ./link.sh.
Konfiguracja Niri: ~/.config/niri/config.kdl (KDL, auto-reload).

## Stan realizacji
1. Arch zainstalowany: GOTOWE
2. Wi-Fi Broadcom: dziala (SSH po Wi-Fi potwierdzony)
3. Niri + foot + mako + zsh/starship (podstawy): pakiety zainstalowane 2026-12-20 (niri 26.04, foot, mako, fuzzel, swaybg/lock/idle, pipewire, zsh+starship, JetBrains Mono Nerd), powloka = zsh. Konfiguracje w repo (config/niri, config/foot, zsh/zshrc), linkowane przez ./link.sh. GOTOWE: Niri dziala z Waybarem, apletami, polkit, mako; pulpit ok. 460 MiB RAM.
4. Testy sprzetu: jasnosc OK (intel_backlight); kamera /dev/video0 OK (obraz nietestowany); DO ZROBIENIA: uspienie/wybudzanie, touchpad/gesty, skalowanie na 11"
5. Motyw AMBER: foot (palette), starship, DSEG7 (AUR: ttf-dseg), tapeta
6. Waybar: zegar 7-seg, diody LED, CPU/RAM/temp/siec: GOTOWE. Tapeta: terminal SKALA z CRT (bin/make-wallpaper.py): GOTOWE
7. Lab tools: openssh, git, python, ansible, tmux, btop, narzedzia sieciowe, monitoring

## Zasady pracy
- Budzet RAM: caly pulpit bez przegladarki ma miescic sie w ok. 500-900 MB. Nie dodawaj demonow bez uzasadnienia.
- Niezawodnosc przed efektami. Jesli Niri sprawia problemy ze sterownikami lub wybudzaniem, planem awaryjnym jest i3 (X11).
- Przed kazda zmiana systemowa (pacman, /etc, bootloader) powiedz co zrobisz i po co. Nie kasuj danych bez pytania.
- Konfiguracje trzymaj w ~/.config i w repo ~/amber (git), zeby dalo sie je odtworzyc.
- Gdy cos sie nie udaje, pokaz pelny komunikat bledu i diagnoze, nie zgaduj.
- Zacznij od zbadania stanu: nmcli, lspci -nnk, brightnessctl, journalctl -b -p warning, czy niri jest zainstalowany.
