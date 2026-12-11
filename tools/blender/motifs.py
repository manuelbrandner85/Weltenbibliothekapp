"""Motif photos for the cabochon icons and tarot cards (plain python).

usage: python tools/blender/motifs.py <out_dir> [slug,slug]
Needs a local ComfyUI (127.0.0.1:8188) with FLUX.2 klein 4B. Free, offline.
CABOCHONS: slug -> (emojis, motif). TAROT: card id -> motif.
"""
import json
import os
import sys
import time
import urllib.parse
import urllib.request

PHOTO = ("award winning wildlife portrait photograph, {}, centred, fills the frame, soft warm rim light, "
         "deep dark background, natural detail, 85mm lens")
THING = ("studio product photograph, {}, single object, centred, fills the frame, soft key light, "
         "deep dark background, real materials, fine detail, 85mm macro lens, no text")
CARD = ("cinematic film still, {}, centred full composition, portrait format, natural light, real fabric and "
        "skin texture, muted rich colours, 50mm lens, medieval mystical atmosphere, no text, no frame")

ANIMALS = {
    "deer": ("🦌", "majestic red deer stag head with full antlers"), "wolf": ("🐺", "grey wolf face looking at the camera"),
    "turtle": ("🐢", "sea turtle seen from the front swimming"), "eagle": ("🦅", "golden eagle head in profile"),
    "owl": ("🦉", "eagle owl face with orange eyes"), "bear": ("🐻", "brown bear face"),
    "snake": ("🐍", "green tree python coiled, head in the middle"), "horse": ("🐎🐴", "brown horse head, mane in the wind"),
    "lion": ("🦁", "male lion face with full mane"), "tiger": ("🐯🐅", "bengal tiger face"),
    "elephant": ("🐘", "african elephant head from the front with tusks"), "fox": ("🦊", "red fox face"),
    "bird": ("🐦", "european robin perched"), "dolphin": ("🐬", "bottlenose dolphin leaping out of water"),
    "whale": ("🐋🐳", "humpback whale breaching out of the ocean, side view, white water splash"), "scorpion": ("🦂", "black scorpion seen from above, tail raised"),
    "spider": ("🕷🕸", "garden orb weaver spider in its web"), "bee": ("🐝", "honey bee on a yellow flower, macro"),
    "raccoon": ("🦝", "raccoon face"), "duck": ("🦆", "mallard drake swimming"), "hedgehog": ("🦔", "hedgehog from the front"),
    "rabbit": ("🐇🐰", "wild hare sitting, ears up"), "fish": ("🐟🐠", "golden koi fish from above in dark water"),
    "cat": ("🐈🐱", "black cat face with green eyes"), "dog": ("🐕🐶", "shepherd dog face"), "camel": ("🐪🐫", "camel head"),
    "frog": ("🐸", "green tree frog on a leaf"), "raven": ("🐦‍⬛", "black raven head in profile"),
    "butterfly": ("🦋", "blue morpho butterfly, wings fully open, seen from above"), "paw": ("🐾", "one animal paw print in wet dark sand, from above, clear four toes and pad"),
    "dove": ("🕊", "white dove in flight, wings spread"), "beetle": ("🪲🐞", "metallic green gold scarab beetle from above, macro"),
    "dragon": ("🐉🐲", "bronze dragon head statue with fine scales"), "unicorn": ("🦄", "white unicorn horse head with one spiral horn"),
    "crow_feather": ("🪶", "single brown eagle feather, upright"),
}
THINGS = {
    "community": ("👥", "three small carved walnut wood figurines standing close together side by side, simple rounded heads, smooth bodies"),
    "person": ("👤", "one small carved walnut wood figurine standing, simple rounded head and shoulders, smooth body"),
    "hamsa": ("🪬", "hand of fatima, flat symmetrical open silver hand ornament, three long fingers upright and two curled thumbs at the sides, blue evil eye in the palm, wall ornament"),
    "masks": ("🎭", "two venetian theatre masks, one smiling, one sad, gold and ivory"),
    "wand": ("🪄", "carved wooden magic wand with a glowing tip, diagonal"), "crown": ("👑", "royal gold crown with red velvet and jewels"),
    "skull": ("💀☠", "aged human skull from the front"), "devil_mask": ("😈👿", "carved dark red horned devil mask"),
    "tower": ("🗼🏰", "old round stone tower struck by warm light at dusk"), "horn": ("📯", "coiled circular brass french hunting horn with wide bell"),
    "sunrise": ("🌅🌄", "landscape, golden sunrise behind mountain ridges, sun in the middle, glowing orange sky"), "ferris": ("🎡🎰", "antique wooden wheel of fortune with brass fittings"),
    "menorah": ("🕎", "brass menorah with seven lit candles"), "hammer": ("🔨", "old blacksmith hammer"),
    "trophy": ("🏆", "golden trophy cup with two handles"), "target": ("🎯", "archery target with an arrow in the centre"),
    "megaphone": ("📣📢", "handheld red and white cone megaphone, side view"), "palette": ("🎨", "wooden painter palette with oil colours and a brush"),
    "gamepad": ("🎮🕹", "dark game controller"), "lock": ("🔐🔒", "antique brass padlock with its key"),
    "microscope": ("🔬", "antique brass microscope"), "quill": ("✍🖋✒", "white feather quill writing on parchment"),
    "medal_gold": ("🥇🏅", "round gold medal with blank polished face on a red ribbon"), "medal_silver": ("🥈", "round silver medal with blank polished face on a blue ribbon"),
    "medal_bronze": ("🥉", "round bronze medal with blank polished face on a green ribbon"), "order": ("🎖", "military order star medal, gold, on a ribbon"),
    "globe": ("🌐", "antique glass globe with brass meridian"), "detective": ("🕵", "large brass magnifying glass leaning on a brown tweed deerstalker hat"),
    "satellite_dish": ("📡", "large radio telescope dish at night"), "laptop": ("💻🖥", "open laptop, screen glowing soft blue"),
    "church": ("⛪", "small stone chapel at dusk, lit windows"), "ufo": ("🛸", "metallic flying saucer hovering with soft light underneath"),
    "wind": ("🌬💨", "thin white mist swirling in a spiral"), "mirror": ("🪞", "antique oval hand mirror with silver frame"),
    "dna_heart": ("🫀", "anatomical heart model in polished red glass"), "shield": ("🛡", "medieval round steel shield with brass boss"),
    "bow": ("🏹", "curved recurve archery bow with taut string and one arrow nocked across it, side view, full bow visible"), "bulb": ("💡", "glowing filament light bulb"), "rocket": ("🚀", "space rocket launching, bright flame"),
    "mountain": ("⛰🏔🗻", "snowy mountain peak at golden hour"), "moai": ("🗿", "moai stone head of easter island"),
    "tulip": ("🌷", "pink tulip with water drops"), "rose": ("🌹🥀", "dark red rose with dew"), "sunflower": ("🌻🌼", "sunflower head from the front"),
    "mushroom": ("🍄", "red fly agaric mushroom in moss"), "volcano": ("🌋", "erupting volcano at night"), "gear": ("⚙", "brass clockwork gears"),
    "pyramid": ("🔺", "great pyramid of giza at sunset, seen straight on"), "comet": ("☄", "bright comet with long tail in the night sky"),
    "anchor": ("⚓", "old iron ship anchor"), "vase": ("🏺⚱", "ancient greek amphora, black and terracotta"), "newspaper": ("📰🗞", "rolled old newspaper tied with string"),
    "film": ("🎬🎥🎞", "old metal 35mm film reel with a strip of film"), "violin": ("🎻🎼", "violin scroll and strings, warm varnish"), "guitar": ("🎸", "acoustic guitar body"),
    "pill": ("💊", "red and white medicine capsule"), "syringe": ("💉", "glass syringe"), "flask": ("⚗🧪", "alchemist glass flask with glowing blue liquid"),
    "herbs": ("🌾", "golden ears of wheat bundle"), "apple": ("🍎", "red apple with a leaf"), "tea": ("🍵☕", "ceramic cup of green tea, steam"),
    "gift": ("🎁", "gift box wrapped in dark paper with gold ribbon"), "calendar_dial": ("📅📆🗓", "antique brass perpetual calendar dial"),
    "clock": ("⏰🕰⌚", "antique brass pocket watch"), "bell": ("🛎", "brass desk bell"), "snowflake": ("❄", "single snow crystal, macro"),
    "rainbow_cloud": ("☁🌥⛅", "single white cumulus cloud in a deep blue sky"), "storm": ("⛈🌩🌪", "storm cloud with lightning"),
    "dagger": ("🗡🔪", "ornate medieval dagger, upright"), "sword_hands": ("🤺", "knight helmet of polished steel"), "gemstone_blue": ("💠", "blue brilliant cut sapphire"),
}
CABOCHONS = {k: (v[0], PHOTO.format(v[1])) for k, v in ANIMALS.items()}
CABOCHONS.update({k: (v[0], THING.format(v[1])) for k, v in THINGS.items()})
CABOCHONS["sunrise"] = (THINGS["sunrise"][0], "landscape photograph, golden sun rising over misty mountain ridges, "
                        "sun in the centre, glowing orange sky, telephoto lens")

