#!/usr/bin/env python3
"""AMBER-OS: tapeta 'BSHCHU-4, 1984'. Monochromatyczny bursztynowy terminal SKALA na kineskopie.

Ekran tekstowy (siatka znakow, czcionka bez antyaliasingu) z kartogramem mocy kanalow RBMK,
tabela parametrow bloku, trendem mocy, tablica sygnalizacji i dziennikiem zdarzen.
Efekt CRT: beczka, linie skanowania, rozmycie luminoforu, ziarno, wypalenie, pasek przydzwieku,
zaokraglona ramka kineskopu.

Uzycie: python bin/make-wallpaper.py [wyjscie.png]
Wymaga: python-pillow, ttf-jetbrains-mono-nerd. Wynik jest deterministyczny (stale ziarno losowe).
"""

import math
import random
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

OUT = sys.argv[1] if len(sys.argv) > 1 else "assets/wallpaper.png"
W, H = 1366, 768
rnd = random.Random(1984)

FONT = "/usr/share/fonts/TTF/JetBrainsMonoNerdFontMono-Regular.ttf"
FONT_B = "/usr/share/fonts/TTF/JetBrainsMonoNerdFontMono-Bold.ttf"
f11 = ImageFont.truetype(FONT, 11)
f12 = ImageFont.truetype(FONT, 12)
f13 = ImageFont.truetype(FONT, 13)
f15b = ImageFont.truetype(FONT_B, 15)

# Jasnosc luminoforu (0-255). Kolor nadaje dopiero mapa na koncu.
GHOST, DIM, MID, TXT, HI = 12, 66, 118, 158, 220
INV = 132  # tlo inwersji: ciemniejsze, zeby poswiata nie zalala liter

# --- warstwa luminoforu ------------------------------------------------------------
scr = Image.new("L", (W, H), 0)
d = ImageDraw.Draw(scr)
d.fontmode = "1"  # bez antyaliasingu: znaki jak z generatora znakow terminala


def text(x, y, s, font=f13, v=TXT, anchor="la"):
    d.text((x, y), s, font=font, fill=v, anchor=anchor)


def inv(x, y, s, font=f13, v=INV, pad=3):
    """Tekst w inwersji (jasne tlo, ciemne znaki), jak atrybut REVERSE terminala."""
    x0, t, r, b = d.textbbox((x, y), s, font=font)
    d.rectangle([x0 - pad, t - pad + 1, r + pad, b + pad - 1], fill=v)
    d.text((x, y), s, font=font, fill=0)


def hline(x0, x1, y, v=MID, dash=0):
    if not dash:
        d.line([(x0, y), (x1, y)], fill=v)
        return
    for x in range(x0, x1, dash * 2):
        d.line([(x, y), (min(x + dash, x1), y)], fill=v)


# Wypalenie: slad poprzedniego wyswietlanego ekranu (WYWOD 03), ledwo widoczny
for i, s in enumerate(
    [
        "ВЫВОД 03   ДАВЛЕНИЕ В ТК ПО НИТКАМ",
        "НИТКА  01 02 03 04 05 06 07 08 09 10 11 12",
        "КГС/СМ2 82.1 81.9 82.4 82.0 81.7 82.2 81.8 82.3",
    ]
):
    text(690, 410 + i * 22, s, f15b, GHOST)

# Naglowek
X0, X1 = 58, 1308
text(X0, 44, "СКАЛА-М", f15b, HI)
inv(146, 45, "ВЫВОД 07")
text(232, 46, "КАРТОГРАММА МОЩНОСТИ ТК   РЕЖИМ: ОПЕРАТИВНЫЙ", f13, TXT)
text(X1, 46, "БЩУ-4   12.03.84   04:17:36", f13, TXT, "ra")
hline(X0, X1, 68, MID)

# --- kartogram rdzenia ---------------------------------------------------------------
R = 16
CW, CH = 14.4, 13  # komorka: 2 znaki x 1 wiersz
cx0, cy0 = 92, 100  # lewy gorny rog kartogramu
ctr_x = cx0 + R * CW
ctr_y = cy0 + R * CH

