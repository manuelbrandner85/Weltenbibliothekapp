"""Fetches public-domain German original texts for the library teachings.

Runs on GitHub Actions (.github/workflows/bibliothek_texts.yml) and writes
assets/bibliothek/<id>.json as {"title", "source", "license",
"chapters": [{"title", "text"}]} for lib/screens/shared/lehre_screens.dart.

Sources: Project Gutenberg plain text, German Wikisource (MediaWiki API),
zeno.org and the OCR text of scans at archive.org. Author and translator of
every text died more than 70 years ago. Only sources that allow automated
access; nothing is scraped behind checks.

usage: python tools/bibliothek/fetch_texts.py <out_dir> [id,id]
"""
import html
import itertools
import json
import os
import re
import sys
import time
import unicodedata
import urllib.parse
import urllib.request

import formeln

UA = {"User-Agent": "public-domain-text-fetcher/1.0"}
CHUNK = 9000  # characters per part when a text has no chapters


def get(url):
    for attempt in range(3):
        try:
            req = urllib.request.Request(url, headers=UA)
            with urllib.request.urlopen(req, timeout=60) as r:
                raw = r.read()
            try:
                return raw.decode("utf-8")
            except UnicodeDecodeError:  # zeno.org mixes encodings
                return raw.decode("cp1252", "replace")
        except Exception:  # noqa: BLE001 - retried, then raised
            if attempt == 2:
                raise
            time.sleep(3 * (attempt + 1))
    raise RuntimeError(url)


# ── text helpers ──────────────────────────────────────────────────────────

def clean(text):
    """Reflows hard-wrapped lines into paragraphs and drops markup."""
    text = text.replace("\r\n", "\n")
    text = re.sub(r"\[Illustration[^\]]*\]", "", text)
    text = re.sub(r"[+=~]([^+=~\n]{1,80})[+=~]", r"\1", text)  # gesperrt/fett markers
    text = re.sub(r"_([^_\n]{1,80})_", r"\1", text)
    paras = []
    for block in re.split(r"\n\s*\n", text):
        line = " ".join(l.strip() for l in block.split("\n") if l.strip())
        line = re.sub(r"\s+", " ", line).strip()
        if line and not re.fullmatch(r"[*\s]+", line):
            paras.append(line)
    return "\n\n".join(paras)


def chunked(text, label="Teil"):
    parts, cur = [], []
    for p in text.split("\n\n"):
        cur.append(p)
        if sum(len(x) for x in cur) > CHUNK:
            parts.append("\n\n".join(cur))
            cur = []
    if cur:
        parts.append("\n\n".join(cur))
    return [{"title": f"{label} {i + 1}", "text": t} for i, t in enumerate(parts)]


def split_by(lines, is_heading, title_of=None):
    chapters, title, buf = [], None, []

    def flush():
        body = clean("\n".join(buf))
        if body and title:
            chapters.append({"title": title, "text": body})

    i = 0
    while i < len(lines):
        line = lines[i]
        prev_blank = i == 0 or not lines[i - 1].strip()
        if prev_blank and is_heading(line.strip()):
            flush()
            if title_of:
                title, used = title_of(lines, i)
                i += used
                buf = []
                continue
            title, buf = line.strip().rstrip("."), []
        else:
            buf.append(line)
        i += 1
    flush()
    return chapters


# ── Project Gutenberg ─────────────────────────────────────────────────────

def gutenberg(gid, start=None, end=None):
    raw = get(f"https://www.gutenberg.org/cache/epub/{gid}/pg{gid}.txt")
    s = raw.find("*** START OF")
    s = raw.find("\n", s) + 1
    e = raw.find("*** END OF")
    body = raw[s:e].replace("\r\n", "\n")
    if start:
        k = body.find(start)
        if k < 0:
            raise ValueError(f"start {start!r} not found in {gid}")
        body = body[k:]
    if end:
        k = body.find(end)
        if k > 0:
            body = body[:k]
    return body.split("\n")


BOOKS = r"(Erstes|Zweites|Drittes|Viertes|Fünftes|Sechstes|Siebentes|Siebtes|Achtes|Neuntes|Zehntes|Elftes|Zwölftes) Buch"


def mark_aurel():
    lines = gutenberg(15028, start="Einleitung")
    ch = split_by(lines, lambda l: l == "Einleitung" or re.fullmatch(BOOKS, l))
    return {"title": "Selbstbetrachtungen", "author": "Marc Aurel",
            "source": "Project Gutenberg #15028, Deutsche Bibliothek Berlin", "chapters": ch}


def angelus_silesius():
    lines = gutenberg(48210, start="Angelus Silesius", end="Anmerkung")
    text = clean("\n".join(lines[1:]))
    return {"title": "Cherubinischer Wandersmann (Auswahl)", "author": "Angelus Silesius",
            "source": "Project Gutenberg #48210, Insel-Verlag Leipzig", "chapters": chunked(text)}


