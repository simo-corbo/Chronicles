"""Pages of the 3D newspaper (front page, inner spread), drawn with the app's fonts.
No invented news: headlines are section names, body text is drawn as grey lines.
usage: python newspaper_texture.py <fonts_dir> <out_dir>"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont, ImageOps

fonts, out = sys.argv[1], sys.argv[2]
os.makedirs(out, exist_ok=True)
W, H = 1240, 1800
INK, GREY, LIGHT, PAPER = (26, 24, 22), (110, 104, 95), (150, 144, 133), (246, 243, 236)
M = 70


def font(name, size, weight=None):
    f = ImageFont.truetype(os.path.join(fonts, name), size)
    if weight:
        try:
            f.set_variation_by_axes([weight] + [a["default"] for a in f.get_variation_axes()[1:]])
        except OSError:
            pass
    return f


mast = font("UnifrakturMaguntia.ttf", 128)
head = font("PlayfairDisplay.ttf", 112, 850)
sub = font("PlayfairDisplay.ttf", 54, 700)
label = font("Oswald.ttf", 30, 500)
small = font("Oswald.ttf", 24, 500)


def page():
    img = Image.new("RGB", (W, H), PAPER)
    return img, ImageDraw.Draw(img)


def centered(d, y, text, f, fill=INK):
    w = d.textlength(text, font=f)
    d.text(((W - w) / 2, y), text, font=f, fill=fill)


def tracked(d, x, y, text, f, tr=6, fill=INK):
    for c in text:
        d.text((x, y), c, font=f, fill=fill)
        x += d.textlength(c, font=f) + tr
    return x


def lines(d, x, y, w, n, gap=22, last=0.6):
    for i in range(n):
        lw = w * (last if i == n - 1 else (0.92 + 0.08 * ((i * 7) % 3) / 2))
        d.rectangle([x, y, x + lw, y + 7], fill=LIGHT)
        y += gap
    return y


def rule(d, y, t=3, x0=M, x1=W - M):
    d.rectangle([x0, y, x1, y + t], fill=INK)


def columns(d, top, bottom, cols=3, heads=None):
    cw = (W - 2 * M - (cols - 1) * 36) / cols
    for c in range(cols):
        x = M + c * (cw + 36)
        y = top
        if heads and c < len(heads):
            tracked(d, x, y, heads[c].upper(), label, 5)
            y += 50
            rule(d, y, 2, x, x + cw)
            y += 22
        while y < bottom - 40:
            y = lines(d, x, y, cw, 7) + 26
        if c < cols - 1:
            d.rectangle([x + cw + 17, top, x + cw + 18, bottom], fill=LIGHT)


# Front page. The masthead is left blank: the app draws the user's own title there,
# in perspective, using the corners exported per frame by newspaper.py.
MAST_BOX = (M, 62, W - M, 236)          # x0, y0, x1, y1 in texture pixels
img, d = page()
rule(d, 250, 8)
rule(d, 266, 2)
tracked(d, M, 285, "ANNO I", small, 5)
centered(d, 285, "EDIZIONE DEL MATTINO", small, INK)
x = W - M - d.textlength("N. 334", font=small) - 30
tracked(d, x, 285, "N. 334", small, 5)
rule(d, 330, 2)
centered(d, 380, "Edizione", head)
centered(d, 500, "del mattino", head)
# illustration box: a sun over the horizon, line art
bx0, by0, bx1, by1 = M, 680, W - M, 1060
d.rectangle([bx0, by0, bx1, by1], outline=INK, width=3)
cx, cy = (bx0 + bx1) / 2, by1 - 150
d.ellipse([cx - 110, cy - 110, cx + 110, cy + 110], outline=INK, width=6)
d.rectangle([bx0 + 3, cy, bx1 - 3, by1 - 3], fill=PAPER)
d.line([bx0 + 40, cy, bx1 - 40, cy], fill=INK, width=4)
for i in range(9):
    import math
    a = math.pi * (i + 1) / 10
    d.line([cx + 150 * math.cos(a), cy - 150 * math.sin(a), cx + 200 * math.cos(a), cy - 200 * math.sin(a)], fill=INK, width=5)
for k in range(5):
    d.line([bx0 + 120 + k * 40, cy + 40 + k * 18, bx1 - 120 - k * 40, cy + 40 + k * 18], fill=GREY, width=3)
columns(d, 1110, H - 70, 3, ["Meteo", "Agenda", "Notizie"])
img.save(os.path.join(out, "front.png"))
# the front page is seen from the underside of the folded half: mirrored
ImageOps.mirror(img).save(os.path.join(out, "front_mirrored.png"))
import json
json.dump({"width": W, "height": H, "masthead": MAST_BOX}, open(os.path.join(out, "front.json"), "w"))

# Inner left: weather and agenda
img, d = page()
tracked(d, M, 70, "METEO", label, 6)
rule(d, 120, 4)
for i in range(3):
    x = M + i * 370
    d.ellipse([x + 20, 170, x + 120, 270], outline=INK, width=6)
    d.text((x + 150, 165), f"{6 + i * 2}°", font=sub, fill=INK)
    lines(d, x + 20, 300, 300, 3)
tracked(d, M, 470, "AGENDA", label, 6)
rule(d, 520, 4)
y = 560
for i in range(5):
    d.text((M, y), f"{9 + i * 2}:00", font=sub, fill=INK)
    d.rectangle([M + 260, y + 18, M + 260 + 620 - i * 60, y + 34], fill=INK)
    lines(d, M + 260, y + 60, 560, 1, last=0.7)
    y += 130
columns(d, 1240, H - 70, 2, ["Promemoria", "Domani"])
img.save(os.path.join(out, "inner_left.png"))

# Inner right: news and the game
img, d = page()
tracked(d, M, 70, "NOTIZIE", label, 6)
rule(d, 120, 4)
y = 160
for i in range(4):
    d.rectangle([M, y, W - M - (i % 2) * 180, y + 26], fill=INK)
    d.rectangle([M, y + 40, W - M - 380 - (i % 3) * 60, y + 66], fill=INK)
    y = lines(d, M, y + 96, W - 2 * M, 3) + 36
tracked(d, M, y + 10, "SUDOKU", label, 6)
rule(d, y + 60, 4)
gx, gy, cell = M, y + 100, 52
for i in range(10):
    t = 5 if i % 3 == 0 else 2
    d.rectangle([gx + i * cell - t // 2, gy, gx + i * cell + t // 2, gy + 9 * cell], fill=INK)
    d.rectangle([gx, gy + i * cell - t // 2, gx + 9 * cell, gy + i * cell + t // 2], fill=INK)
digits = "53  7    6  195    98    6 8   6   34  8 3  17   2   6 6    28    419  5    8  79"
num = font("PlayfairDisplay.ttf", 34, 700)
for k, ch in enumerate(digits[:81]):
    if ch.strip():
        d.text((gx + (k % 9) * cell + 16, gy + (k // 9) * cell + 4), ch, font=num, fill=INK)
lines(d, gx + 9 * cell + 50, gy + 10, W - M - (gx + 9 * cell + 50), 14)
img.save(os.path.join(out, "inner_right.png"))
print("ok")
