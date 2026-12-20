# AMBER-OS: qutebrowser. Zrodlo: ~/amber/config/qutebrowser/config.py
# (linkowany jest tylko ten plik; zakladki, historia i autoconfig zostaja poza repo)
# pylint: disable=undefined-variable
config.load_autoconfig(False)

# --- prywatnosc i spotkania -------------------------------------------------------------
c.content.blocking.method = "both"            # adblock (python-adblock) + listy hostow
c.content.desktop_capture = "ask"             # udostepnianie ekranu (portal ScreenCast)
c.content.media.audio_capture = "ask"         # mikrofon
c.content.media.video_capture = "ask"         # kamera
c.content.media.audio_video_capture = "ask"
c.content.notifications.enabled = "ask"
c.qt.args = ["enable-features=WebRTCPipeWireCapturer"]

# --- wyglad -----------------------------------------------------------------------------
c.colors.webpage.preferred_color_scheme = "dark"
c.fonts.default_family = "JetBrainsMono Nerd Font"
c.fonts.default_size = "10pt"
c.tabs.padding = {"top": 3, "bottom": 3, "left": 6, "right": 6}
c.tabs.indicator.width = 0
c.statusbar.padding = {"top": 3, "bottom": 3, "left": 4, "right": 4}

BG, PANEL, AMBER, LIGHT = "#090B0A", "#171A15", "#FFB000", "#FFD36A"
DIM, OK, ALARM = "#8A6A20", "#527B35", "#D64B32"

c.colors.statusbar.normal.bg = BG
c.colors.statusbar.normal.fg = AMBER
c.colors.statusbar.insert.bg = OK
c.colors.statusbar.insert.fg = BG
c.colors.statusbar.command.bg = PANEL
c.colors.statusbar.command.fg = LIGHT
c.colors.statusbar.passthrough.bg = DIM
c.colors.statusbar.passthrough.fg = BG
c.colors.statusbar.url.fg = AMBER
c.colors.statusbar.url.success.http.fg = LIGHT
c.colors.statusbar.url.success.https.fg = OK
c.colors.statusbar.url.error.fg = ALARM
c.colors.statusbar.url.warn.fg = LIGHT
c.colors.statusbar.url.hover.fg = LIGHT
c.colors.statusbar.progress.bg = AMBER

c.colors.tabs.bar.bg = BG
c.colors.tabs.odd.bg = PANEL
c.colors.tabs.even.bg = PANEL
c.colors.tabs.odd.fg = DIM
c.colors.tabs.even.fg = DIM
c.colors.tabs.selected.odd.bg = AMBER
c.colors.tabs.selected.even.bg = AMBER
c.colors.tabs.selected.odd.fg = BG
c.colors.tabs.selected.even.fg = BG

c.colors.completion.fg = AMBER
c.colors.completion.odd.bg = BG
c.colors.completion.even.bg = PANEL
c.colors.completion.category.bg = PANEL
c.colors.completion.category.fg = LIGHT
c.colors.completion.category.border.top = PANEL
c.colors.completion.category.border.bottom = PANEL
c.colors.completion.item.selected.bg = AMBER
c.colors.completion.item.selected.fg = BG
c.colors.completion.item.selected.border.top = AMBER
c.colors.completion.item.selected.border.bottom = AMBER
c.colors.completion.match.fg = LIGHT
c.colors.completion.item.selected.match.fg = BG

c.colors.hints.bg = AMBER
c.colors.hints.fg = BG
c.colors.hints.match.fg = ALARM
c.hints.border = "1px solid " + BG

c.colors.messages.info.bg = PANEL
c.colors.messages.info.fg = AMBER
c.colors.messages.warning.bg = LIGHT
c.colors.messages.warning.fg = BG
c.colors.messages.error.bg = ALARM
c.colors.messages.error.fg = BG
c.colors.prompts.bg = PANEL
c.colors.prompts.fg = LIGHT
c.colors.downloads.bar.bg = BG
c.colors.downloads.start.bg = DIM
c.colors.downloads.stop.bg = OK
c.colors.downloads.error.bg = ALARM