def machiavelli():
    lines = gutenberg(39816, start="EINLEITUNG.", end="ERLÄUTERUNGEN.")

    def heading(l):
        return l in ("EINLEITUNG.", "DAS BUCH VOM FÜRSTEN.") or re.match(r"^\d{1,2}\. \S", l)

    def title_of(ls, i):
        t, used = ls[i].strip(), 1
        while not t.endswith(".") and i + used < len(ls) and ls[i + used].strip():
            t += " " + ls[i + used].strip()
            used += 1
        t = t.rstrip(".")
        fixed = {"EINLEITUNG": "Einleitung", "DAS BUCH VOM FÜRSTEN": "Das Buch vom Fürsten"}
        return fixed.get(t, t), used

    ch = split_by(lines, heading, title_of)
    return {"title": "Das Buch vom Fürsten", "author": "Niccolò Machiavelli",
            "source": "Project Gutenberg #39816, Übersetzung A. W. Rehberg, Reclam", "chapters": ch}


def clausewitz():
    lines = gutenberg(36693, start="Geleitwort des Herausgebers", end="Inhaltsübersicht")

    def heading(l):
        return 0 < len(l) < 70 and not re.fullmatch(r"[*\s]+", l) and not re.search(r"\d{4}", l) \
            and not l.endswith((",", ";", ":")) and l[0].isupper() and len(l.split()) <= 9

    chapters, title, buf = [], None, []
    for i, line in enumerate(lines):
        st = line.strip()
        prev_blank = i == 0 or not lines[i - 1].strip()
        next_blank = i + 1 >= len(lines) or not lines[i + 1].strip()
        if prev_blank and next_blank and heading(st):
            body = clean("\n".join(buf))
            if title and len(body) > 200:
                chapters.append({"title": title, "text": body})
                title, buf = st.rstrip("."), []
            elif title:  # too short for a chapter: keep as a line of the text
                buf.append(line)
            else:
                title, buf = st.rstrip("."), []
        else:
            buf.append(line)
    body = clean("\n".join(buf))
    if title and body:
        chapters.append({"title": title, "text": body})
    return {"title": "Grundgedanken über Krieg und Kriegführung", "author": "Carl von Clausewitz",
            "source": "Project Gutenberg #36693, Insel-Verlag 1915, hg. Arthur Schurig", "chapters": chapters}


# ── Wikisource ────────────────────────────────────────────────────────────

def wikisource_text(page):
    from bs4 import BeautifulSoup  # installed by the workflow

    q = urllib.parse.urlencode({"action": "parse", "format": "json", "page": page, "prop": "text",
                                "redirects": 1, "disablelimitreport": 1})
    data = json.loads(get("https://de.wikisource.org/w/api.php?" + q))
    soup = BeautifulSoup(data["parse"]["text"]["*"], "html.parser")
    for sel in ["#Textdaten", "table", ".ws-noexport", ".noprint", ".pagenum", ".ws-pagenum", ".PageNumber",
                "sup.reference", ".mw-editsection", "style", "script", ".references"]:
        for t in soup.select(sel):
            t.decompose()
    for m in soup.select("math"):
        m.replace_with(" " + formeln.line(m) + " ")
    for br in soup.find_all("br"):
        br.replace_with("\n")
    blocks = []
    for el in soup.find_all(["h2", "h3", "h4", "p", "dd", "li", "div"], recursive=True):
        if el.name in ("div", "li") and el.find(["p", "div", "h2", "h3", "li"]):
            continue
        # no separator: links inside words must not get a space ("Maxwell s")
        t = re.sub(r"\s+", " ", el.get_text("")).strip()
        t = re.sub(r"\[\s*\d+\s*\]", "", t).strip()
        t = re.sub(r"(?<=[\w)\]′²³]) (?=[.,;:](\s|$))", "", t)
        t = re.sub(r"(?<=„) | (?=-[A-ZÄÖÜ][a-zäöü])", "", t)
        t = re.sub(rf" *{formeln.ROW} *", "\n", t)
        if t:
            blocks.append(("h" if el.name in ("h2", "h3", "h4") else "p", t))
    return blocks


def blocks_to_chapters(blocks, first_title):
    chapters, title, buf = [], first_title, []
    for kind, t in blocks:
        if kind == "h":
            if buf:
                chapters.append({"title": title, "text": "\n\n".join(buf)})
            title, buf = t, []
        else:
            buf.append(t)
    if buf:
        chapters.append({"title": title, "text": "\n\n".join(buf)})
    return chapters


def einstein_planck():
    ch = blocks_to_chapters(wikisource_text("Zur Elektrodynamik bewegter Körper"),
                            "Einstein: Zur Elektrodynamik bewegter Körper (1905)")
    ch[0]["title"] = "Einstein: Zur Elektrodynamik bewegter Körper (1905)"
    pl = blocks_to_chapters(wikisource_text("Ueber das Gesetz der Energieverteilung im Normalspectrum"),
                            "Planck: Ueber das Gesetz der Energieverteilung im Normalspectrum (1901)")
    pl[0]["title"] = "Planck: Ueber das Gesetz der Energieverteilung im Normalspectrum (1901)"
    return {"title": "Einstein und Planck im Original", "author": "Albert Einstein, Max Planck",
            "source": "Wikisource, Annalen der Physik 1901 und 1905", "chapters": ch + pl}


