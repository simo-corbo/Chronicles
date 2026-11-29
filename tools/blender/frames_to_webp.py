"""Converts the PNG frames from animate.py into the app's WebP assets.
usage: python frames_to_webp.py <frames_dir> <app/assets/printer> [width]"""
import os
import sys

from PIL import Image

src, dst = sys.argv[1], sys.argv[2]
width = int(sys.argv[3]) if len(sys.argv) > 3 else 720
os.makedirs(dst, exist_ok=True)
total = 0
for name in sorted(os.listdir(src)):
    if not name.endswith(".png"):
        continue
    im = Image.open(os.path.join(src, name)).convert("RGBA")
    # The shadow catcher leaves a faint veil over the whole floor: drop it, keep the shadow.
    r, g, b, a = im.split()
    a = a.point(lambda v: 0 if v < 34 else min(255, round((v - 34) * 255 / (255 - 34))))
    im = Image.merge("RGBA", (r, g, b, a))
    if im.width != width:
        im = im.resize((width, round(im.height * width / im.width)), Image.LANCZOS)
    out = os.path.join(dst, name[:-4] + ".webp")
    im.save(out, "WEBP", quality=82, method=6, alpha_quality=90)
    total += os.path.getsize(out)
print(f"{total / 1e6:.1f} MB")
