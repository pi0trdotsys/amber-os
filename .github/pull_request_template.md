## Co i dlaczego

<!-- krótko: co zmienia PR i po co -->

## Przed scaleniem

- [ ] Kontrola (`Kontrola`) na tym PR jest **zielona**: shellcheck, ruff, `niri validate`, foot, fuzzel, parsery.
- [ ] Lokalnie: `niri validate`, a po zmianie Waybara pełny restart (`pkill -x waybar; niri msg action spawn -- waybar`).
- [ ] Zmiana dotyka klawiszy, jasności, uśpienia albo kamery? Sprawdzona na MacBooku albo opisana jako niesprawdzona.
- [ ] Zmiana wyglądu? Zrzut ekranu (`grim`) w opisie PR, paleta AMBER bez nowych kolorów.
- [ ] RAM pulpitu nadal w budżecie 500-900 MB (`free -h`), bez nowych demonów bez uzasadnienia.