def tabula_smaragdina():
    blocks = wikisource_text("Tabula smaragdina")
    text = "\n\n".join(t for _, t in blocks)
    k = text.find("Eygendliche")
    if k > 0:
        text = text[k:]
    return {"title": "Tabula Smaragdina", "author": "Hermes Trismegistos (überliefert)",
            "source": "Wikisource, nach J. J. Manget 1702 und J. Ruska 1926",
            "chapters": [{"title": "Die Smaragdtafel", "text": text}]}


# ── zeno.org ──────────────────────────────────────────────────────────────

ZENO = "http://www.zeno.org"


def zeno_page(path):
    time.sleep(2)
    return get(ZENO + urllib.parse.quote(path, safe="/+,:()'"))


def zeno_children(path):
    """Pages directly or deeper below [path], in the order of the contents."""
    out = []
    for href in re.findall(r'<a[^>]+href="([^"]+)"', zeno_page(path)):
        href = urllib.parse.unquote(html.unescape(href)).split("#")[0]
        if href.startswith(path + "/") and href not in out:
            out.append(href)
    return out


def zeno_text(path, notes=True):
    """(heading, text) of one page without page marks and navigation."""
    raw = zeno_page(path)
    k = raw.find('<div class="zenoCOMain">')
    if k < 0:
        raise ValueError(f"no text at {path}")
    body = raw[k:]
    for stop in ('<div class="zenoCOFooter', "Buchempfehlung", '<div class="zenoCOAdRight',
                 "<b>Quelle:</b>", "Quelle:<br", "<!-- /content"):
        e = body.find(stop)
        if e > 0:
            body = body[:e]
    if not notes:
        body = re.split(r"<h\d[^>]*>\s*(?:Erklärung|Fußnoten)", body)[0]
    body = re.sub(r'<a [^>]*class="zenoTX(?:Konk|LinkInt)"[^>]*>.*?</a>', "", body, flags=re.S)
    body = re.sub(r"<sup>.*?</sup>", "", body, flags=re.S)
    heads = [strip_tags(h) for h in re.findall(r"<h\d[^>]*>(.*?)</h\d>", body, re.S)]
    blocks = []
    for tag, inner in re.findall(r"<(p|h\d|li)\b[^>]*>(.*?)</\1>", body, re.S):
        t = strip_tags(inner)
        if t and not re.fullmatch(r"[\d\s.*]+", t):
            blocks.append((tag, t))
    return [h for h in heads if h], blocks


def strip_tags(t):
    t = re.sub(r"<br\s*/?>", "\n", t)
    t = html.unescape(re.sub(r"<[^>]+>", "", t))
    t = re.sub(r"[ \t\r\f\v\xa0]+", " ", t.replace("\xad", ""))
    return re.sub(r" *\n[ \n]*", "\n", t).strip()


def laozi():
    root = "/Philosophie/M/Laozi+(Laotse)/Tao+Te+King+-+Das+Buch+des+Alten+vom+Sinn+und+Leben"
    ch = []
    for path in zeno_children(root):
        name = path.rsplit("/", 1)[1].replace("+", " ")
        if not re.match(r"\d+\. ", name):
            continue
        _, blocks = zeno_text(path)
        verse, note, in_note = [], [], False
        for tag, t in blocks:
            if tag != "p":
                in_note = in_note or t.startswith("Erklärung")
                continue
            (note if in_note else verse).append(t)
        text = "\n".join(verse)
        if note:
            text += "\n\nErklärung von Richard Wilhelm\n\n" + "\n\n".join(note)
        ch.append({"title": name.replace("(", ""), "text": text})
    if len(ch) != 81:
        raise ValueError(f"Tao Te King: {len(ch)} Abschnitte")
    return {"title": "Tao Te King", "author": "Laotse",
            "source": "Zeno.org, Übersetzung Richard Wilhelm, Jena 1911", "chapters": ch}


def iging_blocks(path):
    """(is_explanation, text) of one page of the I Ging, small print = Wilhelm."""
    raw = zeno_page(path)
    body = raw[raw.index('<div class="zenoCOMain">'):]
    for stop in ('<div class="zenoCOFooter', "Buchempfehlung", "<b>Quelle:</b>"):
        e = body.find(stop)
        if e > 0:
            body = body[:e]
    body = re.sub(r'<a [^>]*class="zenoTX(?:Konk|LinkInt)"[^>]*>.*?</a>', "", body, flags=re.S)
    body = re.sub(r"<sup>.*?</sup>", "", body, flags=re.S)
    out = []
    for inner in re.findall(r"<p\b[^>]*>(.*?)</p>", body, re.S):
        t = re.sub(r"\s*\n\s*", " ", strip_tags(inner)).lstrip("Û± ").strip()
        if t and not re.fullmatch(r"[\d\s.*]+", t):
            out.append(("Fontsize80" in inner, t))
    return out


