#!/usr/bin/env bash
# AMBER-OS: baza "pelnoprawnego komputera": fonty, archiwa, czytnik dokumentow i ksiazek technicznych,
# hasla i keyring, zapora, SSH, konserwacja, ansible i narzedzia sieciowe.
#
# Uruchom na MacBooku jako zwykly uzytkownik (NIE przez sudo): ~/amber/install-base.sh
# Kazda zmiana w /etc jest opisana przed wykonaniem; zmieniane pliki dostaja kopie *.bak-amber-DATA.
# Skrypt mozna uruchamiac wielokrotnie: pomija to, co juz zrobione.
set -euo pipefail

STAMP="$(date +%Y%m%d-%H%M%S)"
LOG="$HOME/.cache/amber-base-$STAMP.log"
mkdir -p "$HOME/.cache"
exec > >(tee -a "$LOG") 2>&1

step() { printf '\n\033[1;33m==> %s\033[0m\n' "$*"; }
ok()   { printf '\033[32m[ OK ]\033[0m %s\n' "$*"; }
skip() { printf '\033[90m[POMIN]\033[0m %s\n' "$*"; }
warn() { printf '\033[31m[UWAGA]\033[0m %s\n' "$*"; }
ask()  { local a; read -rp "$1 [t/N] " a; [[ $a == [tTyY] ]]; }
backup() { sudo cp -a "$1" "$1.bak-amber-$STAMP"; ok "kopia: $1.bak-amber-$STAMP"; }

if [[ $EUID -eq 0 ]]; then
    echo "Uruchom jako zwykly uzytkownik, bez sudo."
    exit 1
fi

PKGS=(
    # fonty stron WWW i emoji (dzis strony dostaja zastepczy Nimbus Sans, emoji to kwadraty)
    noto-fonts noto-fonts-emoji
    # archiwa: wiersz polecen + klikanie w Thunarze
    unzip 7zip unrar xarchiver thunar-archive-plugin
    # czytnik dokumentow i ksiazek technicznych:
    #   zathura juz czyta PDF/EPUB/XPS (mupdf); dochodza DjVu, CBZ/CBR, PostScript
    #   zeal: offline dokumentacja API (Python, Bash, Ansible, PostgreSQL... jako docsety)
    #   man-pages + tealdeer (tldr): podrecznik systemu i sciagi; glow: Markdown w terminalu
    zathura-djvu zathura-cb zathura-ps zeal man-pages tealdeer glow
    # hasla: pass (GPG) + magazyn sekretow dla aplikacji (hasla Wi-Fi, przegladarka)
    pass gnome-keyring
    # konserwacja: paccache (czyszczenie cache pacmana), kopie zapasowe
    pacman-contrib restic
    # laboratorium: ansible + narzedzia sieciowe
    ansible ansible-lint nmap mtr tcpdump iperf3 bind openbsd-netcat whois traceroute ethtool
)