MAJOR = [
    "a young wanderer in colourful travel clothes stepping towards a cliff edge, small white dog beside, bundle on a stick, bright morning sky",
    "a magician in red robe at a wooden table with a staff, a chalice, a sword and a gold coin, one arm raised with a wand",
    "a veiled priestess in blue robe seated between a black and a white pillar, crescent moon at her feet, scroll in her lap",
    "a crowned empress in a flowing floral dress seated in a wheat field, forest behind",
    "a bearded emperor in armour and red cloak on a stone throne carved with ram heads, mountains behind",
    "an old hierophant in ceremonial robe with triple crown staff blessing two kneeling monks in a temple",
    "a couple in love holding hands in a blooming garden, radiant sun and an angel figure in the clouds above",
    "a warrior in armour standing in a chariot drawn by one black and one white horse",
    "a gentle woman in white dress calmly touching the head of a lion, meadow at sunset",
    "an old hermit in grey cloak on a snowy mountain holding a lantern with glowing light",
    "a giant ancient golden wheel of fortune floating in stormy clouds, a sphinx statue on top",
    "a stern judge woman in red robe on a throne holding an upright sword and a pair of scales",
    "a serene man hanging upside down by one foot from a living wooden beam, soft halo of light around his head",
    "a skeleton knight in black armour riding a white horse, rising sun between two towers on the horizon",
    "an angel with large wings standing with one foot in a stream, pouring water between two golden cups",
    "a horned devil figure in a dark cave on a black pedestal, torch light, loose chains hanging",
    "a tall stone tower struck by lightning at night, flames from the windows, crown falling from the top",
    "a woman in a thin white robe kneeling at a pond pouring water from two jugs, one huge bright star among small stars",
    "a full moon over a path between two towers, a dog and a wolf howling, a crayfish crawling out of a pond",
    "a radiant sun over a wall of sunflowers, a happy child in a red tunic riding a white horse",
    "an angel in the clouds blowing a golden trumpet, people in grey robes rising with open arms",
    "a dancer wrapped in a violet scarf floating inside a large green laurel wreath, starry sky",
]
SUIT = {"wands": ("wooden staff with fresh green leaves", "red and orange", "desert"),
        "cups": ("golden chalice", "blue and silver", "sea shore"),
        "swords": ("long steel sword", "grey and pale blue", "windy cloudy hills"),
        "pentacles": ("large golden coin with a five pointed star", "green and brown", "fertile vineyard")}