def iging():
    """Richard Wilhelm, 1924: judgement, image and all lines of the 64 signs.

    Every chapter carries the old words alone ("urteil", "bild", "linien" from
    bottom to top) for the oracle. Wilhelm's explanations are in the book on
    the shelf (iging_buch, pages_extra/buecher/texte/i_ging.json).
    """
    root = "/Philosophie/M/Anonym/I+Ging+-+Buch+der+Wandlungen/Erstes+Buch:+Der+Text/"
    pages = [p for part in ("Erste+Abteilung", "Zweite+Abteilung")
             for p in zeno_children(root + part)]
    head = re.compile(r"^(?:Anfangs|Neun|Sechs|Oben|Wenn lauter)\b.*bedeute[tn].*[:;]$")
    ch = []
    for path in pages:
        name = path.rsplit("/", 1)[1].replace("+", " ")
        blocks = iging_blocks(path)
        # Only the first run: ordinary print further down is a footnote.
        first = itertools.takewhile(
            lambda b: not b[0], itertools.dropwhile(lambda b: b[0], blocks))
        old = "\n".join(t for _, t in first)
        both = "\n\n".join(t for _, t in blocks)
        if re.match(r"\d+\. ", name):
            ch.append({"title": name, "text": both})
        elif name == "Das Urteil":
            ch[-1]["urteil"] = old
            ch[-1]["text"] += "\n\nDas Urteil\n\n" + iging_text(blocks)
        elif name == "Das Bild":
            ch[-1]["bild"] = old
            ch[-1]["text"] += "\n\nDas Bild\n\n" + iging_text(blocks)
        elif name == "Die einzelnen Linien":
            lines, done = [], True
            for small, t in blocks:
                if not small and head.match(t):
                    lines.append([t[:-1] + ":"])
                    done = False
                elif small:
                    done = True
                elif not done:
                    lines[-1].append(t)
            ch[-1]["linien"] = ["\n".join(x) for x in lines]
            ch[-1]["text"] += "\n\nDie einzelnen Linien\n\n" + iging_text(blocks)
    for n, c in enumerate(ch, 1):
        want = 7 if n < 3 else 6
        if not c.get("urteil") or not c.get("bild") or len(c.get("linien", [])) != want:
            raise ValueError(f"I Ging {n}: {c['title']}, {len(c.get('linien', []))} Linien")
    if len(ch) != 64:
        raise ValueError(f"I Ging: {len(ch)} Zeichen")
    for c in ch:
        c["text"] = "\n\n".join([c["urteil"], c["bild"], *c["linien"]])
    return {"title": "I Ging, das Buch der Wandlungen", "author": "Überliefert",
            "translator": "Richard Wilhelm, 1924",
            "source": ZENO + urllib.parse.quote(root[:-1], safe="/+,:()'"),
            "chapters": ch}


def iging_buch():
    """The same pages with all explanations, in the format of the book shelf."""
    root = "/Philosophie/M/Anonym/I+Ging+-+Buch+der+Wandlungen/Erstes+Buch:+Der+Text/"
    chapters, total = [], 0
    for part, title in (("Erste+Abteilung", "Erste Abteilung"),
                        ("Zweite+Abteilung", "Zweite Abteilung")):
        chapters.append({"title": title, "level": 1, "blocks": []})
        for path in zeno_children(root + part):
            name = path.rsplit("/", 1)[1].replace("+", " ")
            blocks = iging_blocks(path)
            if re.match(r"\d+\. ", name):
                chapters.append({"title": name, "level": 2, "blocks": []})
            elif name in ("Das Urteil", "Das Bild", "Die einzelnen Linien"):
                chapters[-1]["blocks"].append({"t": "h", "x": name})
            else:
                continue
            for para in iging_text(blocks).split("\n\n"):
                small = any(s and t == para for s, t in blocks)
                chapters[-1]["blocks"].append({"t": "p" if small else "v", "x": para})
    total = sum(len(b["x"]) + 1 for c in chapters for b in c["blocks"])
    return {"id": "i_ging", "title": "I Ging, das Buch der Wandlungen",
            "subtitle": "Erstes Buch: Der Text", "author": "überliefert",
            "translator": "Richard Wilhelm", "year": 1924, "source": "Zeno.org",
            "sourceUrl": ZENO + urllib.parse.quote(root[:-1], safe="/+,:()'"),
            "license": "gemeinfrei", "chars": total, "chapters": chapters}


def iging_text(blocks):
    """Verses stay together, every explanation is its own paragraph."""
    out, verse = [], []
    for small, t in blocks:
        if small:
            if verse:
                out.append("\n".join(verse))
                verse = []
            out.append(t)
        else:
            verse.append(t)
    if verse:
        out.append("\n".join(verse))
    return "\n\n".join(out)


def platon():
    ch = []
    for name in ("Timaios", "Kritias"):
        _, blocks = zeno_text("/Philosophie/M/Platon/" + name)
        paras = [t for tag, t in blocks if tag == "p"]
        parts = chunked("\n\n".join(paras), f"{name}, Teil")
        ch += parts if len(parts) > 1 else [{"title": name, "text": parts[0]["text"]}]
    return {"title": "Timaios und Kritias", "author": "Platon",
            "source": "Zeno.org, Übersetzung Franz Susemihl, Stuttgart 1856/57", "chapters": ch}


