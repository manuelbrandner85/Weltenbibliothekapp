"""Photo pass for the Blender still lifes: FLUX.2 klein 4B (local, free) keeps
the layout of the render and replaces toy-like props with real ones.

usage: python tools/video/photo_pass.py <render_dir> <out_dir> <slug,slug|all> [seed] [base.png]
With base.png all slugs start from that photo (for a main object whose render
stands wrong); its objects are replaced.
Needs a local ComfyUI (127.0.0.1:8188) with flux-2-klein-4b.
"""
import json
import os
import sys
import time
import urllib.parse
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wan_flf import API, get, upload  # noqa: E402

W, H = 832, 1024
LOOK = (
    "Turn this 3D render into a real photograph taken with a full-frame camera and an 85mm lens. {} "
    "Keep the composition, the table and the empty dark lower third. Behind it, out of focus, natural rough "
    "purple amethyst crystals and a dark stone wall. Warm candle light from the left, faint violet evening "
    "light from the right. Moody, calm, natural muted colours, real materials with small wear marks, dust and "
    "fingerprints, soft contact shadows. Correct physics: every object lies flat or stands on a wide base and touches "
    "the table, nothing floats, nothing balances on an edge or a tip. No text, no people, no plastic, no glow effects.")

# what the toy-like parts of each scene really are
PHOTO = {
    "erd_resonanz": "An antique Earth globe on a brass stand, nothing else in front of it.",
    "tages_mantra": "A round polished amethyst disc with a raised brass Om sign standing in a slot of a dark wooden block; keep the sign exactly. A burning beeswax candle and a tumbled amethyst.",
    "bio_rhythmus": "A polished rose quartz heart standing in a slot of a dark wooden block, an old brass hourglass and a small tumbled garnet.",
    "numerologie": "Solid antique brass numerals 1 3 7 standing on the table, an old parchment scroll and a tumbled "
                   "amethyst.",
    "numerologie_quiz": "Replace the singing bowl, cloth, mallet and rod with six large ivory dice with black dots lying on the table beside a closed leather notebook lying flat. No bowl.",
    "alltags_numerologie": "A small old hand-carved wooden model house standing upright, an antique iron key and "
                           "small brass numerals beside it.",
    "beziehungs_numerologie": "A polished rose quartz heart standing in a slot of a dark wooden block, small brass numerals and a tumbled garnet.",
    "archetypen": "Three antique carved wooden theatre masks with different faces hanging on a small dark wooden rack, an old iron key lying flat in front.",
    "archetypen_quiz": "Five old worn cards with dark blue and gold ornament backs lying flat on the table in a fan, a blue glass eye amulet lying flat beside them.",
    "chakren": "Exactly seven polished gemstone spheres lying in a row, from left to right red, orange, yellow, green, light blue, dark blue, and the last one on the right bright purple amethyst. No black sphere.",
    "kabbala": "A small old gnarled olive bonsai tree in a clay bowl, an old parchment scroll and a burning beeswax "
               "candle.",
    "hermetik": "An antique brass hexagram ornament standing in a slot of a dark wooden block, a burning candle and an old leather book lying flat.",
    "reality_check": "An antique brass magnifying glass with a wooden handle lying flat on an old blank sheet of paper, a moonstone beside it.",
    "gematria": "Replace the singing bowl, cloth, mallet and rod with an old parchment sheet lying flat on the table with faded handwritten Hebrew letters, and a short brass ruler lying flat on it. No bowl.",
    "lernreihen": "Replace the singing bowl, cloth, mallet and rod with a stack of three old leather books lying flat on the table, brass reading glasses lying on the top book. No bowl, no hat.",
    "spirit_profil": "A five-pointed star of aged brass mounted on a round wooden base, a tumbled amethyst lying beside it.",
    "tarot": "Remove the crystal ball and its stand. A neat stack of tarot cards with dark blue and gold backs lying flat on the table, one single card lying flat in front of it. No book.",
    "pendel": "A pointed cone-shaped clear quartz pendulum hanging straight down on a thin silver chain, its tip just above the table, two small dark tumbled stones below.",
    "kristalle": "A large raw amethyst cluster, a clear rock crystal point and a milky moonstone.",
    "kristall_foto_ki": "An old 35mm film camera with black leatherette and worn chrome, a raw amethyst and a green "
                        "aventurine beside it.",
    "meditation": "The seated meditating glass figure on the table, nothing to its right. Remove the bead ring.",
    "audio_meditation": "Black leather studio headphones lying flat on the table, a small bronze singing bowl beside them.",
    "aura_quiz": "A large polished amethyst sphere on a brass ring, a small blue lapis and an orange carnelian stone.",
    "epigenetik": "A museum model of a DNA double helix made of brass and glass on a round heavy wooden base, a fresh green leaf lying flat on the table.",
    "frequenzen": "A hand-hammered bronze Tibetan singing bowl on a small cushion, its wooden mallet lying flat on the table. Nothing else on the table.",
    "akasha_chronik": "A very old thick book lying wide open in the middle, two curved blank yellowed pages, a small brass key on it.",
    "mantras": "A sandalwood mala with a red tassel lying in a loose circle, a burning candle and a small amethyst "
               "disc with a brass Om sign.",
    "mantra_guide": "A round polished amethyst disc with a raised brass Om sign standing in a slot of a dark wooden block; keep the sign exactly. An old leather book lying flat and a white lotus flower.",
    "mantra_praxis": "A sandalwood mala with a red tassel lying over the rim of a bronze singing bowl, a tumbled "
                     "amethyst.",
    "heilige_geometrie": "An antique brass hexagram ornament standing in a slot of a dark wooden block, a brass drawing compass lying flat and a moonstone.",
    "animierte_geometrie": "A cut and polished ammonite fossil showing its spiral chambers, a brass drawing compass "
                           "beside it.",
    "erdung": "Three rough natural stones with moss stacked on dark soil, a fresh fern leaf beside them.",
    "transformation": "A real white and pink lotus flower in a dark bowl of water, an old hourglass beside it.",
    "vor_nach_foto": "An old 35mm film camera with black leatherette and worn chrome, an old hourglass beside it.",
    "heilige_symbole": "Replace the singing bowl, cloth, mallet and rod with a round black and white yin yang stone disc lying flat on the table and a brass ankh cross lying flat beside it. No bowl.",
    "yoga": "A rolled cotton yoga mat with a strap, a fresh lotus flower and a small clear quartz figurine sitting in "
            "meditation.",
    "goetter_orakel": "A small weathered white marble model of a Greek temple standing firmly, a burning candle and a lotus flower lying beside it.",
    "goetter_dialog": "A weathered white marble bust of a bearded Greek god with shoulders on a small pedestal, a burning oil lamp.",
    "traumdeutung": "A moon globe on a brass ring, an old leather notebook and a blue lapis stone.",
    "traum_muster": "A clear crystal ball on an ornate brass stand, a small moon globe and a tumbled amethyst.",
    "koerperscan": "A small clear quartz figurine of a person sitting in meditation, a garnet and a lapis stone.",
    "audio_koerperscan": "A vintage chrome studio microphone on a small stand, a small clear quartz meditation "
                         "figurine beside it.",
    "stammbaum": "A small old gnarled bonsai tree in a clay bowl, an old leather family album and an iron key.",
    "tarot_orakel": "A clear crystal ball on a brass stand, in front of it three old tarot cards with dark blue and gold ornament backs lying flat side by side.",
    "tarot_lexikon": "A thick antique leather book with worn gilded edges, a stack of old cards with dark blue and "
                     "gold backs beside it, a citrine.",
    "ahnenarbeit": "A thick burning beeswax candle with wax drips, an old parchment scroll and a dried oak twig.",
    "schamanen_reise": "Replace the singing bowl, cloth and mallet with a large round shaman frame drum, pale rawhide skin, lying flat on the table, a brown feather lying beside it. No bowl, no book.",
    "trommel_timer": "Replace the singing bowl, cloth and mallet with a djembe drum of carved wood with rope lacing and pale rawhide skin standing upright on the table, an old hourglass standing beside it. No bowl, no book.",
    "horoskop_lexikon": "A brass armillary sphere on a wooden base, an old leather book lying flat in front of it.",
    "human_design": "Replace the singing bowl, cloth, mallet and rod with a flat dark slate plate lying on the table, nine small polished gemstones lying on it in three rows of three. No bowl.",
    "hd_lexikon": "A thick antique leather book with worn gilded edges, a row of small polished gemstones in "
                  "different colours lying in front of it.",
    "kristall_finder": "A cluster of clear rock crystal points lying on the table, an antique brass magnifying glass lying flat in front of it, a green fluorite.",
    "kristall_kombi": "A raw amethyst cluster, a black tourmaline and an orange carnelian lying close together.",
    "geburtsstein": "A small open velvet ring box with a golden ring with a deep blue sapphire inside, a raw ruby and a raw emerald lying beside it.",
    "meine_kristalle": "An open shallow wooden box with nine compartments, a different small raw mineral in each.",
    "affirmationen": "A hand-beaten golden brass sun ornament standing on the table, a citrine and a white lotus "
                     "flower.",
    "voice_affirmation": "A vintage chrome studio microphone on a small stand, a polished rose quartz heart beside "
                         "it.",
    "biorhythmus_chart": "Four clear rock crystal columns of rising height on a slate base, an old hourglass beside "
                         "them.",
    "biorhythmus_kompat": "Two plain heavy silver rings lying flat on a slate tile, one partly on top of the other, a small rose quartz pebble.",
    "biometrie": "A polished rose quartz heart lying on slate, in front of it one vintage doctor's stethoscope with a single chest piece and black rubber tube.",
    "i_ging": "Exactly three old Chinese bronze coins with square holes and green patina lying on leather.",
    "spirit_recherche": "A clear crystal ball on an ornate brass stand, an old leather book and an antique brass "
                        "magnifying glass.",
    # the sign must survive exactly, only the surface becomes real
    "mondphasen": "Three moon globes of different size, each resting in a brass ring.",
    "mondkalender": "A moon globe resting in a brass ring, an old hourglass and a moonstone.",
    "geburtshoroskop": "A brass-rimmed lapis medallion standing in a slot of a dark wooden block; keep its golden sign exactly as it is. Small globes of Venus and Mars in brass rings.",
    "synastrie": "Two brass-rimmed stone medallions, each standing in a slot of a dark wooden block; keep their golden signs exactly as they are.",
    "runen_orakel": "Remove the smallest rune stone on the left. Keep the large rune stone and the right rune stone exactly as they are.",
    "galdr": "Natural river pebbles, each standing in a slot of a dark wooden block; keep the golden rune on each exactly as it is. A burning beeswax candle.",
    "bind_rune": "Natural river pebbles, each standing in a slot of a dark wooden block; keep the golden rune on each exactly as it is. A short silver chain lying flat.",
    "planeten": "An antique brass orrery on a wooden base, small stone planets on brass arms, one planet with a ring.",
}