TAROT = {f"major_{i}": CARD.format(m) for i, m in enumerate(MAJOR)}
for _s, (_o, _c, _l) in SUIT.items():
    TAROT[f"{_s}_1"] = CARD.format(f"a hand emerging from glowing clouds holding one {_o}, {_l} below")
    for _n, _who in ((11, "a young page standing and"), (12, "a knight in armour on a horse"),
                     (13, "a crowned queen on a throne"), (14, "a crowned bearded king on a throne")):
        TAROT[f"{_s}_{_n}"] = CARD.format(f"{_who} holding one {_o}, clothes in {_c}, {_l}")

API = "http://127.0.0.1:8188"


def flow(prompt, seed, w, h):
    n = lambda c, **i: {"class_type": c, "inputs": i}  # noqa: E731
    return {
        "1": n("UNETLoader", unet_name="flux-2-klein-4b.safetensors", weight_dtype="default"),
        "2": n("CLIPLoader", clip_name="qwen_3_4b.safetensors", type="flux2", device="default"),
        "3": n("VAELoader", vae_name="flux2-vae.safetensors"),
        "4": n("CLIPTextEncode", text=prompt, clip=["2", 0]),
        "5": n("EmptyFlux2LatentImage", width=w, height=h, batch_size=1),
        "6": n("Flux2Scheduler", steps=4, width=w, height=h),
        "7": n("RandomNoise", noise_seed=seed), "8": n("KSamplerSelect", sampler_name="euler"),
        "9": n("CFGGuider", model=["1", 0], positive=["4", 0], negative=["10", 0], cfg=1.0),
        "10": n("ConditioningZeroOut", conditioning=["4", 0]),
        "11": n("SamplerCustomAdvanced", noise=["7", 0], guider=["9", 0], sampler=["8", 0], sigmas=["6", 0],
                latent_image=["5", 0]),
        "12": n("VAEDecode", samples=["11", 0], vae=["3", 0]),
        # PreviewImage keeps the picture in ComfyUI's temp folder only
        "30": n("PreviewImage", images=["12", 0])}