for c in range(0, 2 * R + 1, 4):  # wspolrzedne kolumn (jak 20-48 na wydrukach)
    text(cx0 + c * CW, cy0 - 16, f"{20 + c:02d}", f11, DIM)
for r in range(0, 2 * R + 1, 4):
    text(cx0 - 26, cy0 + r * CH, f"{24 + r:02d}", f11, DIM)

flagged = {(5, -7), (-9, 3), (2, 11), (-4, -12)}
for j in range(-R, R + 1):
    for i in range(-R, R + 1):
        rr = math.hypot(i, j)
        if rr > R + 0.45:
            continue
        x, y = cx0 + (i + R) * CW, cy0 + (j + R) * CH
        rod = (i % 4 == 0 and j % 4 == 2) or (i % 4 == 2 and j % 4 == 0)
        if rod:
            text(x, y, "+", f12, MID)
            continue
        p = 9.2 * (1 - 0.62 * (rr / R) ** 2) + 0.35 * math.sin(i * 0.4 + j * 0.25) + rnd.uniform(-0.9, 0.9)
        p = max(1, min(9, round(p)))
        if (i, j) in flagged:
            inv(x, y, str(p), f12, pad=1)
        else:
            text(x, y, str(p), f12, 70 + p * 18)

rad = (R + 1.1) * CW
d.ellipse(
    [ctr_x - rad + 4, ctr_y - (R + 1.2) * CH + 6, ctr_x + rad + 4, ctr_y + (R + 1.2) * CH + 6], outline=DIM
)

ly = cy0 + (2 * R + 1) * CH + 14
text(cx0 - 26, ly, "0-9 ОТНОСИТ. МОЩНОСТЬ ТК    +  СТЕРЖНИ СУЗ", f12, MID)
inv(cx0 - 26, ly + 18, "7", f12, pad=1)
text(cx0 - 4, ly + 18, "ОТКЛОНЕНИЕ > 10% (4 ТК)      ТК 1661   СУЗ 211   ДКЭР 130", f12, MID)

# --- parametry bloku -----------------------------------------------------------------
PX = 650
text(PX, 96, "ПАРАМЕТРЫ БЛОКА", f13, HI)
text(X1, 96, "ОПРОС 5 С", f12, DIM, "ra")
hline(PX, X1, 116, DIM, dash=2)
rows = [
    ("ТЕПЛ. МОЩНОСТЬ РЕАКТОРА", "3195", "МВТ", "НОРМ"),
    ("ЭЛ. МОЩНОСТЬ ТГ-7 / ТГ-8", "498/502", "МВТ", "НОРМ"),
    ("ДАВЛЕНИЕ В БС  Л/П", "69.8/70.1", "КГС/СМ2", "НОРМ"),
    ("УРОВЕНЬ В БС  Л/П", "-42/-61", "ММ", "ВНИМ"),
    ("РАСХОД ЧЕРЕЗ ГЦН", "54800", "М3/Ч", "НОРМ"),
    ("ТЕМП. ПИТАТЕЛЬНОЙ ВОДЫ", "165", "ГР.С", "НОРМ"),
    ("ТЕМП. ГРАФИТА МАКС.", "612", "ГР.С", "НОРМ"),
    ("ОПЕРАТИВНЫЙ ЗАПАС РЕАКТ.", "31.4", "СТ.РР", "НОРМ"),
    ("АКТИВНОСТЬ ГАЗОВ КГО", "0.8", "КИ/СУТ", "НОРМ"),
]
for k, (name, val, unit, st) in enumerate(rows):
    y = 124 + k * 19
    text(PX, y, f"{k + 1:02d}", f13, DIM)
    text(PX + 30, y, name, f13, TXT)
    text(PX + 370, y, val, f13, HI, "ra")
    text(PX + 384, y, unit, f13, MID)
    if st == "ВНИМ":
        inv(X1 - 38, y, st)
    else:
        text(X1, y, st, f13, DIM, "ra")

