"""Photos of the welcome tour and the update notes (assets/images/intro),
made with the same local model as tool_photos.py.

usage: python tools/video/intro_photos.py <out_dir> <name,name|all> [seed]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import photo_pass  # noqa: E402
from photo_pass import flow, run  # noqa: E402

LOOK = ("Real photograph, full-frame camera, 35mm lens. {} Moody, calm, natural muted colours, real materials with "
        "wear marks and dust, soft contact shadows. Correct physics: every object lies flat or stands on a wide base, "
        "nothing floats or balances. No readable text, no people, no logos, no glow effects, no fantasy.")

PHOTOS = {
    "intro_halle": "Interior of a grand old library hall at night seen from the entrance, tall dark oak shelves full of "
                   "old leather books on both sides reaching the ceiling, a long oak reading table in the middle with one "
                   "lit brass desk lamp standing on it, warm lamp light, the far end of the hall fading into darkness, "
                   "the lower third is the dark wooden floor.",
    "intro_daten": "A closed old brown leather journal lying flat on a dark wooden desk, a small brass clasp lock closed "
                   "across its edge, a small brass key lying flat beside it, one warm desk lamp from the left, the "
                   "lower third is the dark empty desk.",
    "intro_neu": "A folded cream paper letter lying flat on a dark wooden desk, closed with a dark red wax seal, a dark fountain pen "
                 "lying flat beside it, one warm desk lamp from the left, the lower third is the dark "
                 "empty desk.",
}


def main():
    out, names, *rest = sys.argv[1:]
    os.makedirs(out, exist_ok=True)
    for s in PHOTOS if names == "all" else names.split(","):
        n = flow(None, LOOK.format(PHOTOS[s]), int(rest[0]) if rest else 7)
        for k in ("img", "big", "enc", "rp", "rn"):
            del n[k]
        n["g"]["inputs"].update(positive=["pos", 0], negative=["neg", 0])
        run(n, os.path.join(out, s + ".png"))
        print(s, flush=True)


if __name__ == "__main__":
    main()