def get(path):
    with urllib.request.urlopen(API + path, timeout=60) as r:
        return r.read()


def generate(prompt, seed, w, h, out):
    req = urllib.request.Request(API + "/prompt", json.dumps({"prompt": flow(prompt, seed, w, h)}).encode(),
                                 {"Content-Type": "application/json"})
    pid = json.loads(urllib.request.urlopen(req, timeout=60).read())["prompt_id"]
    for _ in range(600):
        h_ = json.loads(get("/history/" + pid))
        if pid in h_ and h_[pid].get("outputs"):
            im = h_[pid]["outputs"]["30"]["images"][0]
            with open(out, "wb") as f:
                f.write(get("/view?" + urllib.parse.urlencode(im)))
            return
        if pid in h_ and h_[pid]["status"]["status_str"] == "error":
            raise RuntimeError(h_[pid]["status"])
        time.sleep(0.3)
    raise TimeoutError(out)


# call avatars (avatar.py): a statue, so nobody's likeness is suggested
BUST = ("museum photograph, smooth faceless hooded statue bust carved from polished {}, front view, head and "
        "shoulders, centred, fills the frame, dark empty hood, soft key light, deep dark background, 85mm lens, no text")
AVATARS = {
    "avatar_materie": BUST.format("blue lapis lazuli with gold veins"),
    "avatar_energie": BUST.format("purple amethyst stone"),
    "avatar_vorhang": BUST.format("golden bronze"),
    "avatar_ursprung": BUST.format("green malachite and jade stone"),
}


if __name__ == "__main__":
    out = sys.argv[1]
    want = sys.argv[2].split(",") if len(sys.argv) > 2 else list(CABOCHONS) + list(TAROT) + list(AVATARS)
    seed = int(sys.argv[3]) if len(sys.argv) > 3 else 42
    os.makedirs(out, exist_ok=True)
    for s in want:
        card = s in TAROT
        generate(TAROT[s] if card else AVATARS.get(s) or CABOCHONS[s][1], seed, 832 if card else 768, 1152 if card else 768,
                 os.path.join(out, s + ".png"))
        print(s, flush=True)
