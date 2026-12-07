"""Text-to-photo with the same local model as photo_pass.py: stone slabs for
tools/blender/ui_surfaces.py and the header picture of the Spirit page.

usage: python tools/video/photo_text.py <out_dir> <name,name|all> [seed]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from photo_pass import flow, run  # noqa: E402

PHOTOS = {
    "slab_amethyst": (1024, 512, "Extreme close-up photograph of the polished flat face of one purple "
                                 "quartz crystal filling the whole frame, translucent, soft cloudy zones from deep "
                                 "violet to lilac, few tiny natural inclusions, low contrast, even soft light, no "
                                 "veins, no border, no text."),
    "slab_slate": (1088, 512, "Flat macro photograph straight from above of a dark honed slate slab filling the whole "
                              "frame, almost black with a faint violet cast, fine natural cleft texture, low contrast, "
                              "even soft light, no cracks, no border, no text."),
    "spirit_header": (1088, 1088, "Real photograph inside a huge amethyst geode cave at night: natural purple crystals "
                                  "on both walls, still black water in the middle reflecting them, a few small candles "
                                  "on flat stones at the waterline, faint mist. 24mm lens, long exposure, calm, dark, "
                                  "natural muted colours, upper middle dark and empty. No people, no text, no magic "
                                  "glow."),
}


def main():
    out, names, *rest = sys.argv[1:]
    os.makedirs(out, exist_ok=True)
    for s in PHOTOS if names == "all" else names.split(","):
        w, h, text = PHOTOS[s]
        n = flow(None, text, int(rest[0]) if rest else 7)
        for k in ("img", "big", "enc", "rp", "rn"):
            del n[k]
        n["g"]["inputs"].update(positive=["pos", 0], negative=["neg", 0])
        for k in ("sig", "lat"):
            n[k]["inputs"].update(width=w, height=h)
        run(n, os.path.join(out, s + ".png"))
        print(s, flush=True)


if __name__ == "__main__":
    main()
