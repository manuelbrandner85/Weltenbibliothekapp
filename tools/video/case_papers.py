"""Papers for the walls of the Kaninchenbau (tools/blender/burrow.py): typed
files with blacked-out lines, ledgers, clippings, maps, diagrams and prints.
All contents are invented; no real person, company or document.

usage: python tools/video/case_papers.py <out_dir> [photos]
"photos" first makes the prints with the local model (see photo_pass.py).
"""
import os
import random
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

F = "C:/Windows/Fonts/"
SHOT = ("Grainy black and white 35mm surveillance photograph from the 1970s, long lens, natural contrast, slightly soft. "
        "{} No readable text, no recognisable faces, no logos.")
PRINTS = {
    "umschlag": "Close-up of two hands in dark suit sleeves passing a thick closed envelope over a cafe table.",
    "limousine": "A black limousine parked at night in front of a stone government building, wet street.",
    "treffen": "Two men in long coats seen from behind walking side by side in an empty park in fog.",
    "bunker": "A heavy closed steel bunker door in a concrete hillside with a narrow road.",
    "antennen": "Three large parabolic radar dishes standing on a bare hill under a cloudy sky.",
    "tresor": "A long bank vault corridor with rows of closed safe deposit boxes.",
    "hafen": "Wooden crates being loaded from a truck onto a cargo ship at night, figures far away.",
    "luftbild": "Vertical aerial reconnaissance photograph of a remote airfield with a runway, hangars and roads.",
    "konferenz": "A long empty conference table in a dark panelled room, leather chairs, closed folders on the table.",
    "tonband": "A reel-to-reel tape recorder with headphones on a table beside a window with closed blinds.",
}
WORDS = ("der Vorgang wurde nach Rücksprache mit der Abteilung an die zweite Stelle übergeben und dort ohne weitere Prüfung "
         "abgelegt die Zahlung erfolgte in drei Teilen über ein Konto im Ausland das Treffen fand am Abend statt anwesend "
         "waren vier Personen ein Protokoll wurde nicht geführt die Unterlagen sind nach Ablauf der Frist zu vernichten "
         "eine Kopie verbleibt im Archiv Rückfragen sind mündlich zu klären der Bericht widerspricht der öffentlichen "
         "Darstellung in wesentlichen Punkten die Quelle gilt als zuverlässig").split()


def font(n, s):
    return ImageFont.truetype(F + n, s)


