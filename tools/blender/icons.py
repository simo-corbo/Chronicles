"""Two icon treatments from one transparent render.
usage: python icons.py in.png out_grey.png out_engraved.png <size>
- grey: luminance mapped ink→newsprint, alpha kept (soft shadow included)
- engraved: line hatching by darkness + cross-hatch in the deep shadows + contours"""
import math
import sys

from PIL import Image, ImageFilter

src, out_grey, out_eng, size = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
INK, PAPER = (20, 19, 17), (241, 236, 225)

im = Image.open(src).convert("RGBA")
bbox = im.getchannel("A").point(lambda a: 255 if a > 235 else 0).getbbox()   # object only, not its shadow
r_, g_, b_, a_ = im.split()
im = Image.merge("RGBA", (r_, g_, b_, a_.point(lambda a: a if a > 235 else int(a * 0.35))))
l, t, r, b = bbox
side = int(max(r - l, b - t) * 1.14)
cx, cy = (l + r) // 2, (t + b) // 2
im = im.crop((cx - side // 2, cy - side // 2, cx + side // 2, cy + side // 2))

# grey
W = size * 2
g = im.resize((W, W), Image.LANCZOS)
lum = g.convert("L")
rgb = Image.new("RGB", g.size)
rgb.putdata([tuple(int(INK[c] + (PAPER[c] - INK[c]) * v / 255) for c in range(3)) for v in lum.get_flattened_data()])
grey = rgb.convert("RGBA"); grey.putalpha(g.getchannel("A"))
grey.resize((size, size), Image.LANCZOS).save(out_grey)

# engraved (computed at 2x, then downsampled for clean anti-aliased lines)
S = size * 2
e = im.resize((S, S), Image.LANCZOS)
A = e.getchannel("A").load()
L = e.convert("L").filter(ImageFilter.GaussianBlur(0.8)).load()
edges = e.convert("L").filter(ImageFilter.FIND_EDGES).load()
outimg = Image.new("L", (S, S), 0)
O = outimg.load()
P = S / 54                                   # 64 hatch lines across the icon
a1, a2 = math.radians(28), math.radians(-52)
c1, s1, c2, s2 = math.cos(a1), math.sin(a1), math.cos(a2), math.sin(a2)
for y in range(S):
    for x in range(S):
        a = A[x, y] / 255
        if a < 0.04:
            continue
        obj = a > 0.92
        if obj:
            d = min(1.0, max(0.0, ((1 - L[x, y] / 255) - 0.2) * 1.5))
        else:
            d = min(0.5, a * 1.2)                              # soft shadow, light hatching
        ink = False
        if (x * c1 + y * s1) / P % 1 < d:
            ink = True
        elif d > 0.5 and (x * c2 + y * s2) / P % 1 < (d - 0.5) * 1.3:
            ink = True
        if obj:
            if edges[x, y] > 60:
                ink = True
            else:                                              # silhouette
                for dx, dy in ((2, 0), (-2, 0), (0, 2), (0, -2)):
                    xx, yy = x + dx, y + dy
                    if 0 <= xx < S and 0 <= yy < S and A[xx, yy] < 235:
                        ink = True
                        break
        if ink:
            O[x, y] = 255
mask = outimg.resize((size, size), Image.LANCZOS)
eng = Image.new("RGBA", (size, size), INK + (0,))
eng.putalpha(mask)
eng.save(out_eng)
print(out_grey, out_eng)
