"""Epictetus and Plato's Republic in German, from zeno.org.

Same output and rules as fetch_texts.py. usage: python <this> <out_dir>
"""
import json
import os
import re
import sys

from fetch_texts import check, zeno_text

P = "/Philosophie/M/"
ZAHL = ("Erstes", "Zweites", "Drittes", "Viertes", "Fünftes", "Sechstes",
        "Siebentes", "Achtes", "Neuntes", "Zehntes")


def epiktet():
    _, blocks = zeno_text(P + "Epiktet/Handbüchlein+der+stoischen+Moral", notes=False)
    ch = []
    for tag, t in blocks:
        if tag != "p" or (tag == "p" and re.fullmatch(r"\d+\.?", t)):
            ch.append({"title": t, "text": ""})
        elif ch:
            ch[-1]["text"] += ("\n\n" if ch[-1]["text"] else "") + t
    return {"title": "Handbüchlein der stoischen Moral", "author": "Epiktet",
            "source": "Zeno.org, Übersetzung Carl Conz, 1864",
            "chapters": [c for c in ch if c["text"]]}


def staat():
    ch = []
    for z in ZAHL:
        _, blocks = zeno_text(P + f"Platon/Der+Staat/{z}+Buch", notes=False)
        teil, n = [], 1
        for tag, t in blocks:
            if tag != "p":
                continue
            teil.append(t)
            if sum(map(len, teil)) > 14000:
                ch.append({"title": f"{z} Buch, Teil {n}", "text": "\n\n".join(teil)})
                teil, n = [], n + 1
        if teil:
            ch.append({"title": f"{z} Buch, Teil {n}" if n > 1 else f"{z} Buch",
                       "text": "\n\n".join(teil)})
    return {"title": "Der Staat", "author": "Platon",
            "source": "Zeno.org, Übersetzung Wilhelm Siegmund Teuffel und "
                      "Wilhelm Wiegand, Stuttgart 1855/56",
            "chapters": ch}


for tid, f in (("epiktet_handbuechlein", epiktet), ("platon_staat", staat)):
    doc = f()
    doc["license"] = "gemeinfrei"
    print(tid, len(doc["chapters"]), "Kapitel", check(doc, tid), "Zeichen")
    with open(os.path.join(sys.argv[1], tid + ".json"), "w", encoding="utf-8") as o:
        json.dump(doc, o, ensure_ascii=False, indent=0)
