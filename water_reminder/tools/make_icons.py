"""Draws the app icon (white water drop on a light blue rounded square).

Run once:  python3 tools/make_icons.py
Writes tools/icons/mipmap-*/ic_launcher.png
"""
import math
import pathlib

from PIL import Image, ImageDraw

SIZES = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
SS = 4  # supersampling for smooth edges


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def draw_icon(size):
    s = size * SS
    top, bottom = (129, 212, 250), (2, 136, 209)  # light blue -> deeper blue
    bg = Image.new("RGB", (s, s))
    px = ImageDraw.Draw(bg)
    for y in range(s):
        px.line([(0, y), (s, y)], fill=lerp(top, bottom, y / (s - 1)))

    mask = Image.new("L", (s, s), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, s - 1, s - 1], radius=int(s * 0.22), fill=255)

    drop = Image.new("L", (s, s), 0)
    d = ImageDraw.Draw(drop)
    cx, r = s / 2, s * 0.215
    cy = s * 0.60
    tip_y = s * 0.17
    # circle part
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=255)
    # pointed top: tangent lines from the tip to the circle
    dist = cy - tip_y
    ang = math.asin(r / dist)
    tx = r * math.cos(ang)
    ty = r * math.sin(ang)
    d.polygon([(cx, tip_y), (cx - tx, cy - ty), (cx + tx, cy - ty)], fill=255)

    out = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    out.paste(bg, (0, 0), mask)
    white = Image.new("RGB", (s, s), (255, 255, 255))
    out.paste(white, (0, 0), drop)
    return out.resize((size, size), Image.LANCZOS)


root = pathlib.Path(__file__).resolve().parent / "icons"
for name, px_size in SIZES.items():
    folder = root / f"mipmap-{name}"
    folder.mkdir(parents=True, exist_ok=True)
    draw_icon(px_size).save(folder / "ic_launcher.png")
print("icons written to", root)