def flow(image, prompt, seed):
    n = {}

    def add(i, cls, **inp):
        n[i] = {"class_type": cls, "inputs": inp}

    add("unet", "UNETLoader", unet_name="flux-2-klein-4b.safetensors", weight_dtype="default")
    add("clip", "CLIPLoader", clip_name="qwen_3_4b.safetensors", type="flux2")
    add("vae", "VAELoader", vae_name="flux2-vae.safetensors")
    add("img", "LoadImage", image=image)
    add("big", "ImageScale", image=["img", 0], upscale_method="lanczos", width=W, height=H, crop="center")
    add("enc", "VAEEncode", pixels=["big", 0], vae=["vae", 0])
    add("pos", "CLIPTextEncode", clip=["clip", 0], text=prompt)
    add("neg", "ConditioningZeroOut", conditioning=["pos", 0])
    add("rp", "ReferenceLatent", conditioning=["pos", 0], latent=["enc", 0])
    add("rn", "ReferenceLatent", conditioning=["neg", 0], latent=["enc", 0])
    add("g", "CFGGuider", model=["unet", 0], positive=["rp", 0], negative=["rn", 0], cfg=1.0)
    add("noise", "RandomNoise", noise_seed=seed)
    add("smp", "KSamplerSelect", sampler_name="euler")
    add("sig", "Flux2Scheduler", steps=6, width=W, height=H)
    add("lat", "EmptyFlux2LatentImage", width=W, height=H, batch_size=1)
    add("s", "SamplerCustomAdvanced", noise=["noise", 0], guider=["g", 0], sampler=["smp", 0], sigmas=["sig", 0],
        latent_image=["lat", 0])
    add("dec", "VAEDecode", samples=["s", 0], vae=["vae", 0])
    add("out", "PreviewImage", images=["dec", 0])
    return n


