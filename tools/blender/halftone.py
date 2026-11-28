"""Newspaper halftone: rotated dot screen, ink on newsprint.
usage: python halftone.py in.png out.png <out_width> <lines_across> [crop l,t,r,b in 0..1] [lift]"""
import math
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageOps

src, out, out_w, lines = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
crop = [float(v) for v in sys.argv[5].split(",")] if len(sys.argv) > 5 else [0, 0, 1, 1]
lift = float(sys.argv[6]) if len(sys.argv) > 6 else 0.0
INK, PAPER = (20, 19, 17), (241, 236, 225)
SS = 3                                        # supersampling for clean dots

rgba = Image.open(src).convert("RGBA")
bgv = int(float(sys.argv[7]) * 255) if len(sys.argv) > 7 else 150
# tone curve on the object only, then onto a flat backdrop (shadow comes from the shadow catcher's alpha)
lum = rgba.convert("L").point(lambda v: int(255 * max(0.0, min(1.0, (v / 255 - 0.35) / 0.63)) ** 1.6))
obj = Image.merge("RGBA", (lum, lum, lum, rgba.getchannel("A")))
flat = Image.new("RGBA", rgba.size, (bgv, bgv, bgv, 255))
im = Image.alpha_composite(flat, obj).convert("L")
w, h = im.size
im = im.crop((int(crop[0] * w), int(crop[1] * h), int(crop[2] * w), int(crop[3] * h)))
out_h = round(out_w * im.height / im.width)
im = im.resize((out_w, out_h), Image.LANCZOS)
cell = out_w / lines
blur = im.filter(ImageFilter.GaussianBlur(cell * 0.35))

big = Image.new("RGB", (out_w * SS, out_h * SS), PAPER)
d = ImageDraw.Draw(big)
ang = math.radians(45)
ca, sa = math.cos(ang), math.sin(ang)
diag = math.hypot(out_w, out_h)
n = int(diag / cell) + 2
cx0, cy0 = out_w / 2, out_h / 2
for i in range(-n, n):
    for j in range(-n, n):
        u, v = (i + 0.5) * cell, (j + 0.5) * cell
        x = cx0 + u * ca - v * sa
        y = cy0 + u * sa + v * ca
        if not (-cell <= x < out_w + cell and -cell <= y < out_h + cell):
            continue
        g = blur.getpixel((min(max(int(x), 0), out_w - 1), min(max(int(y), 0), out_h - 1))) / 255
        dark = max(0.0, min(1.0, (1 - g) * (1 + lift) - lift * 0.15))
        dark = dark ** 0.85
        if dark < 0.025:
            continue
        r = cell * (math.sqrt(dark / math.pi) if dark < 0.78 else 0.5 + (dark - 0.78) * 0.95) * SS
        X, Y = x * SS, y * SS
        d.ellipse([X - r, Y - r, X + r, Y + r], fill=INK)
img = big.resize((out_w, out_h), Image.LANCZOS)
img.save(out, optimize=True)
print(out, img.size)
