#!/usr/bin/env bash
# AMBER-OS: tworzy dowiazania z ~/.config i ~ do repo ~/amber.
# Istniejace pliki (nie-dowiazania) przenosi do *.bak-DATA, niczego nie kasuje.
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"

link() {
    local src="$REPO/$1" dst="$2"
    mkdir -p "$(dirname "$dst")"
    if [[ -L "$dst" ]]; then
        rm "$dst"
    elif [[ -e "$dst" ]]; then
        mv "$dst" "$dst.bak-$STAMP"
        echo "kopia: $dst.bak-$STAMP"
    fi
    ln -s "$src" "$dst"
    echo "link:  $dst -> $src"
}

link config/niri  "$HOME/.config/niri"
link config/foot  "$HOME/.config/foot"
link config/waybar  "$HOME/.config/waybar"
link config/wlogout "$HOME/.config/wlogout"
link config/mpv     "$HOME/.config/mpv"
link config/nvim    "$HOME/.config/nvim"
link config/zathura "$HOME/.config/zathura"
link config/qutebrowser/config.py "$HOME/.config/qutebrowser/config.py"
link config/xdg-desktop-portal/niri-portals.conf "$HOME/.config/xdg-desktop-portal/niri-portals.conf"
link config/mimeapps.list "$HOME/.config/mimeapps.list"
link config/applications/amber-termusic.desktop "$HOME/.local/share/applications/amber-termusic.desktop"
link zsh/zshrc    "$HOME/.zshrc"