def run(graph, path):
    req = urllib.request.Request(API + "/prompt", json.dumps({"prompt": graph}).encode(),
                                 {"Content-Type": "application/json"})
    try:
        pid = json.loads(urllib.request.urlopen(req, timeout=60).read())["prompt_id"]
    except urllib.error.HTTPError as e:
        raise SystemExit(e.read().decode()[:2000])
    while True:
        h = json.loads(get("/history/" + pid)).get(pid)
        if h and h["status"]["completed"]:
            break
        if h and h["status"]["status_str"] == "error":
            raise SystemExit(json.dumps(h["status"])[-2000:])
        time.sleep(0.5)
    im = h["outputs"]["out"]["images"][0]
    with open(path, "wb") as f:
        f.write(get("/view?" + urllib.parse.urlencode(im)))


def main():
    src, out, names, *rest = sys.argv[1:]
    os.makedirs(out, exist_ok=True)
    base = rest[1] if len(rest) > 1 else None
    for s in PHOTO if names == "all" else names.split(","):
        text = ("Remove all objects from the table and show instead: " if base else "") + PHOTO[s]
        run(flow(upload(base or os.path.join(src, s + ".png")), LOOK.format(text), int(rest[0]) if rest else 7),
            os.path.join(out, s + ".png"))
        print(s, flush=True)


if __name__ == "__main__":
    main()