# --- trend mocy ----------------------------------------------------------------------
ty = 318
text(PX, ty, "ТРЕНД  N РЕАКТ. %  /  P БС", f13, HI)
text(X1, ty, "-60 МИН . . . 0", f12, DIM, "ra")
gx0, gx1, gy0, gy1 = PX + 34, X1, ty + 24, ty + 168
for k in range(5):
    y = gy0 + (gy1 - gy0) * k / 4
    hline(gx0, gx1, int(y), DIM, dash=1 if k % 4 else 0)
    text(PX, int(y) - 7, f"{100 - k * 25:3d}", f11, DIM)
for k in range(7):
    x = gx0 + (gx1 - gx0) * k / 6
    for y in range(gy0, gy1, 4):
        d.point((x, y), fill=DIM)


def trace(base, amp, step_at, step_to, v, width, dash=False):
    pts, val = [], base
    for n in range(0, gx1 - gx0, 3):
        t = n / (gx1 - gx0)
        target = step_to if t > step_at else base
        val += (target - val) * 0.12 + rnd.uniform(-amp, amp)
        pts.append((gx0 + n, gy0 + (gy1 - gy0) * (1 - val / 100)))
    if dash:
        for a in range(0, len(pts) - 1, 3):
            d.line(pts[a : a + 2], fill=v, width=width)
    else:
        d.line(pts, fill=v, width=width)


trace(97, 0.5, 0.58, 99.5, HI, 2)
trace(70, 0.4, 0.3, 70.5, MID, 1, dash=True)

# --- sygnalizacja --------------------------------------------------------------------
sy = 522
text(PX, sy, "СИГНАЛИЗАЦИЯ", f13, HI)
x = PX
for name, lit in [
    ("ГЦН-1", 1),
    ("ГЦН-2", 1),
    ("ГЦН-3", 1),
    ("ГЦН-4", 1),
    ("ПЭН-2", 1),
    ("ТГ-7", 1),
    ("ТГ-8", 1),
    ("ЛАР", 1),
    ("ЛАЗ", 0),
    ("АЗ-1", 0),
    ("АЗ-5", 0),
]:
    w = d.textlength(name, font=f12) + 14
    y = sy + 24
    d.rectangle([x, y, x + w, y + 20], outline=MID if lit else DIM)
    if lit:
        d.rectangle([x + 2, y + 2, x + w - 2, y + 18], outline=GHOST + 10)
    text(x + 7, y + 4, name, f12, TXT if lit else DIM)
    x += w + 6

# --- dziennik zdarzen ----------------------------------------------------------------
hline(X0, X1, 604, DIM, dash=2)
log = [
    ("04:09:12", "ПЕРИОДИЧЕСКИЙ ОПРОС ДКЭР ЗАВЕРШЕН", "130/130"),
    ("04:12:47", "УРОВЕНЬ БС ПРАВ. НИЖЕ УСТАВКИ -60 ММ, ПОДПИТКА ПЭН-2", "ВНИМ"),
    ("04:15:03", "ПРОВЕРКА ПОЛОЖЕНИЯ СТЕРЖНЕЙ СУЗ: ОТКЛОНЕНИЙ НЕТ", "211/211"),
    ("04:17:36", "СМЕНА 3 ПРИНЯЛА БЛОК. СИУР, СИУБ, НСБ НА МЕСТАХ", ""),
]
for k, (t, msg, tail) in enumerate(log):
    y = 614 + k * 18
    text(X0, y, t, f13, DIM)
    text(X0 + 90, y, msg, f13, TXT if tail != "ВНИМ" else HI)
    if tail:
        text(X1, y, tail, f13, MID, "ra")

text(X0, 700, "КОМАНДА >", f13, HI)
d.rectangle([X0 + 84, 701, X0 + 92, 715], fill=HI)  # kursor blokowy
text(X1, 700, "F1 ПОМОЩЬ  F7 КАРТОГРАММА  F9 ПЕЧАТЬ", f12, DIM, "ra")