def upanishaden():
    ch, seen = [], set()

    def walk(path):
        for sub in zeno_children(path):
            if sub in seen:
                continue
            seen.add(sub)
            name = sub.rsplit("/", 1)[1].replace("+", " ")
            _, blocks = zeno_text(sub)
            paras = [t for _, t in blocks]
            if paras and paras[0].rstrip(".1") == name.rstrip("."):
                paras = paras[1:]
            text = "\n\n".join(paras)
            if len(text) > 350:
                # bare numbers get the name of their section in front
                parent = path.rsplit("/", 1)[1].replace("+", " ")
                ch.append({"title": f"{parent}, {name.rstrip('.')}. Teil" if re.fullmatch(r"\d+\.", name) else name,
                           "text": text})
            walk(sub)

    walk("/Philosophie/M/Anonym/Die+Geheimlehre+des+Veda")
    return {"title": "Die Geheimlehre des Veda", "author": "Unbekannt, altes Indien",
            "source": "Zeno.org, ausgewählte Texte der Upanishaden, Übersetzung Paul Deussen, Leipzig 1907",
            "chapters": ch}


def rosenkreuzer():
    root = ("/Literatur/M/Andreae,+Johann+Valentin/Roman/"
            "Die+chymische+Hochzeit:+Christiani+Rosencreutz+anno+1459")
    ch = []
    for path in zeno_children(root):
        name = path.rsplit("/", 1)[1].replace("+", " ")
        _, blocks = zeno_text(path)
        text = "\n\n".join(t for tag, t in blocks if tag == "p")
        ch.append({"title": name, "text": re.sub(r"\s*\[Rand:[^\]]*\]\s*(?=(\n\n)?)", " ", text).strip()})  # margin notes
    if len(ch) != 7:
        raise ValueError(f"Chymische Hochzeit: {len(ch)} Tage")
    return {"title": "Die chymische Hochzeit", "author": "Johann Valentin Andreae",
            "source": "Zeno.org, nach der Ausgabe Straßburg 1616", "chapters": ch}


# ── archive.org: OCR text of scans ────────────────────────────────────────

def archive(item, name=None):
    url = f"https://archive.org/download/{item}/" + urllib.parse.quote((name or item) + "_djvu.txt")
    return unicodedata.normalize("NFC", get(url).replace("\u0364", "\u0308")).replace("\r\n", "\n").replace("ſ", "s").replace("⸗", "-").split("\n")


def ocr_paragraphs(lines, drop=None):
    """Joins OCR lines: words broken at the line end, paragraphs broken by the
    page end. [drop] says which lines are page numbers or running heads."""
    known = vocabulary()
    paras, cur = [], ""
    for raw in lines + [""]:
        line = re.sub(r"\s+", " ", raw).strip(" |_‘")
        if line and (re.fullmatch(r"[\W\d_a-zA-Z]{0,3}", line) or (drop and drop(line))):
            line = ""
        if not line:
            if cur and re.search(r"[.!?:“\"»)*]$|[.!?] ?—$", cur):
                paras.append(cur)
                cur = ""
            continue
        broken = re.search(r"([A-Za-zÄÖÜäöüß]+)([-—:])$", cur)
        rest = re.match(r"[a-zäöüß]+", line)
        if broken and rest and not re.match(r"(und|oder|bis|noch|sowie) ", line):
            # A colon may be a real one: join only to a word that exists.
            word = broken[1] + rest[0]
            if broken[2] != ":" or (known.get(word.lower(), 0) and not known.get(broken[1].lower(), 0) > 50):
                cur = cur[:-1] + line
                continue
        cur = (cur + " " + line).strip()
    if cur:
        paras.append(cur)
    return [repair(p) for p in paras if readable(p)]


def readable(p):
    """False for scraps of dirt and broken running heads."""
    words = re.findall(r"[A-Za-zÄÖÜäöüß]{3,}", p)
    known = vocabulary()
    return len(words) > 2 and sum(known.get(w.lower(), 0) > 0 for w in words) * 2 >= len(words)


_words = {}


def vocabulary():
    """How often every word occurs in the books we already have."""
    if not _words:
        folder = os.path.join(os.path.dirname(__file__), "..", "..", "pages_extra", "buecher", "texte")
        for name in sorted(os.listdir(folder)):
            with open(os.path.join(folder, name), encoding="utf-8") as f:
                for w in re.findall(r"[A-Za-zÄÖÜäöüß]{2,}", f.read()):
                    w = w.lower()
                    _words[w] = _words.get(w, 0) + 1
    return _words


ALWAYS = {"fo": "so", "ift": "ist", "fie": "sie", "fich": "sich", "find": "sind", "fagt": "sagt", "jo": "so",
          "fei": "sei", "felbst": "selbst", "dieſe": "diese", "wiffen": "wissen", "fonst": "sonst"}


def repair(text):
    """Typical misreadings of Fraktur: the long s read as f, lost umlauts."""
    known = vocabulary()

    def word(m):
        w = m[0]
        low = w.lower()
        if low in ALWAYS:
            new = ALWAYS[low]
        elif known.get(low, 0) > 1:
            return w
        else:
            new = None
            spots = [i for i, c in enumerate(low) if c in "fjaouc"][:7]
            swap = {"f": "sk", "j": "s", "a": "ä", "o": "ö", "u": "ü", "c": "e"}
            found = {low: 0}
            for i in spots:
                for v in list(found):
                    for c in swap[low[i]]:
                        found[v[:i] + c + v[i + 1:]] = 0
            best = max(found, key=lambda v: known.get(v, 0))
            if known.get(best, 0) > 2:
                new = best
        if not new:
            return w
        return new[0].upper() + new[1:] if w[0].isupper() else new

    text = re.sub(r"[A-Za-zÄÖÜäöüß]{2,}", word, text)
    text = re.sub(r":;", ";", text)
    text = re.sub(r" +([,.;:!?])", r"\1", text)
    return re.sub(r"(?<=[a-zäöü]{2})([,;:])(?=[A-Za-zÄÖÜäöü])", r"\1 ", text)


