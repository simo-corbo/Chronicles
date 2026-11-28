"""B&W press photo: tone-curved luminance mapped ink→newsprint, with fine grain.
usage: python duotone.py in.png out.jpg <out_width> <crop l,t,r,b> <backdrop 0..1>"""
import random, sys
from PIL import Image
src, out, out_w = sys.argv[1], sys.argv[2], int(sys.argv[3])
crop = [float(v) for v in sys.argv[4].split(",")]
bgv = int(float(sys.argv[5]) * 255)
INK, PAPER = (20, 19, 17), (241, 236, 225)
rgba = Image.open(src).convert("RGBA")
lum = rgba.convert("L").point(lambda v: int(255 * max(0.0, min(1.0, (v / 255 - 0.08) / 0.9)) ** 1.25))
obj = Image.merge("RGBA", (lum, lum, lum, rgba.getchannel("A")))
im = Image.alpha_composite(Image.new("RGBA", rgba.size, (bgv,) * 3 + (255,)), obj).convert("L")
w, h = im.size
im = im.crop((int(crop[0] * w), int(crop[1] * h), int(crop[2] * w), int(crop[3] * h)))
im = im.resize((out_w, round(out_w * im.height / im.width)), Image.LANCZOS)
rnd = random.Random(7)
px = im.load()
for y in range(im.height):
    for x in range(im.width):
        px[x, y] = max(0, min(255, px[x, y] + int(rnd.gauss(0, 7))))
lut = [tuple(int(INK[c] + (PAPER[c] - INK[c]) * v / 255) for c in range(3)) for v in range(256)]
rgb = Image.new("RGB", im.size)
rgb.putdata([lut[v] for v in im.getdata()])
rgb.save(out, quality=90, optimize=True)
print(out, rgb.size)
