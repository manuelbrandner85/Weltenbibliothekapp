"""Both Eddas in Karl Simrock's German of 1876, from de.wikisource.org.

One page every five seconds, kept in a cache file, so a second run only
fetches what is missing. usage: python <this> <cache.json> <out.json>
"""
import json
import os
import re
import sys
import time
import urllib.parse
import urllib.request
from html.parser import HTMLParser

API = "https://de.wikisource.org/w/api.php?"
BOOK = "Die Edda (Simrock 1876)"
VOID = {"br", "img", "hr", "wbr", "link", "meta", "input"}
SKIP = re.compile(r"noprint|PageNumber|seitennummer|mw-editsection|references"
                  r"|reference\b|hiddenStructure|ws-cover")
CLOSING = ("p", "h2", "h3", "dd", "li", "td")


def api(**q):
    url = API + urllib.parse.urlencode(dict(format="json", formatversion=2, **q))
    req = urllib.request.Request(url, headers={"User-Agent": "library-text-import/1.0"})
    for wait in (70, 140, 0):
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                return json.load(r)
        except urllib.error.HTTPError as e:
            if e.code != 429 or not wait:
                raise
            time.sleep(wait)


def order():
    """Page names and titles in the order of the printed table of contents."""
    pages = []
    for i in (5, 6, 7, 8):
        q = api(action="query", prop="revisions", rvprop="content", rvslots="main",
                titles=f"Seite:Die Edda (1876).djvu/00{i}")
        toc = q["query"]["pages"][0]["revisions"][0]["slots"]["main"]["content"]
        for m in re.finditer(r"\[\[(Die Edda \(Simrock 1876\)/(?:Ältere|Snorra|Erl)"
                             r"[^|#\]]+)\|([^\n]*)", toc):
            t = re.sub(r"<[^>]+>|\[\[[^|]*\||\]\]|'''?|\{\{[^|]*\||\}\}", "", m[2])
            if m[1] not in [p[0] for p in pages]:
                pages.append((m[1], t.strip()))
        time.sleep(5)
    return pages


class Page(HTMLParser):
    def __init__(self):
        super().__init__()
        self.stack, self.out, self.skip = [], [], 0

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        c = a.get("class") or ""
        if tag in VOID:
            if tag == "br" and not self.skip:
                self.out.append(("br",))
            return
        skip = bool(SKIP.search(c)) or tag in ("style", "sup")
        centre = c == "center" or "text-align:center" in (a.get("style") or "")
        self.stack.append((tag, skip, "zeilennummer" in c, "poem" in c, centre))
        self.skip += skip
        if not self.skip and (tag in CLOSING or tag == "div" and "ws-noexport" not in c):
            self.out.append(("end",))

    def handle_endtag(self, tag):
        while tag not in VOID and self.stack:
            x = self.stack.pop()
            self.skip -= x[1]
            if not self.skip and (x[0] in CLOSING or x[0] == "div" and (x[3] or x[4])):
                self.out.append(("end",))
            if x[0] == tag:
                break

    def handle_data(self, t):
        if self.skip:
            return
        if any(x[2] for x in self.stack):
            self.out.append(("nr", t.strip()))
            return
        head = any(x[4] or x[0] in ("h2", "h3") for x in self.stack)
        verse = any(x[3] for x in self.stack)
        self.out.append(("t", re.sub(r"\s+", " ", t), "h" if head else "v" if verse else "p"))


def blocks(html):
    """(kind, text) with p = prose, v = one verse, h = heading."""
    page = Page()
    page.feed(html)
    res, cur, kind = [], [], None

    def flush():
        nonlocal cur
        x = re.sub(r"[ \xa0]*\n[ \xa0]*", "\n", re.sub(r"[ \xa0]+", " ", "".join(cur))).strip()
        cur = []
        parts = re.split(r"\n{2,}", x) if kind == "v" else [re.sub(r"\n+", " ", x)]
        res.extend((kind, s.strip()) for s in parts if s.strip())

    for e in page.out:
        if e[0] == "t":
            if e[2] != kind and e[1].strip():
                flush()
                kind = e[2]
            cur.append(e[1])
        elif e[0] == "nr":
            if kind != "v":
                flush()
                kind = "v"
            cur.append(("\n\n" if cur else "") + e[1] + ". ")
        elif e[0] == "br":
            cur.append("\n")
        elif kind != "v":
            flush()
    flush()
    ende = [i for i, (k, x) in enumerate(res) if k == "h" and x.endswith("(Wikisource)")]
    res = res[:ende[0]] if ende else res
    return [b for b in res if b != ("h", "Fußnoten")]


def build(pages, html):
    chapters = []
    for name, title in pages:
        b = blocks(html[name])
        part = name.split("/")[1]
        if name.endswith("/Anmerkungen"):
            # One chapter for the notes on each song.
            cur = {"title": "Anmerkungen des Übersetzers", "level": 1, "blocks": []}
            for k, x in b[1:]:
                if x == "II. Heldensage.":
                    continue
                if k == "h" and cur["blocks"] and re.match(r"\d+\. ", x):
                    chapters.append(cur)
                    cur = {"title": "Anmerkungen: " + x.strip(" ."), "level": 2, "blocks": []}
                else:
                    cur["blocks"].append({"t": k, "x": x})
            chapters.append(cur)
            continue
        while b and b[0][0] == "h" and not re.match(r"Sk\.|\*|Thors und", b[0][1]):
            b = b[1:]
        if part == "Snorra-Edda":
            title = "Jüngere Edda: " + title
        if part == "Erläuterungen":
            title = title + " des Übersetzers"
        chapters.append({"title": title, "level": 1,
                         "blocks": [{"t": k, "x": x} for k, x in b]})
    return {
        "id": "edda_simrock", "title": "Die Edda, die ältere und jüngere",
        "subtitle": "", "author": "unbekannte Dichter und Snorri Sturluson",
        "translator": "Karl Simrock", "year": 1876, "source": "Wikisource",
        "sourceUrl": "https://de.wikisource.org/wiki/Die_Edda_(Simrock_1876)",
        "license": "gemeinfrei",
        "chars": sum(len(x["x"]) for c in chapters for x in c["blocks"]),
        "chapters": chapters,
    }


def main(cache, out):
    store = {}
    if os.path.exists(cache):
        with open(cache, encoding="utf-8") as f:
            store = json.load(f)
    pages = [tuple(p) for p in store.get("order") or order()]
    store["order"] = pages
    for name, _ in pages:
        if name not in store:
            time.sleep(5)
            store[name] = api(action="parse", page=name, prop="text", redirects=1,
                              disablelimitreport=1)["parse"]["text"]
            with open(cache, "w", encoding="utf-8") as f:
                json.dump(store, f, ensure_ascii=False)
    doc = build(pages, store)
    with open(out, "w", encoding="utf-8") as f:
        json.dump(doc, f, ensure_ascii=False, separators=(",", ":"))
    print(len(doc["chapters"]), "Kapitel,", doc["chars"], "Zeichen")


if __name__ == "__main__":
    main(*sys.argv[1:3])