cat <<EOF
AMBER-OS: baza pelnoprawnego komputera
  1. pacman: ${#PKGS[@]} pakietow (fonty, archiwa, czytnik dokumentow, hasla, konserwacja, ansible, siec)
  2. uslugi: zapora nftables, paccache.timer, fstrim.timer
  3. /boot: uprawnienia tylko dla roota (fstab: fmask/dmask 0077)
  4. SSH: klucz ed25519 tego laptopa, agent SSH; wylaczenie logowania haslem TYLKO jesli masz klucz w authorized_keys
  5. keyring: automatyczne odblokowanie przy logowaniu (PAM /etc/pam.d/login)
  6. klapa na zasilaczu: pytanie, czy ma nie usypiac
  7. linki konfiguracji (domyslne programy, pass w fuzzel, termusic w menu)
Log: $LOG
EOF
ask "Kontynuowac?" || { echo "Przerwano."; exit 0; }

# --- 1. pakiety ------------------------------------------------------------------------
step "1/7 Pakiety (pacman)"
sudo pacman -S --needed "${PKGS[@]}"
ok "pakiety zainstalowane"

# --- 2. uslugi -------------------------------------------------------------------------
step "2/7 Uslugi: zapora, czyszczenie cache, TRIM"
echo "Zapora: domyslny /etc/nftables.conf Archa (bez zmian): przychodzace blokowane poza SSH i ICMP,"
echo "wychodzace bez ograniczen. paccache.timer: co tydzien zostawia 3 ostatnie wersje pakietow."
echo "fstrim.timer: co tydzien TRIM na dysku SSD."
sudo systemctl enable --now nftables.service paccache.timer fstrim.timer
sudo nft list chain inet filter input >/dev/null && ok "zapora aktywna (sudo nft list ruleset)"

# --- 3. /boot ----------------------------------------------------------------------------
step "3/7 Uprawnienia /boot"
if grep -qE '^[^#].*[[:space:]]/boot[[:space:]].*fmask=0022,dmask=0022' /etc/fstab; then
    echo "Zmiana w /etc/fstab: fmask=0022,dmask=0022 -> 0077 dla /boot (random-seed i jadro tylko dla roota)."
    backup /etc/fstab
    sudo sed -i -E '/[[:space:]]\/boot[[:space:]]/ s/fmask=0022,dmask=0022/fmask=0077,dmask=0077/' /etc/fstab
    if sudo findmnt --verify --tab-file /etc/fstab >/dev/null; then
        sudo systemctl daemon-reload
        if sudo umount /boot && sudo mount /boot; then
            ok "/boot zamontowany na nowo: $(stat -c '%A' /boot)"
        else
            warn "ponowny montaz /boot nie wyszedl: przywracam fstab"
            sudo cp -a "/etc/fstab.bak-amber-$STAMP" /etc/fstab
            sudo systemctl daemon-reload
            sudo mount /boot || true
            exit 1
        fi
    else
        warn "findmnt --verify zglosil blad: przywracam fstab"
        sudo cp -a "/etc/fstab.bak-amber-$STAMP" /etc/fstab
        exit 1
    fi
else
    skip "/boot juz ma 0077 albo inny wpis w fstab (nic nie zmieniam)"
fi

# --- 4. SSH -----------------------------------------------------------------------------
step "4/7 SSH"
mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
if [[ ! -f $HOME/.ssh/id_ed25519 ]]; then
    echo "Klucz tego laptopa do logowania NA serwery (podaj haslo do klucza; puste = bez hasla):"
    ssh-keygen -t ed25519 -C "piotr@amber" -f "$HOME/.ssh/id_ed25519"
    ok "klucz: $HOME/.ssh/id_ed25519.pub"
else
    skip "klucz id_ed25519 juz istnieje"
fi
if [[ ! -f $HOME/.ssh/config ]]; then
    printf '# AMBER-OS: klient SSH\nHost *\n    AddKeysToAgent yes\n    ServerAliveInterval 30\n' > "$HOME/.ssh/config"
    chmod 600 "$HOME/.ssh/config"
    ok "$HOME/.ssh/config: AddKeysToAgent, ServerAliveInterval"
fi
systemctl --user enable --now ssh-agent.socket
ok "agent SSH (ssh-agent.socket) dziala; zsh ustawia SSH_AUTH_SOCK"

SSHD_CONF=/etc/ssh/sshd_config.d/10-amber.conf
if [[ -s $HOME/.ssh/authorized_keys ]] && grep -qE '^(ssh-|ecdsa-)' "$HOME/.ssh/authorized_keys"; then
    if [[ ! -f $SSHD_CONF ]]; then
        echo "W authorized_keys jest klucz. Zmiana: $SSHD_CONF -> logowanie tylko kluczem, bez roota."
        echo "Biezace sesje SSH zostaja; nowe logowania haslem przestana dzialac."
        if ask "Wylaczyc logowanie haslem do SSH?"; then
            printf '# AMBER-OS: tylko klucze\nPasswordAuthentication no\nKbdInteractiveAuthentication no\nPermitRootLogin no\n' \
                | sudo tee "$SSHD_CONF" >/dev/null
            if sudo sshd -t; then
                sudo systemctl reload sshd
                ok "sshd: tylko klucze"
            else
                warn "sshd -t zglosil blad: usuwam $SSHD_CONF"
                sudo rm -f "$SSHD_CONF"
            fi
        else
            skip "logowanie haslem zostaje"
        fi
    else
        skip "$SSHD_CONF juz istnieje"
    fi
else
    warn "Brak klucza w ~/.ssh/authorized_keys: logowania haslem NIE wylaczam (odcielbys sie od SSH)."
    echo "  Na komputerze, z ktorego sie laczysz: ssh-copy-id piotr@$(ip -4 -br addr show wlp3s0 | awk '{print $3}' | cut -d/ -f1)"
    echo "  Potem uruchom ten skrypt jeszcze raz."
fi

# --- 5. keyring --------------------------------------------------------------------------
step "5/7 gnome-keyring: odblokowanie przy logowaniu"
if grep -q pam_gnome_keyring /etc/pam.d/login; then
    skip "/etc/pam.d/login juz ma pam_gnome_keyring"
else
    echo "Zmiana w /etc/pam.d/login: dwie linie 'optional' (blad modulu nie blokuje logowania)."
    echo "Haslo logowania odblokuje magazyn sekretow (hasla Wi-Fi, przegladarka, aplikacje)."
    backup /etc/pam.d/login
    printf 'auth       optional     pam_gnome_keyring.so\nsession    optional     pam_gnome_keyring.so auto_start\n' \
        | sudo tee -a /etc/pam.d/login >/dev/null
    ok "pam_gnome_keyring dodany (zadziala od nastepnego logowania na tty1)"
fi

# --- 6. klapa -----------------------------------------------------------------------------
step "6/7 Zamkniecie klapy na zasilaczu"
LID_CONF=/etc/systemd/logind.conf.d/10-amber-lid.conf
if [[ -f $LID_CONF ]]; then
    skip "$LID_CONF juz istnieje"
else
    echo "Teraz zamkniecie klapy ZAWSZE usypia laptopa, rowniez na zasilaczu (zrywa sesje SSH)."
    echo "Opcja: na zasilaczu klapa nie usypia (ekran i tak gasnie po 6 min przez amber-idle);"
    echo "na baterii nadal usypia."
    if ask "Ustawic: klapa na zasilaczu nie usypia?"; then
        sudo mkdir -p /etc/systemd/logind.conf.d
        printf '# AMBER-OS\n[Login]\nHandleLidSwitchExternalPower=ignore\n' | sudo tee "$LID_CONF" >/dev/null
        sudo systemctl kill -s HUP systemd-logind
        ok "logind: klapa na zasilaczu ignorowana"
    else
        skip "domyslne zachowanie klapy zostaje"
    fi
fi

# --- 7. linki --------------------------------------------------------------------------
step "7/7 Linki konfiguracji z ~/amber"
"$HOME/amber/link.sh"
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
ok "domyslne programy: $(xdg-mime query default application/pdf), $(xdg-mime query default image/png), $(xdg-mime query default video/mp4)"
if tldr --update >/dev/null 2>&1; then ok "tldr: sciagi pobrane"; else warn "tldr --update nie wyszlo (brak sieci?)"; fi

cat <<EOF

Gotowe. Dalej, recznie (raz):
  1. Restart Niri: Mod+Shift+E, wyloguj sie z tty1 i zaloguj ponownie (PAM keyring), potem: niri-session
  2. Hasla (pass):  gpg --full-generate-key   ->   pass init <ID klucza>   ->   Mod+P wybiera haslo
  3. Dokumentacja offline: zeal -> Tools -> Docsets (np. Python 3, Bash, Ansible, PostgreSQL)
  4. Kopia zapasowa (restic): powiedz Claude, dokad (dysk USB, serwer SFTP, chmura S3)

Log calego przebiegu: $LOG
EOF
