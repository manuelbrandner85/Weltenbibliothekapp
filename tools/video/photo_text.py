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
    "slab_basalt": (1088, 512, "Flat macro photograph straight from above of a dark honed basalt slab filling the whole frame, almost black with a faint cool blue cast, fine natural pores, low contrast, even soft light, no border, no text."),
    "slab_lapis": (1024, 512, "Extreme close-up photograph of a polished flat lapis lazuli slab filling the whole frame, deep muted blue, few thin golden pyrite specks, soft cloudy zones, low contrast, even soft light, no border, no text."),
    "slab_velvet": (1088, 512, "Flat macro photograph straight from above of dark wine red velvet cloth lying smooth filling the whole frame, very dark bordeaux, fine dense pile, only faint soft waves, low contrast, even soft light, no border, no text."),
    "slab_bronze": (1024, 512, "Extreme close-up photograph of a hand-hammered plate of old dark bronze filling the whole frame, warm brown gold, soft patina, very shallow hammer marks, low contrast, even soft light, no border, no text."),
    "slab_wood": (1088, 512, "Flat macro photograph straight from above of one very old dark oak board filling the whole frame, nearly black brown, fine weathered grain along the width, tiny traces of green moss in the grain, no gaps, no nails, low contrast, even soft light, no border, no text."),
    "slab_malachite": (1024, 512, "Extreme close-up photograph of a polished flat malachite slab filling the whole frame, deep muted green, soft natural banding, low contrast, even soft light, no border, no text."),
    "slab_leather": (1088, 512, "Flat macro photograph straight from above of old dark brown book leather filling the whole frame, nearly black brown, fine grain, lightly worn, low contrast, even soft light, no border, no text."),
    "slab_tigereye": (1024, 512, "Extreme close-up photograph of a polished flat smoky quartz slab filling the whole frame, dark warm brown, translucent, soft cloudy zones, low contrast, even soft light, no border, no text."),
    "scene_wood": (832, 1088, "Photograph straight from above of an old dark walnut table top filling the whole frame, fine grain, worn varnish, a few soft scratches, warm candle light falling in from the upper left, dark lower corners, empty table, no objects, no text."),
    "scene_leather": (832, 1088, "Photograph straight from above of a dark brown tanned hide spread flat filling the whole frame, natural creases, soft worn suede, warm fire light falling in from the upper left, dark lower corners, empty, no objects, no text."),
    "scene_brass": (1024, 1024, "Photograph exactly from above of one blank round antique brass disc filling the frame edge to edge on a black background, perfectly circular, plain flat centre, one thin raised rim, aged dark patina, fine circular brushing, soft warm light from the upper left. No engraving, no text, no hole."),
    "scene_stone": (832, 1024, "Photograph exactly from above of one single flat smooth oval river pebble on a pure black background, whole stone visible and upright, matt dark grey-brown basalt, very fine grain, worn round edges, soft warm light from the upper left, blank, no text, no veins, nothing else."),
    "board_cork": (1024, 1024, "Flat photograph exactly from the front of an natural cork sheet filling the whole frame, muted brown pressed cork granules of mixed sizes with dark flecks, completely even soft light, low contrast, no frame, no border, no pins, no paper, no text."),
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
