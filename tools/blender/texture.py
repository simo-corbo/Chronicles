"""Receipt texture for the paper coming out of the 3D printer.
usage: python texture.py <fonts_dir> <length_ratio> <out.png>
length_ratio = paper length / paper width (the image is 768 px wide)."""
import sys
from PIL import Image, ImageDraw, ImageFont

fonts, ratio, out = sys.argv[1], float(sys.argv[2]), sys.argv[3]
W = 768
H = int(W * ratio)
INK, GREY, PAPER = (28, 26, 24), (120, 115, 106), (251, 250, 247)
img = Image.new("RGB", (W, H), PAPER)
d = ImageDraw.Draw(img)


def f(name, size, weight=None):
    font = ImageFont.truetype(f"{fonts}/{name}", size)
    if weight:
        try:
            axes = font.get_variation_axes()
            font.set_variation_by_axes([weight if "eight" in (a["name"].decode() if isinstance(a["name"], bytes) else a["name"]) else a["default"] for a in axes])
        except OSError:
            pass
    return font


M = 46
label = f("Oswald.ttf", 22, 500)
label_b = f("Oswald.ttf", 34, 600)
mast = f("UnifrakturMaguntia.ttf", 96)
serif_b = f("PlayfairDisplay.ttf", 104, 800)
serif = f("PlayfairDisplay.ttf", 44, 400)
serif_h = f("PlayfairDisplay.ttf", 38, 700)
sans = f("SourceSerif4.ttf", 24, 500)
sans_b = f("SourceSerif4.ttf", 30, 700)


def tracked(x, y, text, font, tr, fill=INK, center=False):
    widths = [font.getlength(c) + tr for c in text]
    total = sum(widths) - tr
    if center:
        x = (W - total) / 2
    for c, w in zip(text, widths):
        d.text((x, y), c, font=font, fill=fill)
        x += w


def rule(y, t=3):
    d.rectangle([M, y, W - M, y + t], fill=INK)


def bar(x, y, w, h=12, fill=INK):
    d.rectangle([x, y, x + w, y + h], fill=fill)


y = 40
tracked(M, y, "ANNO I · N. 331", label, 3)
t = "EDIZIONE DEL MATTINO"
tracked(W - M - sum(label.getlength(c) + 3 for c in t) + 3, y, t, label, 3)
y += 40
mw = mast.getlength("Simone's Chronicles")
d.text(((W - mw) / 2, y), "Simone's Chronicles", font=mast, fill=INK)
y += 120
rule(y, 6); rule(y + 11, 2)
y += 30
tracked(0, y, "SABATO 28 NOVEMBRE 2026", sans, 7, center=True)
y += 52
rule(y, 3)
y += 16
tracked(M, y, "METEO", label_b, 8)
d.text((W - M - sans.getlength("Alba 07:41"), y + 8), "Alba 07:41", font=sans, fill=INK)
y += 64
# cloud
cx, cy = M + 70, y + 60
for (ox, oy, r) in [(-30, 10, 34), (8, -14, 44), (46, 12, 30)]:
    d.ellipse([cx + ox - r, cy + oy - r, cx + ox + r, cy + oy + r], outline=INK, width=6)
d.rectangle([cx - 60, cy + 20, cx + 72, cy + 46], fill=PAPER)
d.line([cx - 62, cy + 44, cx + 76, cy + 44], fill=INK, width=6)
d.text((M + 170, y - 10), "9°", font=serif_b, fill=INK)
d.text((M + 330, y + 46), "/ 3°", font=serif, fill=INK)
d.text((W - M - sans.getlength("Nuvoloso"), y + 70), "Nuvoloso", font=sans, fill=INK)
y += 150
for lab, temp, w in [("MAT", "6°", 210), ("POM", "9°", 160), ("SERA", "5°", 240)]:
    rule(y, 1)
    tracked(M, y + 14, lab, label, 3)
    d.text((M + 120, y + 8), temp, font=sans_b, fill=INK)
    bar(M + 230, y + 22, w, 10, GREY)
    y += 56
y += 10
rule(y, 3)
y += 16
tracked(M, y, "AGENDA", label_b, 8)
y += 66
for hh, w1, w2 in [("10:00", 400, 250), ("15:30", 330, 300)]:
    d.text((M, y), hh, font=sans_b, fill=INK)
    bar(M + 130, y + 8, w1, 18)
    bar(M + 130, y + 40, w2, 10, GREY)
    y += 80
rule(y, 3)
y += 16
tracked(M, y, "NOTIZIE", label_b, 8)
y += 66
while y < H - 40:
    bar(M, y, W - 2 * M - 30, 22)
    bar(M, y + 34, W - 2 * M - 180, 22)
    bar(M, y + 72, 90, 10)
    bar(M + 105, y + 72, W - 2 * M - 160, 10, GREY)
    bar(M, y + 94, W - 2 * M - 260, 10, GREY)
    y += 140
img.save(out)
print(out, img.size)
