"""Draws the app icon (1024 px) and writes the iOS, Android, macOS and Windows sizes.

Usage: python3 tools/make_icon.py [variant] [out_dir]
Without out_dir it writes into the app (ios AppIcon set, android mipmaps).
"""
import json
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FRAKTUR = os.path.join(ROOT, 'app/assets/fonts/UnifrakturMaguntia.ttf')
PAPER = (244, 241, 234)
WHITE = (251, 250, 246)
INK = (23, 21, 15)
VERMILION = (200, 50, 28)
S = 4  # supersampling
N = 1024 * S


def halftone(draw, box, density, pitch, color):
    """Dots on a grid whose radius follows density(u, v) in 0..1."""
    x0, y0, x1, y1 = box
    y = y0 + pitch / 2
    row = 0
    while y < y1:
        x = x0 + pitch / 2 + (pitch / 2 if row % 2 else 0)
        while x < x1:
            d = density((x - x0) / (x1 - x0), (y - y0) / (y1 - y0))
            if d > 0.02:
                r = pitch * 0.5 * math.sqrt(min(d, 1))
                draw.ellipse([x - r, y - r, x + r, y + r], fill=color)
            x += pitch
        y += pitch * 0.866
        row += 1


def icon(variant='vermilion'):
    bg = VERMILION if variant == 'vermilion' else PAPER
    img = Image.new('RGB', (N, N), bg)
    d = ImageDraw.Draw(img)
    u = N / 1024

    # The printer's slot, across the top.
    slot_y = 250 * u
    sw = 760 * u
    # Receipt geometry.
    rw = 520 * u
    rx0 = (N - rw) / 2
    rx1 = rx0 + rw
    ry0 = slot_y
    ry1 = 900 * u

    # Shadow of the paper.
    shadow = Image.new('L', (N, N), 0)
    sd = ImageDraw.Draw(shadow)
    sd.rectangle([rx0 + 10 * u, ry0, rx1 + 10 * u, ry1 + 14 * u], fill=90)
    shadow = shadow.filter(ImageFilter.GaussianBlur(24 * u))
    img.paste(Image.new('RGB', (N, N), (0, 0, 0)), (0, 0), shadow)

    # Paper with a torn (zigzag) bottom edge.
    teeth = 13
    tw = rw / teeth
    pts = [(rx0, ry0), (rx1, ry0), (rx1, ry1)]
    for i in range(teeth):
        x = rx1 - (i + 0.5) * tw
        pts.append((x, ry1 + 26 * u))
        pts.append((rx1 - (i + 1) * tw, ry1))
    d.polygon(pts, fill=WHITE)

    # Fraktur C, the masthead initial.
    font = ImageFont.truetype(FRAKTUR, int(410 * u))
    tb = d.textbbox((0, 0), 'C', font=font)
    cx = (N - (tb[2] - tb[0])) / 2 - tb[0]
    d.text((cx, 292 * u - tb[1]), 'C', font=font, fill=INK)

    # Double rule under the masthead.
    d.rectangle([rx0 + 50 * u, 680 * u, rx1 - 50 * u, 689 * u], fill=INK)
    d.rectangle([rx0 + 50 * u, 698 * u, rx1 - 50 * u, 702 * u], fill=INK)

    # Halftone sky: a sun setting into dots.
    def sky(a, b):
        cxn, cyn = 0.5, 1.15
        dist = math.hypot((a - cxn) * 1.6, b - cyn)
        sun = 1.0 if dist < 0.55 else 0.0
        return max(sun, 0.55 * b * b)
    halftone(d, (rx0 + 50 * u, 722 * u, rx1 - 50 * u, 872 * u), sky, 17 * u, INK)

    # The slot: a dark bar the paper comes out of.
    d.rounded_rectangle([(N - sw) / 2, slot_y - 34 * u, (N + sw) / 2, slot_y + 10 * u], radius=22 * u, fill=INK)

    return img.resize((1024, 1024), Image.LANCZOS)


IOS = {  # filename: pixels
    'Icon-App-20x20@1x.png': 20, 'Icon-App-20x20@2x.png': 40, 'Icon-App-20x20@3x.png': 60,
    'Icon-App-29x29@1x.png': 29, 'Icon-App-29x29@2x.png': 58, 'Icon-App-29x29@3x.png': 87,
    'Icon-App-40x40@1x.png': 40, 'Icon-App-40x40@2x.png': 80, 'Icon-App-40x40@3x.png': 120,
    'Icon-App-60x60@2x.png': 120, 'Icon-App-60x60@3x.png': 180,
    'Icon-App-76x76@1x.png': 76, 'Icon-App-76x76@2x.png': 152,
    'Icon-App-83.5x83.5@2x.png': 167, 'Icon-App-1024x1024@1x.png': 1024,
}
ANDROID = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}
MACOS = [16, 32, 64, 128, 256, 512, 1024]


def rounded(big):
    """macOS-style icon: the art in a rounded square with a transparent margin and a
    soft shadow (macOS does not mask icons itself). Also used for the Windows .ico."""
    n = 1024 * S
    box, off = 824 * S, 100 * S
    out = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    shadow = Image.new('L', (n, n), 0)
    ImageDraw.Draw(shadow).rounded_rectangle([off, off + 12 * S, off + box, off + box + 12 * S], radius=185 * S, fill=110)
    shadow = shadow.filter(ImageFilter.GaussianBlur(18 * S))
    out.paste(Image.new('RGBA', (n, n), (0, 0, 0, 255)), (0, 0), shadow)
    mask = Image.new('L', (n, n), 0)
    ImageDraw.Draw(mask).rounded_rectangle([off, off, off + box, off + box], radius=185 * S, fill=255)
    art = big.resize((box, box), Image.LANCZOS).convert('RGBA')
    layer = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    layer.paste(art, (off, off))
    out.paste(layer, (0, 0), mask)
    return out.resize((1024, 1024), Image.LANCZOS)


def main():
    variant = sys.argv[1] if len(sys.argv) > 1 else 'vermilion'
    out = sys.argv[2] if len(sys.argv) > 2 else None
    big = icon(variant)
    if out:
        os.makedirs(out, exist_ok=True)
        big.save(os.path.join(out, f'icon-{variant}.png'))
        return
    ios = os.path.join(ROOT, 'app/ios/Runner/Assets.xcassets/AppIcon.appiconset')
    names = {i['filename'] for i in json.load(open(os.path.join(ios, 'Contents.json')))['images'] if 'filename' in i}
    for name in names:
        big.resize((IOS[name], IOS[name]), Image.LANCZOS).save(os.path.join(ios, name))
    for density, px in ANDROID.items():
        big.resize((px, px), Image.LANCZOS).save(os.path.join(ROOT, f'app/android/app/src/main/res/mipmap-{density}/ic_launcher.png'))
    mac = rounded(big)
    for px in MACOS:
        mac.resize((px, px), Image.LANCZOS).save(os.path.join(ROOT, f'app/macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{px}.png'))
    mac.save(os.path.join(ROOT, 'app/windows/runner/resources/app_icon.ico'), sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])


if __name__ == '__main__':
    main()
