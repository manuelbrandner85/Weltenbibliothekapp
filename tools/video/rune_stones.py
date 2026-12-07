"""Carves the 24 runes into the photo of a blank pebble (scene_stone of
photo_text.py): a V-shaped groove with a trace of red ochre.

usage: python tools/video/rune_stones.py <scene_stone.png> <out_dir>
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

RUNES = dict(fehu=0x16A0, uruz=0x16A2, thurisaz=0x16A6, ansuz=0x16A8, raido=0x16B1, kenaz=0x16B2, gebo=0x16B7,
             wunjo=0x16B9, hagalaz=0x16BA, nauthiz=0x16BE, isa=0x16C1, jera=0x16C3, eihwaz=0x16C7, perthro=0x16C8,
             algiz=0x16C9, sowilo=0x16CA, tiwaz=0x16CF, berkano=0x16D2, ehwaz=0x16D6, mannaz=0x16D7, laguz=0x16DA,
             ingwaz=0x16DC, othala=0x16DF, dagaz=0x16DE)


def blank(path):
    im = Image.open(path).convert("RGB")
    grey = im.convert("L").filter(ImageFilter.GaussianBlur(2)).point(lambda v: 255 if v > 14 else 0)
    f = grey.filter(ImageFilter.MaxFilter(9))
    for p in ((0, 0), (im.width - 1, 0), (0, im.height - 1), (im.width - 1, im.height - 1)):
        if f.getpixel(p) == 0:
            ImageDraw.floodfill(f, p, 128)
    a = f.point(lambda v: 0 if v == 128 else 255)
    a = a.filter(ImageFilter.GaussianBlur(22)).point(lambda v: 255 if v > 150 else 0).filter(ImageFilter.GaussianBlur(1.6))
    im.putalpha(a)
    return im.crop(a.getbbox())


def main():
    src, out = sys.argv[1:]
    stone = blank(src)
    w, h = stone.size
    base = np.asarray(stone, float)
    rgb = np.clip(base[..., :3] * 1.25, 0, 255)
    rnd = np.random.default_rng(3)
    for name, cp in RUNES.items():
        m = Image.new("L", (w, h))
        d = ImageDraw.Draw(m)
        f = ImageFont.truetype("C:/Windows/Fonts/seguihis.ttf", int(h * .62))
        b = d.textbbox((0, 0), chr(cp), font=f)
        k = min(1, w * .52 / (b[2] - b[0]))
        f = ImageFont.truetype("C:/Windows/Fonts/seguihis.ttf", int(h * .62 * k))
        b = d.textbbox((0, 0), chr(cp), font=f)
        d.text(((w - b[0] - b[2]) / 2, (h - b[1] - b[3]) / 2), chr(cp), font=f, fill=255, stroke_width=5, stroke_fill=255)
        # rough chisel edge
        n = Image.fromarray((rnd.random((h // 6, w // 6)) * 255).astype("uint8")).resize((w, h), Image.BICUBIC)
        soft = np.asarray(m.filter(ImageFilter.GaussianBlur(4)), float) / 255 + (np.asarray(n, float) / 255 - .5) * .3
        cut = np.asarray(Image.fromarray((np.clip((soft - .42) * 9, 0, 1) * 255).astype("uint8")).filter(
            ImageFilter.GaussianBlur(1)), float) / 255
        depth = np.asarray(Image.fromarray((cut * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(6)), float) / 255
        gy, gx = np.gradient(depth)
        light = np.clip((-gx - gy) * 11, -1, 1)  # lamp at the upper left: the far wall of the groove is lit
        c = cut[..., None]
        floor = rgb * .34 + np.array([74, 24, 12]) * .55
        col = rgb * (1 - c) + floor * c
        col = col * (1 + .75 * light[..., None] * np.clip(depth * 2.5, 0, 1)[..., None])
        res = Image.fromarray(np.dstack([np.clip(col, 0, 255), base[..., 3]]).astype("uint8"), "RGBA")
        res.thumbnail((360, 480), Image.LANCZOS)
        res.save(os.path.join(out, f"rune_{name}.webp"), quality=84, method=6)
    print(res.size)


if __name__ == "__main__":
    main()