# --- niedoskonalosci sygnalu ----------------------------------------------------------
# Lekkie przesuniecie kilku pasow wierszy (niestabilna synchronizacja pozioma)
for y, h, dx in [(381, 2, 2), (447, 2, -1), (668, 3, 1)]:
    band = scr.crop((0, y, W, y + h))
    scr.paste(0, (0, y, W, y + h))
    scr.paste(band, (dx, y))

# Plamka luminoforu: znaki lekko rozlane
scr = scr.filter(ImageFilter.GaussianBlur(0.55))

# Poswiata (bloom): szeroka i waska
bloom = ImageChops.add(
    scr.filter(ImageFilter.GaussianBlur(7)).point(lambda v: v * 0.55),
    scr.filter(ImageFilter.GaussianBlur(2)).point(lambda v: v * 0.30),
)
lum = ImageChops.add(scr, bloom)

# Pasek przydzwieku sieci 50 Hz: szeroka, delikatnie jasniejsza fala
hum = Image.new("L", (W, H), 0)
hd = ImageDraw.Draw(hum)
for y in range(H):
    hd.line([(0, y), (W, y)], fill=int(7 * math.exp(-(((y - 470) / 70) ** 2))))
lum = ImageChops.add(lum, hum)

# Swiecenie szkla (poziom czerni kineskopu) + ziarno
lum = ImageChops.add(lum, Image.new("L", (W, H), 9))
noise = Image.effect_noise((W, H), 40).point(lambda v: int(128 + (v - 128) * 0.12))
lum = ImageChops.add(lum, noise, 1.0, -128)

# --- mapa jasnosci na kolor luminoforu P134 (bursztyn) -------------------------------
BG, AMB, LIGHT = (9, 11, 10), (255, 176, 0), (255, 211, 106)


def lut(ch):
    out = []
    for v in range(256):
        t = v / 255
        if t < 0.82:
            a = (t / 0.82) ** 1.15
            out.append(int(BG[ch] + (AMB[ch] - BG[ch]) * a))
        else:
            a = (t - 0.82) / 0.18
            out.append(int(AMB[ch] + (LIGHT[ch] - AMB[ch]) * a))
    return out


img = Image.merge("RGB", [lum.point(lut(c)) for c in range(3)])

# Linie skanowania: co trzeci wiersz przyciemniony
scan = Image.new("L", (W, H), 255)
sd = ImageDraw.Draw(scan)
for y in range(2, H, 3):
    sd.line([(0, y), (W, y)], fill=150)
img = ImageChops.multiply(img, Image.merge("RGB", [scan] * 3))

# --- geometria kineskopu: beczka -----------------------------------------------------
K = 0.045
cx, cy = W / 2, H / 2


def src(x, y):
    u, v = (x - cx) / cx, (y - cy) / cy
    f = 1 + K * (u * u + v * v)
    return cx + u * f * cx, cy + v * f * cy


mesh, NX, NY = [], 48, 28
for gy in range(NY):
    for gx in range(NX):
        x0, y0 = int(W * gx / NX), int(H * gy / NY)
        x1, y1 = int(W * (gx + 1) / NX), int(H * (gy + 1) / NY)
        mesh.append(((x0, y0, x1, y1), (*src(x0, y0), *src(x0, y1), *src(x1, y1), *src(x1, y0))))
img = img.transform((W, H), Image.MESH, mesh, Image.BICUBIC, fillcolor=(4, 5, 4))

# --- ramka kineskopu: zaokraglone rogi + przyciemnione krawedzie --------------------
mask = Image.new("L", (W, H), 0)
ImageDraw.Draw(mask).rounded_rectangle([10, 6, W - 11, H - 7], radius=52, fill=255)
shade = mask.filter(ImageFilter.GaussianBlur(26))
img = ImageChops.multiply(img, Image.merge("RGB", [shade] * 3))
img = Image.composite(img, Image.new("RGB", (W, H), (4, 5, 4)), mask)

img.save(OUT, optimize=True)
print("zapisano", OUT, f"{W}x{H}")
