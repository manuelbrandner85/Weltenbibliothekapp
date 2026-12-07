"""App icon for Android and web from one square photo (run in the repo root).

usage: python tools/app_icon.py <photo.png>
Photo: local FLUX.2 klein 4B, layout of the first app symbol with all four worlds.
"""
import os
import sys

from PIL import Image, ImageDraw, ImageOps

RES = "android/app/src/main/res/mipmap-"
DPI = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def cut(im, n, radius):
    m = Image.new("L", (n * 4, n * 4))
    ImageDraw.Draw(m).rounded_rectangle((0, 0, n * 4 - 1, n * 4 - 1), radius * n * 4, fill=255)
    out = im.resize((n, n), Image.LANCZOS).convert("RGBA")
    out.putalpha(m.resize((n, n), Image.LANCZOS))
    return out


def padded(im, share):
    """Photo with mirrored edges; the photo itself takes `share` of the width."""
    s = im.width
    big = Image.new("RGB", (3 * s, 3 * s))
    for y in range(3):
        for x in range(3):
            t = ImageOps.mirror(im) if x != 1 else im
            big.paste(ImageOps.flip(t) if y != 1 else t, (x * s, y * s))
    half = round(s / share / 2)
    c = 3 * s // 2
    return big.crop((c - half, c - half, c + half, c + half))


def save(im, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    im.save(path, optimize=True)


def main():
    im = Image.open(sys.argv[1]).convert("RGB")
    # Adaptive icon: 108 dp, the launcher shows the middle 72 dp.
    adaptive = padded(im, 72 / 108)
    for d, f in DPI.items():
        n = round(48 * f)
        save(cut(im, n, 0.2), RES + d + "/ic_launcher.png")
        save(cut(im, n, 0.2), RES + d + "/ic_launcher_foreground.png")
        save(cut(im, n, 0.5), RES + d + "/ic_launcher_round.png")
        n = round(108 * f)
        big = adaptive.resize((n, n), Image.LANCZOS)
        big.save(RES + d + "/app_icon_photo.webp", quality=92, method=6)
    # Maskable web icons: the safe area is the middle 80 percent.
    for n in (192, 512):
        save(cut(im, n, 0.2), f"web/icons/Icon-{n}.png")
        save(padded(im, 0.86).resize((n, n), Image.LANCZOS), f"web/icons/Icon-maskable-{n}.png")
    save(cut(im, 64, 0.2), "web/favicon.png")


if __name__ == "__main__":
    main()