def cut(lines, start, end=None):
    """Lines from the one matching [start] up to the one matching [end]."""
    a = next(i for i, l in enumerate(lines) if re.search(start, l))
    b = next((i for i, l in enumerate(lines) if i > a and end and re.search(end, l)), len(lines))
    return lines[a:b]


# Rules whose number the OCR lost: the first words say where they start.
GRACIAN_LOST = {
    41: "Nie übertreiben.", 51: "Zu wählen wissen.", 52: "Nie aus der Fassung", 55: "Warten können.",
    71: "Nicht ungleich sein.", 74: "Nicht von Stein sein.", 72: "Ein Mann von E", 73: "Vom Versehen Gebrauch", 75: "Sich ein heroisches",
    77: "Sich allen zu fügen", 88: "Das Betragen sei großartig", 237: "Nie um die Geheimnisse",
    248: "Der Letzte behalte", 251: "Man wende die menschlichen", 284: "Man sei nicht zudringlich",
}
# Rules on damaged pages, taken from the scan of the 1862 edition instead.
GRACIAN_1862 = (235, 262, 263, 292, 293, 294, 295)


def gracian():
    lines = cut(archive("balthasar-gracian-handorakel-und-kunst-der-weltklugheit-1942",
                        "Balthasar Gracian: Handorakel und Kunst der Weltklugheit (1942)"),
                r"^Alles hat heutzutage")
    start = {1: 0}
    for n, head in GRACIAN_LOST.items():
        start[n] = next(i for i, l in enumerate(lines) if l.startswith(head))
    # Page numbers stand alone too, but mostly in the middle of a sentence.
    full = [i for i, l in enumerate(lines) if l.strip()]
    cand = []
    for k, i in enumerate(full[1:-1], 1):
        if re.fullmatch(r" *\d{1,3} *", lines[i]):
            prev, after = lines[full[k - 1]].strip(), lines[full[k + 1]].strip()
            score = 2 if re.search(r"(?<![a-zäöüß])[—-]$", prev) else 1 if re.search(r"[.!?,]$", prev) else 0
            cand.append((i, int(lines[i]), score + (1 if re.match(r"[A-ZÄÖÜ„]", after) else -2)))
    best = {}  # longest plausible chain 2, 3, 4, …
    for j, (i, n, v) in enumerate(cand):
        if 2 <= n <= 300:
            prior = [(best[q][0] + v - 3 * (n - cand[q][1] - 1), q) for q in best
                     if cand[q][1] < n and cand[q][0] < i - 2]
            best[j] = max(prior + [(v - 3 * (n - 2), -1)])
    j = max(best, key=lambda q: best[q][0] - 3 * (300 - cand[q][1]))
    while j >= 0:
        start.setdefault(cand[j][1], cand[j][0] + 1)
        j = best[j][1]
    old = archive("handorakelundkun00grac")
    ch = []
    for n in range(1, 301):
        if n in GRACIAN_1862:
            at = next(i for i, l in enumerate(old) if re.fullmatch(rf"\W*{n if n != 263 else 262}\.\W*", l))
            end = next(i for i, l in enumerate(old) if re.fullmatch(rf"\W*{n + 1 if n != 262 else 264}\.\W*", l))
            part = old[at + 1:end]
            if n in (262, 263):
                k = next(i for i, l in enumerate(part) if l.startswith("Manche Dinge"))
                part = part[:k] if n == 262 else part[k:]
        else:
            if n not in start:
                raise ValueError(f"Handorakel: rule {n} not found")
            end = min((v for v in start.values() if v > start[n]), default=None)
            part = lines[start[n]:end]
        text = " ".join(ocr_paragraphs(part, lambda l: re.search(r"^\d* ?Weltklugheit ?\d*$|^\W*\d+ ?\W*$", l)))
        text = re.sub(r"(?<=[a-zäöüß][.!?])(?=[A-ZÄÖÜ])", " ", text)
        text = re.sub(r"^[^A-ZÄÖÜ]+|[\s—-]+$|[\s—-]+\d*$", "", text)
        text = text.replace("Enitschl", "Entschl").replace("N icht", "Nicht").replace("Manille'", "Manille")
        text = text.replace("Bergessen können", "Vergessen können").replace("Don der Reife", "Von der Reife")
        if n == 300:
            text = text[:text.rindex(".", 0, 1500) + 1]
        head = re.split(r"(?<=[a-zäöüß])[.:!?;] ", text, maxsplit=1)[0]
        ch.append({"title": f"{n}. {head if len(head) < 80 else head[:70].rsplit(' ', 1)[0] + ' …'}",
                   "text": text})
    return {"title": "Handorakel und Kunst der Weltklugheit", "author": "Baltasar Gracián",
            "source": "Übersetzung Arthur Schopenhauer, nach Scans bei archive.org", "chapters": ch}


