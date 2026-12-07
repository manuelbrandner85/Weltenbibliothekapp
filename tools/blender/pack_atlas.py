"""Packs rendered turntable frames into a WebP sprite atlas.

usage: python3 pack_atlas.py <frames_dir> <out.webp> [cols] [quality]
Frames are laid out row-major; the Flutter WBTurntable widget reads
frame count / columns from its constructor.
"""
import glob
import math
import os
import sys

from PIL import Image

src, out = sys.argv[1], sys.argv[2]
cols = int(sys.argv[3]) if len(sys.argv) > 3 else 8
quality = int(sys.argv[4]) if len(sys.argv) > 4 else 82
files = sorted(glob.glob(os.path.join(src, "f*.png")))
first = Image.open(files[0])
w, h = first.size
rows = math.ceil(len(files) / cols)
atlas = Image.new("RGBA", (cols * w, rows * h))
for i, f in enumerate(files):
    atlas.paste(Image.open(f), ((i % cols) * w, (i // cols) * h))
atlas.save(out, "WEBP", quality=quality, method=6)
print(out, len(files), "frames", os.path.getsize(out) // 1024, "KB")
