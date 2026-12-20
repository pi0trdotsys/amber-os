#!/usr/bin/env bash
# AMBER-OS: instalacja programow, kamery FaceTime HD i przygotowanie do restartu Niri.
# Uruchom na MacBooku jako zwykly uzytkownik (NIE przez sudo): ./install-apps.sh
# sudo zapyta o haslo samo, tam gdzie trzeba. Pelny zapis przebiegu trafia do logu (sciezka na koncu).
set -euo pipefail

LOG="$HOME/.cache/amber-install-$(date +%Y%m%d-%H%M%S).log"
mkdir -p "$HOME/.cache/aur"
exec > >(tee -a "$LOG") 2>&1

step() { printf '\n\033[1;33m==> %s\033[0m\n' "$*"; }
ok()   { printf '\033[32m[ OK ]\033[0m %s\n' "$*"; }
warn() { printf '\033[31m[UWAGA]\033[0m %s\n' "$*"; }

if [[ $EUID -eq 0 ]]; then
    echo "Uruchom jako zwykly uzytkownik, bez sudo (makepkg nie dziala jako root)."
    exit 1
fi

PKGS=(
    # przegladarka, obrazy, wideo, muzyka, dokumenty, pliki
    qutebrowser python-adblock swayimg mpv termusic zathura zathura-pdf-mupdf yazi
    # udostepnianie ekranu (portal ScreenCast dla Niri), kamera: diagnostyka
    xdg-desktop-portal-gnome v4l-utils
    # bazy danych
    duckdb pgcli sqlitebrowser
    # schowek, dekodowanie sprzetowe wideo (Haswell HD 5000)
    cliphist libva-intel-driver
    # programowanie
    ripgrep fd fzf lazygit ruff python-lsp-server uv shellcheck jq geany
)

cat <<EOF
AMBER-OS: instalacja
  1. pacman: ${#PKGS[@]} pakietow z repozytorium extra (z zaleznosciami ok. 296, ok. 452 MiB)
  2. AUR: facetimehd-firmware + facetimehd-dkms (kamera), zaladowanie modulu facetimehd
  3. podsumowanie i instrukcja restartu Niri
Log: $LOG
EOF
read -rp "Kontynuowac? [t/N] " ans
[[ $ans == [tTyY] ]] || { echo "Przerwano."; exit 0; }

# --- 1. pakiety z repozytorium ----------------------------------------------------------
step "1/3 Instalacja pakietow (pacman)"
sudo pacman -S --needed "${PKGS[@]}"
ok "pakiety zainstalowane"

# --- 2. kamera FaceTime HD z AUR ---------------------------------------------------------
build_aur() {
    local name=$1 dir="$HOME/.cache/aur/$1"
    if pacman -Q "$name" &>/dev/null; then
        ok "$name juz zainstalowany ($(pacman -Q "$name"))"
        return
    fi
    if [[ ! -d $dir ]]; then
        git clone --depth 1 "https://aur.archlinux.org/$name.git" "$dir"
    fi
    (cd "$dir" && makepkg -si --needed)
    ok "$name zainstalowany"
}

step "2/3 Kamera FaceTime HD (AUR): firmware, sterownik, modul"
build_aur facetimehd-firmware
build_aur facetimehd-dkms

if grep -q '^facetimehd ' /proc/modules; then
    ok "modul facetimehd juz zaladowany"
else
    sudo modprobe facetimehd
    ok "modul facetimehd zaladowany"
fi
sleep 2
if compgen -G '/dev/video*' >/dev/null; then
    ok "kamera: $(printf '%s ' /dev/video*)"
else
    warn "brak /dev/video*; sprawdz: journalctl -k -b | grep -i facetime"
fi

# --- 3. podsumowanie -------------------------------------------------------------------
step "3/3 Podsumowanie"
for p in "${PKGS[@]}" facetimehd-firmware facetimehd-dkms; do
    pacman -Q "$p" &>/dev/null || warn "brak pakietu: $p"
done
ok "sprawdzenie pakietow zakonczone"

cat <<EOF

Gotowe. Teraz:
  1. Wyjdz z Niri: Mod+Shift+E
  2. Na tty1 uruchom: niri-session
     (wystartuja amber-idle, cliphist i portal udostepniania ekranu)
  3. Daj znac Claude: sprawdzi kamere, mikrofon, portal, RAM i ustawi domyslne programy.

Log calego przebiegu: $LOG
EOF