def le_bon():
    lines = archive("gustave-le-bon-psychologie-der-massen-1922-168-s.-scan",
                    "Gustave Le Bon - Psychologie der Massen (1922, 168 S., Scan)")
    preface = cut(lines, r"^Vorwort\.", r"^Einleitung\.")
    body = cut(cut(lines, r"Verschwendung und progressiven"), r"^Einleitung\.")

    def drop(line):
        return re.search(r"^Le Bon, Psych|^\W*([IVXL]+|\d+)\W+(Vorwort|Einleitung|\w+ Buch)\.?$|"
                         r"^(Vorwort|Einleitung)\W+([IVXL]+|\d+)$|^[A-ZÄÖÜ].{8,70}[a-z]\. ?\d{1,3}$", line)

    parts, title, book, cur = [], "Vorwort", "", []
    i, lines = 0, preface[1:] + body
    while i < len(lines):
        st = lines[i].strip(" |:;")
        m = re.fullmatch(r"(\d)[.,] Kapitel\.", st)
        if re.fullmatch(r"(Erstes|Zweites|Drittes) Buch\.", st):
            book = st
            i += 1
            while not re.fullmatch(r"\W*\d[.,] Kapitel\.\W*", lines[i]):
                i += 1
            continue
        if st == "Einleitung." or m:
            parts.append((title, cur))
            i += 1
            head = []
            while not lines[i].strip():
                i += 1
            while lines[i].strip():
                head.append(lines[i].strip(" |.‘"))
                i += 1
            title = (f"{book} {m[1]}. Kapitel: " if m else "Einleitung: ") + " ".join(head)
            cur = []
            continue
        cur.append(lines[i])
        i += 1
    parts.append((title, cur))
    ch = []
    for t, c in parts:
        text = "\n\n".join(p for p in ocr_paragraphs(c, drop) if not re.match(r"^\d\) |Inhaltsverz", p))
        ch.append({"title": t.replace("Gefühlsieben", "Gefühlsleben").replace("Anschannugen", "Anschauungen"),
                   "text": re.sub(r"(?<=[a-zäöüß“])[!1235]\)", "", text).replace("Schlie-Bens", "Schließens")})
    return {"title": "Psychologie der Massen", "author": "Gustave Le Bon",
            "source": "Übersetzung Rudolf Eisler, Stuttgart 1922, nach einem Scan bei archive.org",
            "chapters": ch}


# Greek words the Fraktur OCR could not read.
GREEK = {
    "Aoyıfeoda": "λογίζεσθαι", "dlanevec dal": "διαλέγεσθαι", "Joutbec dat": "λογίζεσθαι",
    "Aoyos": "λόγος", "dtadsec dat": "διαλέγεσθαι", "Joyoc": "λόγος", "&rıag": "ἁπλῶς",
    "c t, relative": "κατά τι, relative", "drayoyn": "ἐπαγωγή", "ce h, axovooy de": "πάταξον μέν, ἄκουσον δέ",
    "rpaypoareıa": "πραγματεία", "Evoraoıg": "ἔνστασις",
    "& hey cohholg doxer, rut yes eL ane": "ἃ μὲν πολλοῖς δοκεῖ, ταῦτά γε εἶναι φαμέν",
    " 4 BD Nhlüngen.\n\nohne": " ohne", "sickere": "sichere",
}


def schopenhauer():
    lines = cut(archive("10703035"), r"^1\. Eristik\.", r"^Anhang\.")[1:]
    # Footnotes of the editor stand at the foot of the page.
    body, note = [], False
    for line in lines:
        if re.match(r"^\W{0,4}\) ", line):
            note = True
        if re.search(r"^\W*1\. Er\w{3,7}\W+\d+\W*$|^\W*\d+ I\. Abhand", line) or \
                (note and re.match(r"^Kunstgriff \d+\.", line)):
            note = False
        if not note:
            body.append(re.sub(r"[“\"]?\*?\*?[“\"]\)", "", line).replace("Keunstgriff", "Kunstgriff"))
    parts, title, cur = [], "Eristische Dialektik", []
    for line in body:
        m = re.match(r"^(Kunstgriff \d+|Letzter Kunstgriff)\b", line)
        if m and (m[1].startswith("Letzter") or f"{m[1]}." in line or f"{m[1]} (" in line):
            parts.append((title, cur))
            title, cur = m[1], []
        cur.append(line)
    parts.append((title, cur))

    def drop(line):
        return re.search(r"^\W*1\. Er\w{3,7}\W+\d+\W*$|^\W*\d+ I\. Abhand|Nachlaß\. \d|^2\. \w+griffe|^\d \*$", line)

    ch = []
    for t, c in parts:
        text = "\n\n".join(ocr_paragraphs(c, drop)).replace("Logit ", "Logik ").replace("sollteß", "sollte)")
        for wrong, right in GREEK.items():
            text = text.replace(wrong, right)
        ch.append({"title": t, "text": text.replace("der gange Leib", "der ganze Leib")})
    return {"title": "Eristische Dialektik", "author": "Arthur Schopenhauer",
            "source": "Aus dem handschriftlichen Nachlaß, hg. Julius Frauenstädt, Leipzig 1864, "
                      "nach einem Scan bei archive.org, ohne Fußnoten", "chapters": ch}


