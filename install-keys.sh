#!/usr/bin/env bash
# AMBER-OS: klawisze funkcyjne: brakujace elementy systemowe.
# Uruchom jako zwykly uzytkownik: ~/amber/install-keys.sh
set -euo pipefail
ok() { printf '\033[32m[ OK ]\033[0m %s\n' "$*"; }
[[ $EUID -ne 0 ]] || { echo "Bez sudo."; exit 1; }

cat <<'TXT'
AMBER-OS: klawisze funkcyjne
  1. pacman: mpv-mpris (mpv odpowiada na F7/F8/F9 przez MPRIS; playerctl juz jest)
  2. /etc/systemd/logind.conf.d/20-amber-power.conf:
       HandlePowerKey=ignore            krotkie nacisniecie: Niri pokazuje menu zasilania (wlogout)
       HandlePowerKeyLongPress=poweroff przytrzymanie: wylaczenie (awaryjnie, takze bez Niri)
     Dzis krotkie nacisniecie przycisku zasilania od razu WYLACZA laptopa.
TXT
read -rp "Kontynuowac? [t/N] " a; [[ $a == [tTyY] ]] || { echo "Przerwano."; exit 0; }

sudo pacman -S --needed mpv-mpris
ok "mpv-mpris"

F=/etc/systemd/logind.conf.d/20-amber-power.conf
sudo mkdir -p /etc/systemd/logind.conf.d
printf '# AMBER-OS: przycisk zasilania obsluguje Niri (wlogout)\n[Login]\nHandlePowerKey=ignore\nHandlePowerKeyLongPress=poweroff\n' \
    | sudo tee "$F" >/dev/null
sudo systemctl kill -s HUP systemd-logind
ok "logind: $F (przeladowany bez restartu sesji)"
echo "Gotowe. Przetestuj: krotko przycisk zasilania -> menu wlogout (Esc zamyka)."
