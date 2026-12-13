#!/usr/bin/env python3
"""Puts books printed in the old spelling into today's spelling, word by word.

Readers took "Theil", "giebt" and "seyn" for mistakes. Only the spelling
changes, never a word: schreibung.json lists every pair. The list was built
from the lexicon of the Deutsches Textarchiv (Berlin-Brandenburgische Akademie
der Wissenschaften, lexicon-dtak-transnormer-v1, CC BY-SA 4.0) and kept only
where the new form follows from a known reform (th/t, ß/ss, c/k/z, ey/ei,
-iren/-ieren, Ae/Ä ...). Names and passages in other languages stay.

usage: python tools/buecher/schreibung.py <book.json> [...]
A book that was changed carries "rev": 2; the app then replaces older copies.
"""
import json
import os
import re
import sys

REV = 2
NOTE = "Schreibung an heute angepasst"
# Books of fetch_books.py that are converted right after they were fetched.
BOOKS = {
    "buddha_1", "buddha_2", "buddha_3", "darwin_arten", "edda_simrock",
    "golther_mythologie", "grimm_maerchen_1", "grimm_maerchen_2",
    "grimm_sagen", "humboldt_reise_1", "humboldt_reise_2", "humboldt_reise_3",
    "humboldt_reise_4", "kant_frieden", "kneipp_leben", "nibelungenlied",
    "nietzsche_jenseits", "nietzsche_zarathustra", "schopenhauer_aphorismen",
    "soldan_hexen_2", "steiner_freiheit",
}
WORD = re.compile(r"[A-Za-zÄÖÜäöüß]{2,}")
FOREIGN = re.compile(
    r"\b(the|of|and|et|les|des? la|quod|est|non|sunt|cum|qui|quae|ad|que|una"
    r"|della|il|los|las)\b")
# Parts of words that occur in endless compounds.
PARTS = [
    (r"\b([Bb])los\b", r"\1loß"),
    (r"\bUe(?=ber|b)", "Ü"),
    (r"\b([Tt])h(?=ier[^rs]|ier\b|eil|eu(er|re)|at(en|ig)|ät|örich|on[sg]c?h)", r"\1"),
    (r"\b([Tt])hu(?=t?s?\b|n\b)", r"\1u"),
    (r"(?<=[a-z])th(?=eil)", "t"),
    (r"([Ll])itter(atur|ar)", r"\1iter\2"),
    (r"isir(?=en|t|e)", "isier"),
    (r"([Hh])ülf(?!en\b|e?t?\b)", r"\1ilf"),
    (r"\bHülfe", "Hilfe"),
    (r"\b([Ii])ndeß\b", r"\1ndes"),
    (r"\b([Oo]hne|[Üü]ber)dieß\b", r"\1dies"),
    (r"illkühr", "illkür"),
    (r"olecul", "olekül"),
    (r"Kieselguhr", "Kieselgur"),
    (r"(?<=[a-zäöü])niß\b", "nis"),
    (r"\b([Bb])loss(?=e|\b)", r"\1loß"),
    (r"\b([Gg])ross(?=e|\b)", r"\1roß"),
    (r"([Ss])töss", r"\1töß"),
]
with open(os.path.join(os.path.dirname(os.path.abspath(__file__)),
                       "schreibung.json"), encoding="utf-8") as file:
    WORDS = json.load(file)


# In the books on the old gods Thor is the god, elsewhere a gate or a fool.
MYTHS = {"edda_simrock", "golther_mythologie"}


def modern(text, keep=()):
    """[text] in today's spelling, the words in [keep] as they are."""
    def swap(m):
        new = WORDS.get(m[0])
        if not new or m[0] in keep:
            return m[0]
        if re.search("[äöüßÄÖÜ]|ey|th|gieb", m[0]):
            return new  # only German is written like this
        around = text[max(0, m.start() - 45):m.end() + 45]
        return m[0] if FOREIGN.search(around) else new

    text = WORD.sub(swap, text)
    for old, new in PARTS:
        text = re.sub(old, new, text)
    return text


def convert(book):
    keep = ("Thor", "Thors") if book.get("id") in MYTHS else ()

    def today(text):
        return modern(text, keep)

    for key in ("title", "subtitle"):
        if book.get(key):
            book[key] = today(book[key])
    for chapter in book["chapters"]:
        chapter["title"] = today(chapter["title"])
        if "text" in chapter:
            chapter["text"] = today(chapter["text"])
        for block in chapter.get("blocks", []):
            block["x"] = today(block["x"])
    if NOTE not in book.get("source", ""):
        book["source"] = f"{book['source']}, {NOTE}"
    if "chars" in book:
        book["chars"] = sum(len(b["x"]) + 1 for c in book["chapters"]
                            for b in c["blocks"])
    book["rev"] = REV


def main():
    for path in sys.argv[1:]:
        with open(path, encoding="utf-8") as file:
            raw = file.read()
        book = json.loads(raw)
        convert(book)
        style = ({"indent": 0} if raw.startswith("{\n")
                 else {"separators": (",", ":")})
        text = json.dumps(book, ensure_ascii=False, **style)
        with open(path, "w", encoding="utf-8", newline="\n") as file:
            file.write(text + ("\n" if raw.endswith("\n") else ""))
        print(os.path.basename(path), len(text))


if __name__ == "__main__":
    main()
