#!/usr/bin/env python3
"""AMBER-OS: generator tapety (1366x768, CRT-owy panel operatorski).
Uzycie: python make-wallpaper.py [wyjscie.png] [szerokosc] [wysokosc]
Wymaga: python-pillow (sudo pacman -S python-pillow)"""
import os
import sys
from PIL import Image, ImageDraw, ImageFont

OUT = sys.argv[1] if len(sys.argv) > 1 else "wallpaper.png"
W = int(sys.argv[2]) if len(sys.argv) > 2 else 1366
H = int(sys.argv[3]) if len(sys.argv) > 3 else 768

BG = (9, 11, 10)          # #090B0A
AMBER = (255, 176, 0)     # #FFB000
OK = (82, 123, 53)        # #527B35
ALARM = (214, 75, 50)     # #D64B32


def mix(c, a, base=BG):
    """Kolor c z przezroczystoscia a (0-1) na tle base."""
    return tuple(int(base[i] + (c[i] - base[i]) * a) for i in range(3))


def font(size):
    for p in (
        "/usr/share/fonts/TTF/JetBrainsMonoNerdFont-Regular.ttf",
        "/usr/share/fonts/TTF/JetBrainsMonoNerdFontMono-Regular.ttf",
        "/usr/share/fonts/TTF/DejaVuSansMono.ttf",
        "C:/Windows/Fonts/consola.ttf",
    ):
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


img = Image.new("RGB", (W, H), BG)
d = ImageDraw.Draw(img)

step = 64
for x in range(0, W, step):
    d.line([(x, 0), (x, H)], fill=mix(AMBER, 0.045), width=1)
for y in range(0, H, step):
    d.line([(0, y), (W, y)], fill=mix(AMBER, 0.045), width=1)
d.line([(W // 2, 0), (W // 2, H)], fill=mix(AMBER, 0.09), width=1)
d.line([(0, H // 2), (W, H // 2)], fill=mix(AMBER, 0.09), width=1)

glow = Image.radial_gradient("L").resize((W, H))
glow = glow.point(lambda v: int(max(0, 255 - v * 1.35) * 0.10))
warm = Image.new("RGB", (W, H), (60, 40, 0))
img = Image.composite(warm, img, glow)

vig = Image.radial_gradient("L").resize((W, H)).point(lambda v: int(max(0, v - 130) * 1.6))
img = Image.composite(Image.new("RGB", (W, H), (0, 0, 0)), img, vig)

scan = Image.new("RGBA", (W, H), (0, 0, 0, 0))
sd = ImageDraw.Draw(scan)
for y in range(0, H, 3):
    sd.line([(0, y), (W, y)], fill=(0, 0, 0, 55), width=1)
img = Image.alpha_composite(img.convert("RGBA"), scan).convert("RGB")
d = ImageDraw.Draw(img)

m, L = 28, 46
col = mix(AMBER, 0.55)
for (cx, cy, sx, sy) in ((m, m, 1, 1), (W - m, m, -1, 1), (m, H - m, 1, -1), (W - m, H - m, -1, -1)):
    d.line([(cx, cy), (cx + sx * L, cy)], fill=col, width=2)
    d.line([(cx, cy), (cx, cy + sy * L)], fill=col, width=2)

f_big, f_mid, f_small = font(26), font(15), font(13)
d.text((m + 22, m + 18), "AMBER SYSTEMS / MK-I", font=f_big, fill=mix(AMBER, 0.50))
d.text((m + 22, m + 56), "OPERATOR STATION  //  TTY-01", font=f_mid, fill=mix(AMBER, 0.32))
d.text((W - m - 22, m + 20), "BUILD 001 / ARCH LINUX", font=f_mid, fill=mix(AMBER, 0.38), anchor="ra")
d.text((W - m - 22, m + 44), "KERNEL-OK  NET-OK  DISK-OK", font=f_small, fill=mix(AMBER, 0.28), anchor="ra")

x0, y0 = m + 26, H - m - 30
leds = [("PWR", OK), ("SYS", AMBER), ("ERR", ALARM)]
for i, (name, c) in enumerate(leds):
    cx = x0 + i * 78
    on = i != 2
    r = 6
    base_c = mix(c, 0.9 if on else 0.22)
    if on:
        for k in range(14, r, -2):
            d.ellipse([cx - k, y0 - k, cx + k, y0 + k], fill=mix(c, 0.035 * (15 - k) / 2))
    d.ellipse([cx - r, y0 - r, cx + r, y0 + r], fill=base_c, outline=mix(AMBER, 0.25))
    d.text((cx + 14, y0), name, font=f_small, fill=mix(AMBER, 0.38), anchor="lm")

d.text((W - m - 22, H - m - 30), "ROOT@AMBER-OS:~#  _", font=f_mid, fill=mix(AMBER, 0.38), anchor="rm")

img.save(OUT, optimize=True)
print("zapisano", OUT, f"{W}x{H}")
