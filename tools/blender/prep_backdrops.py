"""Clean the original backdrops before the 3D layers are added (system python).

usage: python3 tools/blender/prep_backdrops.py <out_dir> [src_dir]
<src_dir>: originals from before the 3D layers (git show 4070d1e~1:assets/backdrops/...)
* world_vorhang: crop away the black block (top left) and black bar (bottom)
  at 9:16 and scale back to 720x1280
* world_materie: remove the white UI line burnt into the bottom
"""
import os
import sys

from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
NAMES = ["world_materie", "world_energie", "world_vorhang", "world_ursprung", "onboarding_hero"]

out = sys.argv[1]
src = sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, "assets", "backdrops")
os.makedirs(out, exist_ok=True)
for n in NAMES:
    im = Image.open(os.path.join(src, f"{n}.webp")).convert("RGB")
    if n == "world_vorhang":
        im = im.crop((142, 126, 713, 1141)).resize((720, 1280), Image.LANCZOS)
    if n == "world_materie":
        px = im.load()
        for y in range(1258, 1273):
            for x in range(224, 496):
                px[x, y] = px[x, 1254 - (y - 1258) % 4]
    im.save(os.path.join(out, f"{n}.png"))
    print(n, im.size)
