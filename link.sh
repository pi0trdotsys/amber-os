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
link config/applications/sqlitebrowser.desktop "$HOME/.local/share/applications/sqlitebrowser.desktop"
link config/gtk-3.0       "$HOME/.config/gtk-3.0"
link config/gtk-4.0       "$HOME/.config/gtk-4.0"
link config/fuzzel        "$HOME/.config/fuzzel"
link config/mako          "$HOME/.config/mako"
link config/swaylock      "$HOME/.config/swaylock"
link config/nwg-drawer/drawer.css "$HOME/.config/nwg-drawer/drawer.css"
link config/starship.toml "$HOME/.config/starship.toml"
link config/qt5ct         "$HOME/.config/qt5ct"
link config/qt6ct         "$HOME/.config/qt6ct"
link config/btop/themes   "$HOME/.config/btop/themes"
link config/tmux          "$HOME/.config/tmux"
link config/lazygit       "$HOME/.config/lazygit"
link config/systemd/user/amber-battery-guard.service "$HOME/.config/systemd/user/amber-battery-guard.service"
link config/systemd/user/amber-battery-guard.timer   "$HOME/.config/systemd/user/amber-battery-guard.timer"
link config/applications/amber-termusic.desktop "$HOME/.local/share/applications/amber-termusic.desktop"
link zsh/zshrc    "$HOME/.zshrc"
