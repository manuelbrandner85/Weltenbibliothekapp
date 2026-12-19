"""Photo of every tool outside the Spirit page (assets/images/tools), made with
the same local model as photo_text.py.

usage: python tools/video/tool_photos.py <out_dir> <name,name|all> [seed]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from photo_pass import flow, run  # noqa: E402

PLACE = {
    "materie": "On a dark worn steel workbench in an investigator's archive at night, blurred metal shelves behind. "
               "Cool dim light from the right, one small warm desk lamp from the left.",
    "vorhang": "On a dark polished mahogany table in an old salon at night, a heavy wine red velvet curtain blurred "
               "behind. One warm brass lamp from the left.",
    "ursprung": "On a mossy old oak trunk in a primeval forest at dusk, blurred ferns and dark trees behind. Soft "
                "green-grey daylight from above, faint mist.",
    "energie": "On a dark wooden table, blurred natural amethyst crystals and a dark stone wall behind. Warm candle "
               "light from the left.",
}
LOOK = ("Real photograph, full-frame camera, 85mm lens. {} {} The object is in the upper two thirds, the lower third "
        "is dark and empty. Moody, calm, natural muted colours, real materials with wear marks and dust, soft contact "
        "shadows. Correct physics: every object lies flat or stands on a wide base, nothing floats or balances. No "
        "readable text, no people, no logos, no glow effects.")

PHOTOS = {
    "materie_spurensuche": "A long narrow strip of old brown paper lying flat along the bench like a timeline, a row of small blank photo cards and blank index cards lying flat on it at even steps, joined by one red thread, a round brass magnifier lying flat at one end.",
    "materie_power_network": "A cork board leaning against the wall with blank photo cards connected by red thread and pins.",
    "materie_studien": "An antique brass and black microscope standing on its heavy base, a glass slide beside it.",
    "materie_versionen": "Two old typewritten sheets lying side by side, a round brass magnifier lying flat on one.",
    "materie_eu_parlament": "A wooden ballot box with a slot, one folded blank paper ballot lying on top.",
    "materie_ip": "A small black metal network router with blue cables plugged in, lying flat.",
    "materie_email": "An old steel padlock lying on a stack of closed paper envelopes.",
    "materie_laender": "An antique terrestrial globe on a dark metal stand.",
    "materie_personen": "An open cardboard dossier lying flat with a blurred blank portrait silhouette photo and a paper clip.",
    "materie_propaganda": "An old grey metal megaphone lying on its side beside two folded newspapers.",
    "materie_ereignisse": "An antique seismograph with a paper drum and a fine drawn line.",
    "materie_medien": "A stack of folded newspapers tied with string.",
    "materie_prognosen": "Two ivory dice and a small stack of old coins lying on the bench.",
    "materie_cyber": "An open steel hard disk drive lying flat, its platter reflecting cool light.",
    "materie_fluege": "A vintage polished aluminium airliner model mounted on a heavy steel desk stand.",
    "materie_reise": "A worn dark passport without text lying on a folded map with a brass compass.",
    "materie_wirtschaft": "An old brass balance scale standing on its base, coins in one pan.",
    "materie_seekabel": "A cut piece of thick armoured submarine cable lying flat, showing steel wires and copper core.",
    "materie_konflikte": "A dented old steel helmet resting on a folded military map.",
    "materie_ausfaelle": "An unplugged blue network cable end lying on the bench beside a dark router.",
    "materie_domain": "A bunch of old iron keys lying beside a small steel lock box.",
    "materie_telefon": "A black bakelite rotary telephone.",
    "materie_bild": "An old 35mm camera beside a strip of film negatives lying flat.",
    "materie_ki_detektor": "An old black mechanical typewriter with a blank sheet of paper.",
    "materie_geo": "A brass surveyor compass lying on an old topographic map.",
    "materie_manipulation": "A photo print of a landscape cut in two pieces lying flat, steel scissors beside it.",
    "materie_krypto": "A heavy closed small steel safe with a combination dial, a few plain metal coins in front lying flat.",
    "materie_recherche": "An open cardboard case file with paper sheets lying flat, a brass magnifier lying on top.",
    "materie_chat": "An old steel studio microphone on a heavy table stand.",
    "materie_netz": "A thick wooden board lying flat on the bench, steel pins stuck in its top side, connected by thin red threads into a web.",
    "materie_lesezeichen": "A closed old leather book lying flat with a dark blue ribbon bookmark.",
    "materie_werkzeuge": "An open steel tool case lying flat with a magnifier, tweezers and a small torch in foam.",
    "materie_faelle": "A stack of worn cardboard case folders tied with string.",
    "materie_beitraege": "A wooden letterpress type case lying flat with blank lead blocks.",
    "materie_schreibtisch": "A wide investigator desk seen from the front: closed case files, a brass magnifier lying flat, blank photo prints lying flat, red thread on a cork board behind.",
    "materie_frei_lesen": "An old open hardcover book lying flat with blank yellowed pages, a stack of two closed cloth-bound books and a brass reading lamp standing on its heavy round base behind them.",
    "materie_freie_kultur": "An old reel-to-reel film canister lying flat with a coiled strip of film beside it and a small black vintage radio standing on its base.",
    "materie_rechnen": "An antique brass mechanical calculator with round keys standing on its heavy base, a wooden slide rule lying flat in front of it.",
    "materie_bildwerkstatt": "A row of small glass jars of coloured paint pigments standing on the bench, three paint brushes and a small photo print lying flat beside them.",
    "materie_gestalten": "A closed plain dark grey metal laptop with a completely blank lid without any logo lying flat, a plain black smartphone lying flat beside it and an empty wooden picture frame leaning against the wall behind.",
    "materie_programme": "An open steel toolbox lying flat with spanners and screwdrivers inside, a small green circuit board lying flat beside it.",
    "materie_hase": "A small dark bronze hare figurine sitting on its wide round base, upright ears, worn patina.",
    "vorhang_beitraege": "A stack of old letters with a broken red wax seal and a fountain pen lying beside it.",
    "vorhang_livestream": "A vintage brass studio microphone on a heavy round base.",
    "vorhang_lobby": "A leather briefcase standing on its flat bottom, two crystal whisky glasses beside it.",
    "vorhang_leaks": "An opened brown paper envelope lying flat with typewritten pages sliding out and a small old key.",
    "vorhang_netzwerke": "A chess board with dark and light wooden pieces, one king standing in front.",
    "vorhang_symbole": "An old brass signet ring lying in an open small velvet box.",
    "vorhang_koerpersprache": "A jointed wooden artist's hand model standing on its round base.",
    "ursprung_beitraege": "An old leather notebook with a wooden pencil lying on it.",
    "ursprung_gateway": "Black leather headphones lying flat on the moss.",
    "ursprung_frequenz": "An old measuring device with a round dial, dark wood case and brass knobs.",
    "ursprung_atem": "A simple wooden flute lying on the moss with a dandelion seed head lying beside it.",
    "ursprung_co2": "An hourglass with dark sand in a wooden frame.",
    "ursprung_realitaet": "A wooden drawing board lying flat on a fallen trunk lying horizontally, a brass drawing compass lying on it.",
    "ursprung_rv": "A closed plain paper envelope lying flat beside a pencil.",
    "ursprung_quanten": "A solid triangular glass prism lying on its long side on a flat horizontal stone slab covered with moss.",
    "ursprung_livestream": "A small old wooden portable radio with a metal grille.",
    "ursprung_arten": "A green tree frog sitting on top of thick moss on a fallen trunk lying horizontally.",
    "ursprung_sterne": "A brass telescope on a short wooden tripod, the first stars in the dark sky between the trees.",
    "ursprung_natur": "A wide shallow hand-carved wooden bowl standing on its broad flat base, filled with round white hailstones and a little melt water.",
    "ursprung_sprachen": "A hand-carved wooden talking drum lying on its side with a carved stick beside it.",
    "vorhang_lernen": "A stack of three old leather-bound books lying flat, reading glasses lying on top.",
    "vorhang_decoder": "A round brass cipher disk with engraved plain marks lying flat beside a brass magnifier lying flat.",
    "vorhang_detektor": "A printed paper advertisement flyer lying flat on the table, several lines underlined with a red pencil, the red pencil and a round brass magnifier lying flat on the flyer.",
    "vorhang_werkzeuge": "An open flat leather roll lying on the table with old brass lock picks and a small magnifier in its pockets.",
    "ursprung_lernen": "Two old clothbound field books lying flat on the moss, a dried fern leaf lying on top.",
    "ursprung_uebungen": "A wide flat horizontal slate slab lying on the forest floor, a hand-hammered bronze singing bowl standing on its flat base in the middle of the slab, a wooden striker lying flat on the slab beside it.",
    "ursprung_planet": "A large smooth river stone lying on the moss with a small green fern growing beside it and drops of water.",
    "ursprung_entdecken": "A worn leather satchel lying on its broad side on the moss, a closed brass pocket compass lying in front of it.",
    "ursprung_zeitleiste": "A broad old tree stump rooted in the forest floor, sawn off horizontally, camera looking down at its flat top with hundreds of fine growth rings.",
    "ursprung_merkaba": "A clear rock crystal cluster with a broad natural base lying on the moss.",
    "energie_chat": "A vintage silver studio microphone on a heavy base.",
    "energie_beitraege": "An open old notebook lying flat with a fountain pen.",
    "energie_gespeichert": "A closed old leather book lying flat with a violet ribbon bookmark.",
}


def main():
    out, names, *rest = sys.argv[1:]
    os.makedirs(out, exist_ok=True)
    for s in PHOTOS if names == "all" else names.split(","):
        n = flow(None, LOOK.format(PHOTOS[s], PLACE[s.split("_")[0]]), int(rest[0]) if rest else 7)
        for k in ("img", "big", "enc", "rp", "rn"):
            del n[k]
        n["g"]["inputs"].update(positive=["pos", 0], negative=["neg", 0])
        run(n, os.path.join(out, s + ".png"))
        print(s, flush=True)


if __name__ == "__main__":
    main()
