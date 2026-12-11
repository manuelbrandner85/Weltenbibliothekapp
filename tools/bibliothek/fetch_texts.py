"""Fetches public-domain German original texts for the library teachings.

Runs on GitHub Actions (.github/workflows/bibliothek_texts.yml) and writes
assets/bibliothek/<id>.json as {"title", "source", "license",
"chapters": [{"title", "text"}]} for lib/screens/shared/lehre_screens.dart.

Sources: Project Gutenberg plain text and German Wikisource (MediaWiki API).
Only sources that allow automated access; nothing is scraped behind checks.

usage: python tools/bibliothek/fetch_texts.py <out_dir> [id,id]
"""
import json
import os
import re
import sys
import time
import urllib.parse
import urllib.request

UA = {"User-Agent": "Weltenbibliothek-Textabruf/1.0 (gemeinfreie Texte; github.com/manuelbrandner85)"}
CHUNK = 9000  # characters per part when a text has no chapters


def get(url):
    for attempt in range(3):
        try:
            req = urllib.request.Request(url, headers=UA)
            with urllib.request.urlopen(req, timeout=60) as r:
                return r.read().decode("utf-8")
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
    for m in soup.select(".mwe-math-element"):
        alt = m.find("img")
        tex = (alt.get("alt") if alt else m.get_text(" ")) or ""
        m.replace_with(" " + tex.strip() + " ")
    for br in soup.find_all("br"):
        br.replace_with("\n")
    blocks = []
    for el in soup.find_all(["h2", "h3", "h4", "p", "dd", "li", "div"], recursive=True):
        if el.name in ("div", "li") and el.find(["p", "div", "h2", "h3", "li"]):
            continue
        # no separator: links inside words must not get a space ("Maxwell s")
        t = re.sub(r"\s+", " ", el.get_text("")).strip()
        t = re.sub(r"\[\s*\d+\s*\]", "", t).strip()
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


TEXTS = {
    "mark_aurel": mark_aurel,
    "angelus_silesius": angelus_silesius,
    "machiavelli_fuerst": machiavelli,
    "clausewitz_vom_kriege": clausewitz,
    "einstein_planck": einstein_planck,
    "tabula_smaragdina": tabula_smaragdina,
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
