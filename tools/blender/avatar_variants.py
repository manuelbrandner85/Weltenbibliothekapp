"""Call avatars: 64 statue figures, 16 per world, one per participant.

Carved statues, never photos of people, so nobody's likeness is suggested. The
app picks one per user from gender and user id (lib/widgets/live/wb_call_avatar.dart).

usage: python tools/blender/avatar_variants.py <out_dir> [name,name] [seed]
Needs a local ComfyUI (127.0.0.1:8188) with FLUX.2 klein 4B. Free, offline.
Writes <out_dir>/avatar_<world>_<nn>.png; convert to 512 px webp for
assets/images/avatars3d/.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import motifs  # noqa: E402

STYLE = ("museum photograph of a statue bust, {figure}, carved from {material}, front view, head and shoulders "
         "fully inside the frame, centred, symmetrical, one head, two shoulders, soft key light from the upper left, "
         "gentle rim light, deep dark background, real stone texture, fine chisel marks, 85mm lens, no text")

# (gender, figure). m/w/d/n: maennlich, weiblich, divers (features of both),
# neutral (no person). The app's WBCallFigures must list the same numbers.
FIGURES = [
    ("n", "a hooded monk with an empty dark hood, no face visible"),
    ("w", "a woman with a thin carved veil over a calm face, eyes closed"),
    ("m", "a king with a simple crown and a calm bearded face, eyes closed"),
    ("w", "a queen with a slim diadem and long braided hair over one shoulder, calm face, eyes closed"),
    ("n", "an owl headed guardian with folded feathers on the shoulders"),
    ("m", "an old sage with long carved beard and closed eyes"),
    ("d", "an androgynous person with soft features, long hair on one side and short cropped hair on the other, "
          "calm face, eyes closed"),
    ("w", "a priestess with long wavy hair and a thin circlet, calm face, eyes closed"),
    ("m", "a philosopher with a laurel wreath and short curly hair, eyes closed"),
    ("d", "an androgynous person with shoulder length hair, a soft jaw and a thin circlet, calm face, eyes closed"),
    ("m", "a knight in a carved chainmail hood, a man with a short beard, calm face with closed eyes"),
    ("w", "a young woman scholar with her hair in a bun, closed eyes, smiling slightly"),
    ("n", "a figure wearing a smooth oval mask without features"),
    ("m", "a young man with short curly hair and a plain headband, calm face, eyes closed"),
    ("w", "an elderly wise woman with fine wrinkles and a shawl over her hair, calm face, eyes closed"),
    ("d", "a person with long braided hair and a short neat beard, gentle face, eyes closed"),
]

MATERIALS = {
    "materie": ["polished blue lapis lazuli with gold veins", "deep blue sodalite stone with white veins",
                "dark blue marble with silver veins"],
    "energie": ["polished purple amethyst stone", "violet fluorite crystal stone",
                "dark obsidian with a purple sheen"],
    "vorhang": ["golden bronze with warm patina", "aged brass with dark recesses", "polished honey amber stone"],
    "ursprung": ["green malachite stone with bands", "pale green jade", "dark green serpentine stone"],
}


def variants():
    out = {}
    for world, mats in MATERIALS.items():
        for i, (_, figure) in enumerate(FIGURES):
            out[f"avatar_{world}_{i + 1:02d}"] = STYLE.format(figure=figure, material=mats[i % len(mats)])
    return out


if __name__ == "__main__":
    target = sys.argv[1]
    all_ = variants()
    want = sys.argv[2].split(",") if len(sys.argv) > 2 and sys.argv[2] else list(all_)
    seed = int(sys.argv[3]) if len(sys.argv) > 3 else 42
    os.makedirs(target, exist_ok=True)
    for name in want:
        motifs.generate(all_[name], seed, 768, 768, os.path.join(target, name + ".png"))
        print(name, flush=True)