# The scan of this one page is blurred; restored from the legible words.
HUMBOLDT_PAGE_79 = """Wenn der menschliche Geist sich erkühnt, die Materie, d. h. die Welt
physischer Erscheinungen, zu beherrschen, wenn er bei denkender Betrachtung des Seienden die
reiche Fülle des Naturlebens, das Walten der freien und der gebundenen Kräfte zu durchdringen
strebt; so fühlt er sich zu einer Höhe erhoben, von der herab, bei weit hinschwindendem
Horizonte, ihm das Einzelne nur gruppenweise vertheilt, wie umflossen von leichtem Dufte
erscheint. Dieser bildliche Ausdruck ist gewählt, um den Standpunkt zu bezeichnen, aus dem wir
versuchen das Universum zu betrachten und in seinen beiden Sphären, der himmlischen und der
irdischen, anschaulich darzustellen. Das Gewagte eines solchen Unternehmens habe ich nicht
verkannt. Unter allen Formen der Darstellung, denen diese Blätter gewidmet sind, ist der
Entwurf eines allgemeinen Naturgemäldes um so schwieriger, als wir der Entfaltung
gestaltenreicher Mannigfaltigkeit nicht unterliegen, und nur bei großen, in der Wirklichkeit
oder in dem subjectiven Ideenkreise"""


def humboldt():
    lines = archive("10706408bsb")
    heads = [("Vorrede", r"^Vorrede\.", r"^Einleitende Betrachtungen"),
             ("Einleitende Betrachtungen", r"^Wenn ich es unternehme, nach langer", r"^Anmerkungen\."),
             ("Begrenzung und Behandlung", r"^In den allgemeinen Betrachtungen, mit denen", r"^Anmerkungen\."),
             ("Naturgemälde", r"^geschiedenen Massen verweilen sollen",
              r"^Anmerkungen\.")]
    ch = []
    for name, start, end in heads:
        part = cut(lines, start, end)
        if name == "Vorrede":
            part = part[1:]
        if name == "Naturgemälde":
            part = HUMBOLDT_PAGE_79.split("\n") + part
        text = "\n\n".join(re.sub(r" ?[⁰¹²³⁴-⁹]+", "", p) for p in ocr_paragraphs(part))
        parts = chunked(text, f"{name}, Teil")
        ch += parts if len(parts) > 1 else [{"title": name, "text": text}]
    return {"title": "Kosmos, Band 1", "author": "Alexander von Humboldt",
            "source": "Stuttgart und Tübingen 1845, nach einem Scan der Bayerischen Staatsbibliothek "
                      "bei archive.org, ohne Anmerkungen", "chapters": ch}


TEXTS = {
    "mark_aurel": mark_aurel,
    "angelus_silesius": angelus_silesius,
    "machiavelli_fuerst": machiavelli,
    "clausewitz_vom_kriege": clausewitz,
    "einstein_planck": einstein_planck,
    "tabula_smaragdina": tabula_smaragdina,
    "tao_te_king": laozi,
    "i_ging": iging,
    "platon_atlantis": platon,
    "upanishaden": upanishaden,
    "rosenkreuzer": rosenkreuzer,
    "humboldt_kosmos": humboldt,
    "gracian_handorakel": gracian,
    "schopenhauer_recht": schopenhauer,
    "le_bon_massen": le_bon,
}


def check(doc, tid):
    ch = doc["chapters"]
    if not ch:
        raise ValueError(f"{tid}: no chapters")
    total = sum(len(c["text"]) for c in ch)
    if total < 1500:
        raise ValueError(f"{tid}: only {total} characters")
    for c in ch:
        if not c["title"] or not c["text"]:
            raise ValueError(f"{tid}: empty chapter")
    return total


def main():
    out = sys.argv[1]
    want = sys.argv[2].split(",") if len(sys.argv) > 2 and sys.argv[2] else list(TEXTS)
    os.makedirs(out, exist_ok=True)
    failed, report = [], []
    for tid in want:
        path = os.path.join(out, tid + ".json")
        if os.path.exists(path) and json.load(open(path, encoding="utf-8")).get("rev"):
            # Proofread by hand (see schreibung.py): never replaced by a raw text.
            report.append(f"{tid}: geprüfte Fassung, bleibt")
            continue
        try:
            doc = TEXTS[tid]()
            doc["license"] = "gemeinfrei"
            total = check(doc, tid)
            with open(os.path.join(out, tid + ".json"), "w", encoding="utf-8") as f:
                json.dump(doc, f, ensure_ascii=False, indent=0)
            report.append(f"{tid}: {len(doc['chapters'])} Kapitel, {total} Zeichen")
            print(report[-1], flush=True)
        except Exception as e:  # noqa: BLE001 - report every text, fail at the end
            failed.append(tid)
            report.append(f"{tid}: FEHLER {type(e).__name__}: {str(e)[:200]}")
            print(report[-1], flush=True)
        time.sleep(1)
    # Keep what worked; the list shows what is missing (button stays hidden
    # in the app for those). Fail only when nothing at all came through.
    with open(os.path.join(out, "_status.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(report) + "\n")
    if len(failed) == len(want):
        sys.exit("kein Text geholt")


if __name__ == "__main__":
    main()