def paper(w, h, tone, rnd):
    im = Image.new("RGB", (w, h), tone)
    n = Image.effect_noise((w // 5, h // 5), 34).resize((w, h), Image.BICUBIC).filter(ImageFilter.GaussianBlur(5))
    im = ImageChops.multiply(im, Image.merge("RGB", [n.point(lambda v: min(255, 150 + v * 3 // 4))] * 3))
    d = ImageDraw.Draw(im, "RGBA")
    for p in (1 / 3, 2 / 3):  # folds
        y = int(h * p) + rnd.randint(-4, 4)
        d.line([(0, y), (w, y + rnd.randint(-3, 3))], fill=(60, 45, 25, 60), width=2)
        d.line([(0, y + 2), (w, y + 2)], fill=(255, 255, 245, 60), width=2)
    return im


def aged(im, rnd):
    w, h = im.size
    m = Image.new("L", (w, h), 0)
    ImageDraw.Draw(m).rectangle([22, 22, w - 22, h - 22], fill=255)
    m = m.filter(ImageFilter.GaussianBlur(26))
    dark = ImageChops.multiply(im, Image.new("RGB", (w, h), (196, 168, 122)))
    im = Image.composite(im, dark, m)
    if rnd.random() < .3:  # coffee ring
        o = Image.new("RGBA", (w, h))
        x, y, r = rnd.randint(0, w), rnd.randint(h // 2, h), rnd.randint(90, 130)
        ImageDraw.Draw(o).ellipse([x - r, y - r, x + r, y + r], outline=(92, 58, 24, 110), width=7)
        o = o.filter(ImageFilter.GaussianBlur(1.6))
        im.paste(o, (0, 0), o)
    return im


def lines(rnd, n, width):
    k, out = rnd.randrange(len(WORDS)), []
    for _ in range(n):
        s = ""
        while len(s) < width:
            s += WORDS[k % len(WORDS)] + " "
            k += 1
        out.append(s[:width].rstrip())
    return out


def stamp(im, text, rnd, color=(140, 22, 20)):
    f = font("courbd.ttf", 54)
    b = f.getbbox(text)
    s = Image.new("L", (b[2] + 50, b[3] + 44), 0)
    d = ImageDraw.Draw(s)
    d.rectangle([4, 4, s.width - 5, s.height - 5], outline=255, width=6)
    d.text((25, 18), text, font=f, fill=255)
    worn = Image.effect_noise(s.size, 90).filter(ImageFilter.GaussianBlur(1.3)).point(lambda v: 225 if v > 112 else 70)
    s = ImageChops.multiply(s, worn).rotate(rnd.uniform(-14, 14), expand=True, resample=Image.BICUBIC)
    im.paste(Image.new("RGB", s.size, color), (rnd.randint(40, max(41, im.width - s.width - 20)),
                                               rnd.randint(im.height // 2, im.height - s.height - 60)), s)


def typed(rnd, mark):
    im = paper(720, 1018, rnd.choice([(232, 220, 190), (224, 212, 184), (238, 230, 206)]), rnd)
    d = ImageDraw.Draw(im)
    f, b = font("cour.ttf", 23), font("courbd.ttf", 27)
    d.text((70, 60), f"AKTE {rnd.randint(11, 98)}/{rnd.randint(100, 999)}", font=b, fill=(30, 26, 24))
    d.text((470, 64), f"Blatt {rnd.randint(2, 40)}", font=f, fill=(44, 38, 34))
    y = 150
    for t in lines(rnd, 25, 40):
        if rnd.random() < .12:
            y += 31
            continue
        for dx in (0, 1):
            d.text((70 + dx, y + rnd.choice((0, 0, 1))), t, font=f, fill=(40, 34, 32))
        if rnd.random() < .36:
            a = rnd.randint(0, 22)
            e = min(len(t), a + rnd.randint(7, 24))
            d.rectangle([70 + a * 13.8, y - 1, 70 + e * 13.8, y + 25], fill=(14, 13, 13))
        y += 31
    stamp(im, mark, rnd)
    return aged(im, rnd)


def ledger(rnd):
    im = paper(720, 1018, (214, 216, 190), rnd)
    d = ImageDraw.Draw(im)
    f = font("cour.ttf", 22)
    for i in range(29):
        y = 120 + i * 30
        d.line([(40, y), (680, y)], fill=(120, 140, 130), width=1)
        if i < 28:
            d.text((52, y + 5), f"{rnd.randint(1, 28):02d}.{rnd.randint(1, 12):02d}.   Konto {rnd.randint(100, 999)}   "
                                f"{rnd.randint(10, 990)}.{rnd.choice(('000', '500', '250'))},-", font=f, fill=(34, 38, 60))
    for x in (40, 160, 390, 680):
        d.line([(x, 120), (x, 960)], fill=(150, 70, 60), width=2)
    for _ in range(2):
        y = 120 + rnd.randint(3, 24) * 30
        d.ellipse([370, y - 12, 660, y + 44], outline=(165, 20, 18), width=5)
    d.text((44, 60), "ÜBERWEISUNGEN", font=font("courbd.ttf", 32), fill=(30, 26, 24))
    return aged(im, rnd)


def clipping(rnd, head):
    im = paper(760, 900, (212, 200, 170), rnd)
    d = ImageDraw.Draw(im)
    y = 40
    for t in head.split("|"):
        d.text((40, y), t, font=font("georgiab.ttf", 66), fill=(26, 24, 22))
        y += 78
    d.line([(40, y + 12), (720, y + 12)], fill=(40, 36, 32), width=3)
    f = font("georgia.ttf", 19)
    for c in range(3):
        for i, t in enumerate(lines(rnd, (860 - y) // 25, 23)):
            d.text((40 + c * 232, y + 34 + i * 25), t, font=f, fill=(52, 48, 44))
    x, yy = 40 + rnd.randint(0, 2) * 232, rnd.randint(y + 60, 700)
    d.rectangle([x - 8, yy, x + 214, yy + 108], outline=(165, 20, 18), width=5)
    return aged(im, rnd)


def chart(rnd):
    """Who paid whom: boxes without names, arrows, question marks."""
    im = paper(1018, 720, (228, 222, 204), rnd)
    d = ImageDraw.Draw(im)
    f = font("segoepr.ttf", 30)
    names = ["Stiftung", "Bank", "Verlag", "Ministerium", "Firma A", "Firma B", "Institut", "Konto 417", "Quelle ?"]
    rnd.shuffle(names)
    pos = [(60 + (i % 3) * 320 + rnd.randint(0, 50), 60 + (i // 3) * 220 + rnd.randint(0, 40)) for i in range(9)]
    for _ in range(11):
        a, b = rnd.sample(pos, 2)
        d.line([(a[0] + 105, a[1] + 35), (b[0] + 105, b[1] + 35)], fill=rnd.choice([(160, 24, 20), (40, 44, 70)]), width=4)
    for n, (x, y) in zip(names, pos):
        d.rectangle([x, y, x + 210, y + 72], fill=(233, 227, 208), outline=(36, 36, 52), width=4)
        d.text((x + 18, y + 8), n, font=f, fill=(32, 34, 54))
    return aged(im, rnd)


def contour_map(rnd):
    n = Image.effect_noise((26, 20), 120).resize((1018, 760), Image.BICUBIC).filter(ImageFilter.GaussianBlur(16))
    lo, hi = n.getextrema()
    n = n.point(lambda v: (v - lo) * 255 // max(1, hi - lo))
    im = paper(1018, 760, (218, 212, 180), rnd)
    band = n.point(lambda v: 255 if v // 14 % 2 else 0).filter(ImageFilter.FIND_EDGES)
    im.paste((128, 92, 56), (0, 0), band)
    im.paste((128, 152, 160), (0, 0), n.point(lambda v: 170 if v < 52 else 0))
    d = ImageDraw.Draw(im)
    for i in range(1, 8):
        d.line([(i * 127, 0), (i * 127, 760)], fill=(150, 146, 130), width=1)
        d.line([(0, i * 108), (1018, i * 108)], fill=(150, 146, 130), width=1)
    p = [(rnd.randint(120, 900), rnd.randint(100, 660)) for _ in range(4)]
    d.line(p, fill=(165, 20, 18), width=5)
    for x, y in p:
        d.ellipse([x - 26, y - 26, x + 26, y + 26], outline=(165, 20, 18), width=6)
    return aged(im, rnd)


def plan(rnd):
    im = paper(1018, 720, (38, 66, 104), rnd)
    d = ImageDraw.Draw(im)
    c = (176, 196, 212)
    d.rectangle([60, 60, 958, 660], outline=c, width=4)
    xs, ys = [60, 250, 470, 720, 958], [60, 260, 440, 660]
    for i in range(4):
        for j in range(3):
            if rnd.random() < .75:
                d.rectangle([xs[i], ys[j], xs[i + 1], ys[j + 1]], outline=c, width=3)
            x, y = xs[i] + 30, ys[j + 1]
            d.arc([x, y - 46, x + 92, y + 46], 180, 270, fill=c, width=2)
    d.text((700, 606), f"EBENE -{rnd.randint(3, 9)}", font=font("consola.ttf", 34), fill=c)
    return aged(im, rnd)


def note(rnd, text):
    im = paper(520, 400, (232, 222, 160), rnd)
    d = ImageDraw.Draw(im)
    for i, t in enumerate(text.split("|")):
        d.text((50, 60 + i * 88), t, font=font("segoepr.ttf", 58), fill=(150, 20, 20) if i else (30, 32, 58))
    return im


def main():
    out, *rest = sys.argv[1:]
    os.makedirs(out, exist_ok=True)
    if "photos" in rest:
        from photo_pass import flow, run
        for s, t in PRINTS.items():
            n = flow(None, SHOT.format(t), 7)
            for k in ("img", "big", "enc", "rp", "rn"):
                del n[k]
            n["g"]["inputs"].update(positive=["pos", 0], negative=["neg", 0])
            for k in ("sig", "lat"):
                n[k]["inputs"].update(width=1024, height=768)
            run(n, os.path.join(out, "raw_" + s + ".png"))
            print(s, flush=True)
    rnd = random.Random(5)
    for s in PRINTS:
        p = os.path.join(out, "raw_" + s + ".png")
        if os.path.exists(p):
            im = Image.new("RGB", (800, 620), (226, 220, 206))
            im.paste(Image.open(p).convert("L").resize((740, 560)).convert("RGB"), (30, 30))
            aged(im, rnd).save(os.path.join(out, f"print_{s}.jpg"), quality=92)
    made = [("typed", typed(rnd, m)) for m in ("STRENG GEHEIM", "VERTRAULICH", "VERSCHLUSSSACHE", "NUR KOPIE",
                                               "STRENG GEHEIM", "VERNICHTEN", "VERTRAULICH", "UNTER VERSCHLUSS")]
    made += [("ledger", ledger(rnd)) for _ in range(2)]
    made += [("news", clipping(rnd, h)) for h in ("Akten|verschwunden", "Wer wusste|davon?", "Ausschuss|findet nichts",
                                                  "Zeuge zieht|Aussage zurück")]
    made += [("chart", chart(rnd)), ("chart", chart(rnd)), ("map", contour_map(rnd)), ("map", contour_map(rnd)),
             ("plan", plan(rnd)), ("plan", plan(rnd))]
    made += [("note", note(rnd, t)) for t in ("Wer zahlt?", "Konto 417|= Bank?", "tiefer|graben!")]
    for i, (k, im) in enumerate(made):
        im.save(os.path.join(out, f"{k}_{i:02d}.jpg"), quality=92)


if __name__ == "__main__":
    main()
