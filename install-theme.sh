#!/usr/bin/env bash
# AMBER-OS: spojny wyglad: motyw GTK, ikony, kursor, Qt.
# Uruchom na MacBooku jako zwykly uzytkownik (NIE przez sudo): ~/amber/install-theme.sh
set -euo pipefail

STAMP="$(date +%Y%m%d-%H%M%S)"
LOG="$HOME/.cache/amber-theme-$STAMP.log"
mkdir -p "$HOME/.cache/aur"
exec > >(tee -a "$LOG") 2>&1

step() { printf '\n\033[1;33m==> %s\033[0m\n' "$*"; }
ok()   { printf '\033[32m[ OK ]\033[0m %s\n' "$*"; }
skip() { printf '\033[90m[POMIN]\033[0m %s\n' "$*"; }

[[ $EUID -ne 0 ]] || { echo "Uruchom jako zwykly uzytkownik, bez sudo."; exit 1; }

PKGS=(adw-gtk-theme papirus-icon-theme qt5ct qt6ct)

cat <<EOF
AMBER-OS: spojny wyglad
  1. pacman: adw-gtk-theme (GTK3 w stylu libadwaita, kolory z gtk.css), Papirus (ikony), qt5ct + qt6ct (Qt)
  2. AUR: bibata-cursor-theme-bin (kursor Bibata Modern Amber), papirus-folders (kolor folderow)
  3. foldery Papirus-Dark na zolto-bursztynowe (zmienia dowiazania w /usr/share/icons, hak pacmana je odtwarza)
  4. linki konfiguracji + gsettings/btop/mako
Log: $LOG
EOF
read -rp "Kontynuowac? [t/N] " a; [[ $a == [tTyY] ]] || { echo "Przerwano."; exit 0; }

step "1/4 Pakiety (pacman)"
sudo pacman -S --needed "${PKGS[@]}"
ok "pakiety zainstalowane"

step "2/4 AUR: kursor i papirus-folders"
build_aur() {
    local name=$1 dir="$HOME/.cache/aur/$1"
    if pacman -Q "$name" &>/dev/null; then skip "$name juz jest"; return; fi
    [[ -d $dir ]] || git clone --depth 1 "https://aur.archlinux.org/$name.git" "$dir"
    if [[ -d $dir/keys/pgp ]]; then
        gpg --import "$dir"/keys/pgp/*.asc 2>/dev/null || true   # klucz autora do sprawdzenia podpisu zrodel
    fi
    (cd "$dir" && makepkg -si --needed)
    ok "$name zainstalowany"
}
build_aur bibata-cursor-theme-bin
build_aur papirus-folders

step "3/4 Kolor folderow Papirus-Dark"
sudo papirus-folders -C yellow --theme Papirus-Dark
ok "foldery: yellow"

step "4/4 Linki i ustawienia uzytkownika"
"$HOME/amber/link.sh"
"$HOME/amber/bin/amber-theme-apply"
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

cat <<EOF

Gotowe. Zeby wszystko wczytalo nowy wyglad:
  Mod+Shift+E, potem na tty1: niri-session
  (kursor, motyw Qt, swaylock z tapeta, ikony w menu i Waybarze)

Log: $LOG
EOF
