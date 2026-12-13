#!/usr/bin/env python3
"""Fetch complete public-domain German books and turn them into chapter JSON.

Sources: Project Gutenberg (plain text) and de.wikisource.org (rendered HTML).
Every book has its own rules in BOOKS: where the work starts and ends, what is
dropped (transcriber notes, printed contents, adverts, registers) and which
lines are chapter headings. Output format: see `book_json`.

Usage: fetch_books.py [--out DIR] [--status FILE] [--cache DIR] [--only id,id]
Standard library only. Exit code 1 if any book failed its checks; books that
were written before are kept in that case.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from dataclasses import dataclass, field
from hashlib import sha1
from html.parser import HTMLParser
from pathlib import Path
from typing import Callable, Optional

import schreibung

ROOT = Path(__file__).resolve().parents[2]
OUT_DIR = ROOT / "pages_extra" / "buecher" / "texte"
STATUS_FILE = ROOT / "pages_extra" / "buecher" / "status.json"
USER_AGENT = "public-domain-text-fetcher/1.0"
PG_URL = "https://www.gutenberg.org/cache/epub/{0}/pg{0}.txt"
PG_PAGE = "https://www.gutenberg.org/ebooks/{0}"
WS_API = "https://de.wikisource.org/w/api.php"
WS_PAGE = "https://de.wikisource.org/wiki/{0}"
PAUSE = 2.0  # seconds between requests
WS_PAUSE = 6.0  # Wikisource answers 429 when asked faster
TRIES = 6

OPEN, CLOSE = "\ue000", "\ue001"  # internal emphasis marks


# --------------------------------------------------------------------------
# Download
# --------------------------------------------------------------------------
class Fetcher:
    """Polite downloader: fixed pause, honours Retry-After, optional cache."""

    def __init__(self, cache: Optional[Path] = None, pause: float = PAUSE):
        self.cache, self.pause, self.last = cache, pause, 0.0
        if cache:
            cache.mkdir(parents=True, exist_ok=True)

    def get(self, url: str, cache_name: str, pause: float = 0.0) -> str:
        path = self.cache / cache_name if self.cache else None
        if path and path.exists():
            return path.read_text(encoding="utf-8-sig")
        text = self._download(url, max(pause, self.pause)).decode("utf-8-sig")
        if path:
            path.write_text(text, encoding="utf-8", newline="")
        return text

    def _download(self, url: str, pause: float) -> bytes:
        error: Exception = RuntimeError("no attempt made")
        for attempt in range(TRIES):
            wait = self.last + pause - time.monotonic()
            if wait > 0:
                time.sleep(wait)
            try:
                req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
                with urllib.request.urlopen(req, timeout=90) as resp:
                    return resp.read()
            except urllib.error.HTTPError as exc:
                error = exc
                if exc.code not in (429, 500, 502, 503, 504):
                    raise
                retry = exc.headers.get("Retry-After", "")
                delay = int(retry) if retry.isdigit() else 10 * 2 ** attempt
            except (urllib.error.URLError, TimeoutError, ConnectionError) as exc:
                error, delay = exc, 5 * 2 ** attempt
            finally:
                self.last = time.monotonic()
            if attempt < TRIES - 1:
                time.sleep(min(delay, 180))
        raise RuntimeError(f"Abruf fehlgeschlagen: {url}: {error}")


# --------------------------------------------------------------------------
# Inline markup
# --------------------------------------------------------------------------
SUP = str.maketrans("0123456789+-=()n", "⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻⁼⁽⁾ⁿ")
SUB = str.maketrans("0123456789+-=()", "₀₁₂₃₄₅₆₇₈₉₊₋₌₍₎")


def scripts(text: str) -> str:
    """`x^{2}` -> x², `H_{2}O` -> H₂O, other indices -> x_Index."""
    def conv(table: dict, sign: str) -> Callable[[re.Match], str]:
        def run(m: re.Match) -> str:
            inner = m.group(1).replace("–", "-").replace("−", "-")
            if inner and all(ord(c) in table for c in inner):
                return inner.translate(table)
            return (sign if sign == "_" else "") + inner
        return run
    text = re.sub(r"\^\{([^{}]*)\}", conv(SUP, "^"), text)
    text = re.sub(r"\^(\d)(?!\d)", conv(SUP, "^"), text)
    return re.sub(r"_\{([^{}]*)\}", conv(SUB, "_"), text)


def mark(text: str, emph: str, strip: str) -> str:
    """Turn the transcriber's paired marker characters into OPEN/CLOSE."""
    for ch in strip:
        c = re.escape(ch)
        text = re.sub(rf"{c}(?=\S)([^{c}]+?)(?<=\S){c}", r"\1", text, flags=re.S)
    for ch in emph:
        c = re.escape(ch)
        text = re.sub(rf"{c}(?=\S)([^{c}]+?)(?<=\S){c}", rf"{OPEN}\1{CLOSE}", text, flags=re.S)
    return text


def finish(text: str) -> str:
    """Flatten nested emphasis and emit `*..*`, closed and reopened per line."""
    text = text.replace("*", "∗")
    out, depth = [], 0
    for c in text:
        if c == OPEN:
            depth += 1
            if depth == 1:
                out.append("*")
        elif c == CLOSE:
            if depth:
                depth -= 1
                if depth == 0:
                    out.append("*")
        elif c == "\n" and depth:
            out.append("*\n*")
        else:
            out.append(c)
    if depth:
        out.append("*")
    text = "".join(out)
    text = re.sub(r"\*\*", "", text)
    text = re.sub(r"(?<!-)--(?!-)", "–", text)  # typewriter dash
    text = re.sub(r"(?<=\S) {2}(?=\S)", " ", text)
    return tidy_stars(text)


def tidy_stars(text: str) -> str:
    """Move blanks out of `* ..*` pairs; every second star closes."""
    parts = text.split("*")
    if len(parts) % 2 == 0:  # unbalanced: drop the last star
        parts[-2:] = [parts[-2] + parts[-1]]
    for i in range(1, len(parts), 2):
        inner = parts[i]
        core = inner.strip()
        if not core:
            parts[i - 1] += inner + parts[i + 1]
            parts[i], parts[i + 1] = None, None
            continue
        lead = inner[: len(inner) - len(inner.lstrip())]
        tail = inner[len(inner.rstrip()):]
        parts[i - 1] += lead
        parts[i + 1] = tail + parts[i + 1]
        parts[i] = core
    if None in parts:
        merged, buf = [], None
        for i, p in enumerate(parts):
            if p is None:
                continue
            if i % 2 == 0:
                buf = p if buf is None else buf + p
            else:
                merged += [buf, p]
                buf = ""
        merged.append(buf or "")
        parts = merged
    return "*".join(parts)


def plain(text: str) -> str:
    """Heading text: no emphasis, no footnote anchors, single spaces."""
    text = text.replace(OPEN, "").replace(CLOSE, "")
    text = re.sub(r"\s*\[\d{1,4}\]", "", text)
    return re.sub(r"\s+", " ", text).strip()


# --------------------------------------------------------------------------
# Plain-text paragraphs
# --------------------------------------------------------------------------
@dataclass
class Para:
    lines: list[str]
    gap: int  # blank lines before

    @property
    def indent(self) -> int:
        return min(len(l) - len(l.lstrip()) for l in self.lines)

    @property
    def text(self) -> str:
        return " ".join(l.strip() for l in self.lines)


def gutenberg_body(raw: str) -> str:
    raw = raw.replace("\r\n", "\n").replace("\r", "\n").replace("\u00a0", " ")
    start = re.search(r"\*\*\* ?START OF (?:THE|THIS) PROJECT GUTENBERG[^\n]*\n", raw)
    end = re.search(r"\*\*\* ?END OF (?:THE|THIS) PROJECT GUTENBERG", raw)
    if not start or not end or end.start() <= start.end():
        raise ValueError("keine Gutenberg-Textdatei (START/END-Marke fehlt)")
    body = raw[start.end(): end.start()]
    return re.sub(r"\n *End of (?:the )?Project Gutenberg[^\n]*(?:\n[^\n]+)*\s*\Z", "\n", body)


def paragraphs(lines: list[str]) -> list[Para]:
    out, cur, gap = [], [], 0
    for line in lines + [""]:
        if line.strip():
            cur.append(line.rstrip())
        else:
            if cur:
                out.append(Para(cur, gap))
                cur, gap = [], 0
            gap += 1
    return out


def wrap_width(paras: list[Para]) -> int:
    """Typical full line length of running prose."""
    lengths = sorted(len(l) for p in paras if len(p.lines) > 3 for l in p.lines[:-1])
    return lengths[int(len(lengths) * 0.9)] if lengths else 72


def is_verse(lines: list[str], width: int) -> bool:
    """True if lines end although the next word would still have fitted."""
    if len(lines) < 2:
        return False
    short = 0
    for a, b in zip(lines, lines[1:]):
        room = width - len(a.rstrip())
        if room > len(b.split()[0]) + 4:
            short += 1
    return short / (len(lines) - 1) > (0.5 if len(lines) > 2 else 0.99)


def is_table(lines: list[str]) -> bool:
    if len(lines) > 1 and all(l.strip()[0] in "|+" for l in lines):
        return True
    runs = sum(1 for l in lines if re.search(r"\S {3,}\S", l))
    return runs >= 2 and runs >= len(lines) * 0.4


def table_rows(lines: list[str]) -> str:
    """One line per row, cells separated by ` | `."""
    rows = []
    for l in lines:
        s = l.strip()
        if re.fullmatch(r"[-=+|_\s·.]+", s):
            continue
        s = re.sub(r"^\||\|$", "", s).strip()
        rows.append(re.sub(r"\s*\|\s*", " | ", re.sub(r" {3,}", " | ", s)))
    return "\n".join(rows)


def table_columns(lines: list[str]) -> str:
    """Wrapped cells: join every column top to bottom, cells with ` | `."""
    width = max(map(len, lines))
    rows = [l.ljust(width) for l in lines]
    blank = [all(r[i] == " " for r in rows) for i in range(width)]
    cols, start = [], None
    for i in range(width + 1):
        empty = i >= width or (blank[i] and (i + 1 >= width or blank[i + 1]))
        if not empty and start is None:
            start = i
        elif empty and start is not None:
            cols.append((start, i + 1))
            start = None
    if len(cols) < 2:
        return ""
    cells = []
    for a, b in cols:
        cell = " ".join(r[a:b].strip() for r in rows if r[a:b].strip())
        cells.append(re.sub(r"(?<=[a-zäöüß])- (?=[a-zäöüß])", "", cell))
    return " | ".join(cells)


# --------------------------------------------------------------------------
# Book rules
# --------------------------------------------------------------------------
@dataclass
class Head:
    """Heading rule, matched against the whole cleaned paragraph."""
    rx: str
    level: object = 1        # 1, 2, "2p" (prefix for following level 2), "h", "-" (drop)
    join: int = 0            # take up to n following short paragraphs as title
    gap: int = 0             # blank lines needed before
    within: str = ""         # only while the current level-1 title matches
    joiner: str = " – "
    maxlen: int = 160        # longest paragraph accepted as joined title
    title: object = None     # str or callable(match) for the final title
    chain: bool = False      # no gap needed right behind another heading


@dataclass
class Book:
    id: str
    title: str
    author: str
    year: int
    subtitle: str = ""
    translator: str = ""
    pg: int = 0
    start: str = ""                    # regex: first kept line
    end: str = ""                      # regex: first dropped line at the end
    drops: list = field(default_factory=list)   # (from-regex, to-regex)
    heads: list = field(default_factory=list)
    emph: str = ""
    strip: str = ""
    prep: Optional[Callable[[str], str]] = None
    notes: str = ""                    # regex of the line opening a notes part
    first: str = "Vorspann"            # title for text before the first heading
    single: str = "p"                  # type of single indented lines
    table: str = "rows"
    titles: dict = field(default_factory=dict)  # printed title -> nicer title
    recase: bool = False               # ALL-CAPS titles -> normal spelling
    min_chars: int = 0
    verse: str = ""                    # level-1 titles whose text is verse
    toc: tuple = ()                    # printed contents lines = level-2 heads
    loader: Optional[Callable] = None  # non-Gutenberg source
    source: str = ""
    source_url: str = ""


class Builder:
    """Collects chapters and puts footnotes behind the chapter they belong to."""

    def __init__(self, first: str):
        self.first = first
        self.chapters: list[dict] = []
        self.prefix = ""
        self.level1 = ""

    def chapter(self, title: str, level: object, raw: str = "") -> None:
        if level == 1:
            self.prefix, self.level1 = "", title
        elif level == "2p":
            self.prefix = title.split(" – ")[0]
        elif self.prefix:
            prev = self.chapters[-1]
            if prev["holder"] and not prev["blocks"] and prev["title"] == self.prefix:
                self.chapters.pop()
                raw = prev["raw"] + raw
            title = f"{self.prefix} – {title}"
        self.chapters.append({
            "title": title, "level": 1 if level == 1 else 2, "blocks": [], "notes": [],
            "raw": raw, "holder": level == "2p",
        })

    def add(self, kind: str, text: str) -> None:
        if not self.chapters:
            self.chapter(self.first, 1)
        self.chapters[-1]["blocks"].append([kind, text])

    def note(self, number: str, text: str) -> None:
        if not self.chapters:
            self.chapter(self.first, 1)
        self.chapters[-1]["notes"].append([number, text])

    def split_large(self) -> None:
        """Cut oversized chapters at their inner headings."""
        result = []
        for c in self.chapters:
            size = sum(len(x) for _, x in c["blocks"] + c["notes"])
            heads = [i for i, b in enumerate(c["blocks"]) if b[0] == "h"]
            if size <= MAX_CHAPTER or len(heads) < 2:
                result.append(c)
                continue
            parts = [c["blocks"][a:b] for a, b in zip(heads, heads[1:] + [None])]
            labels = [p[0][1].rstrip(".") for p in parts]
            if all(x.isdigit() for x in labels):  # bare numbers: group them
                groups: list[list] = []
                for label, part in zip(labels, parts):
                    if groups and sum(len(x) for _, x in groups[-1][2]) < MAX_CHAPTER // 3:
                        groups[-1][1] = label
                        groups[-1][2] += part
                    else:
                        groups.append([label, label, list(part)])
                labels = [f"Abschnitt {a}" if a == b else f"Abschnitte {a} bis {b}" for a, b, _ in groups]
                parts = [g[2] for g in groups]
            else:
                labels = [p[0][1] for p in parts]
                parts = [p[1:] for p in parts]
            lead = c["blocks"][:heads[0]]
            pieces = [{**c, "title": label if c["level"] == 1 else f"{c['title']} – {label}",
                       "level": 2, "blocks": part, "notes": [], "raw": "", "holder": False}
                      for label, part in zip(labels, parts)]
            pieces[-1]["notes"] = c["notes"]
            if lead or c["level"] == 1:
                result.append({**c, "blocks": lead, "notes": []})
            else:
                pieces[0]["raw"] = c["raw"]
            result += pieces
        self.chapters = result

    def merge_tiny(self) -> None:
        """Cross-reference entries ("siehe ...") stay with the entry before."""
        result: list[dict] = []
        for c in self.chapters:
            size = sum(len(x) for _, x in c["blocks"])
            if (result and c["level"] == 2 == result[-1]["level"] and 0 < size < 120
                    and not c["holder"] and not result[-1]["holder"]):
                result[-1]["blocks"] += [["h", c["title"]]] + c["blocks"]
                result[-1]["notes"] += c["notes"]
            else:
                result.append(c)
        self.chapters = result

    def settle_notes(self) -> None:
        """Move each note to the nearest earlier chapter holding its anchor."""
        texts = [c["raw"] + "\n".join(b[1] for b in c["blocks"]) for c in self.chapters]
        anchors = [set(re.findall(r"\[(\d{1,4}[a-z]?|\*+|[A-C])\]", t.replace("∗", "*"))) for t in texts]
        result: list[list] = [[] for _ in self.chapters]
        for i, chap in enumerate(self.chapters):
            last = i
            for number, text in chap["notes"]:
                home = next((k for k in range(i, -1, -1) if number in anchors[k]), None)
                if home is None:
                    home = last
                last = home
                result[home].append((number, text))
        for chap, notes in zip(self.chapters, result):
            chap["notes"] = notes

    def result(self) -> list[dict]:
        self.split_large()
        self.merge_tiny()
        self.settle_notes()
        self.split_large()  # again: the notes now count where they belong
        self.settle_notes()
        out = []
        # a bare group heading right before another heading joins that heading
        for c, d in zip(self.chapters, self.chapters[1:]):
            if c["level"] == 2 == d["level"] and not (c["blocks"] or c["notes"] or c["holder"]):
                group = c["title"].split(" – ")[0] + " – "
                d["title"], c["title"] = f"{c['title']} – {d['title'].removeprefix(group)}", ""
        self.chapters = [c for c in self.chapters if c["title"]]
        for i, c in enumerate(self.chapters):
            blocks = [{"t": t, "x": x} for t, x in c["blocks"]]
            if not blocks:  # part title only: list its sections
                subs = []
                group = c["title"].split(" – ")[0] + " – "
                for d in self.chapters[i + 1:]:
                    if d["level"] <= c["level"] and not (
                            c["holder"] and d["title"].startswith(group)):
                        break
                    subs.append(d["title"].removeprefix(group))
                if not subs and c["holder"] and i + 1 < len(self.chapters):
                    subs = [d["title"] for d in self.chapters[i + 1:i + 2]]
                if not subs and not c["notes"]:
                    raise ValueError(f"leeres Kapitel: {c['title']}")
                blocks = [{"t": "v", "x": "\n".join(subs)}] if subs else []
            blocks += [{"t": "n", "x": x} for _, x in c["notes"]]
            out.append({"title": c["title"], "level": c["level"], "blocks": blocks})
        return out


MAX_CHAPTER = 120_000  # characters; larger chapters are cut at inner headings
NOTE_MORE = "\ue010"  # further paragraph of the same footnote
NOTE_START = re.compile(r"^\s*\[(\d{1,4}[a-z]?|\*+|[A-C])\][:.]?\s+(?=\S)")
PRINTER = re.compile(r"(K\. u\. K\. Hofbuch|Druck (von|der) |Buchdruckerei).{0,90}$")
SEPARATOR = re.compile(r"[\s*·.\-–—_=~#+†⁂]+")


def cut_lines(book: Book, body: str) -> list[str]:
    lines = body.split("\n")

    def find(rx: str, begin: int = 0) -> int:
        for i in range(begin, len(lines)):
            if re.search(rx, lines[i].strip()):
                return i
        raise ValueError(f"Marke nicht gefunden: {rx}")

    first = find(book.start) if book.start else 0
    last = find(book.end, first) if book.end else len(lines)
    lines = lines[first:last]
    for begin, stop in book.drops:
        a = find(begin)
        b = find(stop, a + 1) if stop else len(lines)
        lines[a:b] = [""] * 4
    return lines


def tidy_title(title: str) -> str:
    """Drop the printed full stop (or comma) behind headings."""
    parts = [p if re.search(r"\b[IVXLC]+\.$", p) else re.sub(r"(?:(?<=\w{3})|(?<=[)“»]))[.,:]$", "", p)
             for p in title.replace(" -- ", " — ").split(" – ")]
    return " – ".join(parts)


class Recaser:
    """ALL-CAPS headings -> spelling most often used in the running text."""
    ROMAN = re.compile(r"[IVXLC]+")

    def __init__(self, body: str):
        forms: dict[str, dict[str, int]] = {}
        for word in re.findall(r"[^\W\d_]+", body):
            if not (word.isupper() and len(word) > 1):
                counts = forms.setdefault(word.lower(), {})
                counts[word] = counts.get(word, 0) + 1
        self.best = {k: max(v, key=v.get) for k, v in forms.items()}

    def __call__(self, title: str) -> str:
        return " – ".join(self.part(p) for p in title.split(" – "))

    def part(self, text: str) -> str:
        letters = [c for c in text if c.isalpha()]
        if len(letters) < 3 or not all(c.isupper() or c == "ß" for c in letters):
            return text

        def word(m: re.Match) -> str:
            w = m.group(0)
            if self.ROMAN.fullmatch(w):
                return w
            return self.best.get(w.lower(), w.capitalize())
        out = re.sub(r"[^\W\d_]+", word, text)
        return re.sub(r"^([^\w]*(?:[IVXLC\d]+\. )?)(\w)", lambda m: m.group(1) + m.group(2).upper(), out)


def toc_heads(book: Book, body: str) -> list[Head]:
    """Headings named exactly as in the printed contents."""
    if not book.toc:
        return []
    begin, stop = book.toc
    lines = [l.strip() for l in body.split("\n")]
    a = next(i for i, l in enumerate(lines) if re.search(begin, l))
    b = next(i for i in range(a + 1, len(lines)) if re.search(stop, lines[i])) + 1
    names = [l for l in lines[a + 1:b] if l and not re.fullmatch(r"\w+ Theil\.?", l)]
    return [Head(re.escape(plain(n).rstrip(".")) + r"\.?", 2) for n in names]


def parse_plain(book: Book, raw: str) -> list[dict]:
    body = gutenberg_body(raw)
    if book.prep:
        body = book.prep(body)
    paras = paragraphs(cut_lines(book, body))
    if paras:
        paras[0].gap = 99
    width = wrap_width(paras)
    out = Builder(book.first)
    heads = toc_heads(book, body) + book.heads
    rules = [(re.compile(h.rx), h) for h in heads]
    recase = Recaser(body) if book.recase else (lambda t: t)
    in_notes, open_note, after_head = False, None, False
    i = 0

    def inline(text: str) -> str:
        return finish(scripts(mark(text.replace(NOTE_MORE, ""), book.emph, book.strip)))

    def clean_head(p: Para) -> str:
        return plain(scripts(mark(p.text, book.emph, book.strip)))

    def match_head(p: Para):
        if len(p.text) > 330 or NOTE_START.match(p.lines[0]):
            return None
        text = clean_head(p)
        for rx, h in rules:
            if (p.gap < h.gap and not (h.chain and after_head)) or (h.within and not re.search(h.within, out.level1)):
                continue
            m = rx.fullmatch(text)
            if m:
                return h, m, text
        return None

    while paras and PRINTER.match(paras[-1].text.strip()):
        paras.pop()
    while i < len(paras):
        p = paras[i]
        i += 1
        # illustrations, possibly spanning paragraphs
        if re.match(r"\s*\[Illustration", p.text):
            block = [p.text]
            while sum(t.count("[") - t.count("]") for t in block) > 0 and i < len(paras):
                block.append(paras[i].text)
                i += 1
            joined = " ".join(block)
            for cap in re.findall(r"\[Illustration:?\s*(.*?)\s*\](?=\s*(?:\[Illustration|$))", joined):
                if cap:
                    out.add("n", inline(f"[Abbildung: {cap}]"))
            continue
        side = re.fullmatch(r"\s*\[Sidenote: (.*)\]", p.text)
        if side:
            out.add("h", plain(inline(side.group(1)).replace("*", "")))
            continue
        if book.notes and re.fullmatch(book.notes, clean_head(p)):
            in_notes, open_note = True, None
            continue
        hit = match_head(p)
        after_head = bool(hit)
        if hit:
            in_notes, open_note = False, None
            h, m, title = hit
            if h.level == "-":
                continue
            raw_title = p.text
            taken = 0
            while taken < h.join and i < len(paras):
                q = paras[i]
                if match_head(q) or len(q.text) > h.maxlen or NOTE_START.match(q.lines[0]):
                    break
                if taken and q.gap > 1 and q.gap >= paras[i - 1].gap + 1:
                    break
                title += h.joiner + clean_head(q)
                raw_title += " " + q.text
                i += 1
                taken += 1
            if callable(h.title):
                title = h.title(m, title)
            elif h.title:
                title = str(h.title)
            title = recase(tidy_title(title))
            title = book.titles.get(title, title)
            if h.level == "h":
                out.add("h", title)
                anchors = re.findall(r"\[\d{1,4}\]", raw_title)
                if anchors:
                    out.chapters[-1]["raw"] += " ".join(anchors)
            else:
                out.chapter(title, h.level, raw_title)
            continue
        if SEPARATOR.fullmatch(p.text.replace(NOTE_MORE, "")):
            continue
        forced = bool(book.verse and re.search(book.verse, out.level1))
        table = not forced and book.table != "none" and is_table(p.lines)
        verse = forced or (not table and is_verse(p.lines, width))
        note = NOTE_START.match(p.lines[0])
        if note:
            first = p.lines[0][note.end():]
            lines = [first] + p.lines[1:]
            if table:
                text = table_rows(lines)
            elif is_verse(p.lines, width) and len(p.lines) > 3:
                text = "\n".join(l.strip() for l in lines)
            else:
                text = " ".join(l.strip() for l in lines)
            open_note = p.indent
            out.note(note.group(1), f"[{note.group(1)}] " + inline(text))
            continue
        if in_notes or p.lines[0].startswith(NOTE_MORE) or (open_note and p.indent >= open_note and p.gap <= 1):
            text = table_rows(p.lines) if table else ("\n" if verse else " ").join(
                l.strip(NOTE_MORE + " ") for l in p.lines)
            out.chapters[-1]["notes"].append(["", inline(text)])
            continue
        open_note = None
        if table:
            text = table_columns(p.lines) if book.table == "columns" else ""
            out.add("v", inline(text or table_rows(p.lines)))
        elif (verse and (len(p.lines) > 1 or forced)) or (
                len(p.lines) == 1 and p.indent >= 4 and book.single == "v"):
            base = p.indent
            text = "\n".join(l[base:].replace("    ", "\u2003").strip(" ") for l in p.lines)
            out.add("v", inline(text))
        else:
            kind = "q" if p.indent >= 2 and len(p.lines) > 1 else "p"
            out.add(kind, inline(re.sub(r"(?<=\S) {3,}(?=\S)", "\u2003", p.text)))
    return out.result()


# --------------------------------------------------------------------------
# Wikisource
# --------------------------------------------------------------------------
class WikiText(HTMLParser):
    """Rendered Wikisource page -> list of [type, text]; editors' parts skipped."""
    SKIP_CLASS = re.compile(
        r"\b(ws-noexport|noprint|PageNumber|pagenum|ws-pagenum|mw-editsection|navigation|"
        r"mw-cite-backlink|AndereVersion|error|catlinks)\b")
    VOID = {"br", "img", "hr", "input", "meta", "link", "source", "wbr", "col", "area"}
    BLOCK = {"p", "div", "li", "blockquote", "dd", "dt", "center", "tr", "dl", "ul", "ol"}

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.blocks: list[list] = []
        self.buf: list[str] = []
        self.stack: list[tuple] = []
        self.skip = 0
        self.kind = "p"

    def flush(self) -> None:
        text = "".join(self.buf)
        self.buf = []
        opened = text.count(OPEN) - text.count(CLOSE)
        if opened > 0:  # emphasis running across blocks
            text += CLOSE * opened
            self.buf = [OPEN * opened]
        text = re.sub(r"[ \t\r\f\v\u00a0]+", " ", text)
        text = re.sub(r" ?\n ?", "\n", text).strip()
        if text.strip(OPEN + CLOSE + " \n_"):
            self.blocks.append([self.kind, text])

    def handle_starttag(self, tag, attrs):
        if tag == "br":
            if not self.skip:
                self.buf.append("\n")
            return
        if tag in self.VOID:
            return
        a = dict(attrs)
        cls, style = a.get("class") or "", (a.get("style") or "").replace(" ", "")
        skip = (
            tag in ("style", "script", "figure", "audio")
            or bool(self.SKIP_CLASS.search(cls)) or "display:none" in style
            or a.get("id") in ("Textdaten", "GesprochenerText", "toc")
            or (tag == "table" and "#ws-" in str(attrs))
            or (tag == "li" and "cite_note-WS" in (a.get("id") or ""))
            or (tag == "sup" and "cite_ref-WS" in (a.get("id") or ""))
        )
        kind, emph = None, False
        if skip or self.skip:
            self.skip += 1
            self.stack.append((tag, True, self.kind, False))
            return
        if tag in self.BLOCK or re.fullmatch(r"h[1-6]", tag) or tag == "table":
            self.flush()
            if re.fullmatch(r"h[1-6]", tag):
                kind = "h"
            elif "poem" in cls:
                kind = "v"
            elif tag == "li" and "cite_note" in (a.get("id") or ""):
                kind = "n"
            elif "text-align:center" in style or tag == "center":
                kind = "c"
        elif tag in ("i", "em", "b", "strong") or "letter-spacing" in style or "italic" in style:
            emph = True
            self.buf.append(OPEN)
        elif tag == "td" and self.buf:
            self.buf.append(" | ")
        self.stack.append((tag, False, self.kind, emph))
        if kind and self.kind not in ("n", "v"):
            self.kind = kind

    def handle_endtag(self, tag):
        if tag in self.VOID or not any(s[0] == tag for s in self.stack):
            return
        while self.stack:
            name, skipped, kind, emph = self.stack.pop()
            if skipped:
                self.skip -= 1
            else:
                if emph:
                    self.buf.append(CLOSE)
                if name in self.BLOCK or re.fullmatch(r"h[1-6]", name):
                    self.flush()
                self.kind = kind
            if name == tag:
                break

    def handle_data(self, data):
        if not self.skip:
            self.buf.append(data.replace("\n", " "))


def wiki_blocks(html: str) -> list[list]:
    parser = WikiText()
    parser.feed(html)
    parser.close()
    parser.flush()
    # the boxed metadata table precedes the text; drop editors' notes
    out, dropping = [], False
    for kind, text in parser.blocks:
        if kind == "h":
            dropping = bool(re.search(r"Anmerkungen \(Wikisource\)|Informationen und weitere", plain(text)))
            if dropping or re.fullmatch(r"Text|Fußnoten der Vorlage", plain(text)):
                continue
        if not dropping:
            out.append([kind, text])
    return out


# --------------------------------------------------------------------------
# Per-source preparation of the raw text
# --------------------------------------------------------------------------
def link_numbered_notes(body: str, note_rx: str) -> str:
    """Notes printed as `(12) text` / `12 text` with `(12)` anchors -> `[12]`.

    Only the last `(n)` glued to a word before note n counts as its anchor, so
    years and enumerations in brackets stay untouched.
    """
    edits, floor = [], 0
    for m in re.finditer(note_rx, body, flags=re.M):
        num = m.group("n")
        anchors = list(re.finditer(rf"(?<=\S)\({num}\)", body[:m.start()]))
        edits.append((m.start(), m.end(), f"  [{num}] "))
        if anchors:
            a = anchors[-1]
            edits.append((a.start(), a.end(), f"[{num}]"))
    for a, b, new in sorted(edits, reverse=True):
        body = body[:a] + new + body[b:]
    return body


def bracket_notes(body: str) -> str:
    """`[Footnote 3: ... ]` (several paragraphs possible) -> `[3] ...`."""
    out, pos = [], 0
    marks = list(re.finditer(r"^ *\[(?:Footnote|Fußnote) (\d+[a-z]?|\*+|[A-C]): ?", body, flags=re.M))
    for m, after in zip(marks, marks[1:] + [None]):
        depth, i = 1, m.end()
        limit = after.start() if after else len(body)  # guards against a missing "]"
        while depth and i < limit:
            depth += {"[": 1, "]": -1}.get(body[i], 0)
            i += 1
        text = re.sub(r"\n[ \t]*\n+[ \t]*(?=\S)", "\n\n" + NOTE_MORE, re.sub(r"\]\s*$", "", body[m.end(): i]))
        out += [body[pos:m.start()], f"[{m.group(1)}] {text}"]
        pos = i
    return "".join(out) + body[pos:]


def prep_einstein(body: str) -> str:
    return re.sub(r"sqrt ?\(", "√(", body)


def prep_freud(body: str) -> str:
    return link_numbered_notes(body, r"^ {2}\((?P<n>\d{1,3})\) ")


def prep_humboldt(body: str) -> str:
    body = re.sub(r"(?m)^([_*])( +\d{1,3} )(?=\S)", r"\2\1", body)
    body = re.sub(r" ?(?<!_)__(?!_) ?", " ", body)
    # notes stand between a dashed line and the next chapter
    parts = re.split(r"(?m)^ *-{10,} *$", body)
    for i in range(1, len(parts)):
        head = re.match(r"(.*?)(?=^ *\w+ KAPITEL|\Z)", parts[i], flags=re.M | re.S).group(1)
        if re.match(r"\s*\d{1,3} \S", head):
            fixed = re.sub(r"(?m)^ {1,9}(\d{1,3}) (?=\S)", r"§§\1§§", head)
            parts[i] = fixed + parts[i][len(head):]
    return link_numbered_notes("\n".join(parts), r"^§§(?P<n>\d{1,3})§§")


def prep_humboldt4(body: str) -> str:
    body = re.sub(r"(?m)^=+$", "\n", body)
    return re.sub(r"\[\^(\d+)\]:?", r"[\1]", body)


def prep_buddha(body: str) -> str:
    body = re.sub(r"(?m)^ {45,}\d{1,3}(?: +\d{1,3})?\n", "", body)      # page refs alone
    body = re.sub(r"(?m)(?<=\S) {3,}\d{1,3}(?: +\d{1,3})?$", "", body)  # ... in the margin
    body = re.sub(r"(?m)^ *\w+ +Theil +\w+ Rede *$", "", body)           # running head
    body = re.sub(r"(?m) {3,}S \d+ T$", "", body)
    body = re.sub(r"(?m)^\[(\*+|[A-C]):? ", r"[Fußnote \1: ", body)
    return bracket_notes(body)


def prep_jenseits(body: str) -> str:
    return re.sub(r"(?m)^(\d+\.)\n(?=\S)", r"\1\n\n", body)


def prep_sagen(body: str) -> str:
    return re.sub(r"(?<=\S) \+(?=\s)", "+", body.replace("+Eingenossenschaft~", "Eingenossenschaft"))


def prep_verse_numbers(body: str) -> str:
    # stanza numbers at the line end, sometimes without any space before them
    body = re.sub(r'(?m)(?<=\S) {2,}(\d{1,4})$|(?<=[,.;:!?"]) ?(\d{2,4})$',
                  lambda m: "\u2003" + (m.group(1) or m.group(2)), body)
    return re.sub(r"(?<=\S) {3}(?=\S)", " ", body)


def prep_soldan(body: str) -> str:
    return body.replace("[+]", "†")


def ws_page(fetch: Fetcher, title: str) -> str:
    query = urllib.parse.urlencode({
        "action": "parse", "page": title, "prop": "text", "format": "json",
        "formatversion": "2", "disabletoc": "1", "disableeditsection": "1", "maxlag": "5"})
    name = "ws_" + sha1(title.encode()).hexdigest()[:16] + ".json"
    data: dict = {}
    for attempt in range(TRIES):
        data = json.loads(fetch.get(f"{WS_API}?{query}", name, WS_PAUSE))
        if "parse" in data:
            return data["parse"]["text"]
        if fetch.cache:
            (fetch.cache / name).unlink(missing_ok=True)
        if data.get("error", {}).get("code") != "maxlag":
            break
        time.sleep(10 * (attempt + 1))
    raise RuntimeError(f"Wikisource-Seite nicht lesbar: {title}: {data.get('error')}")


def ws_inline(text: str) -> str:
    text = re.sub(r"\[WS \d+\]", "", text)  # marks of Wikisource editors
    return finish(re.sub(r" ?\n ?", "\n", text))


def ws_emit(out: Builder, blocks: list[list]) -> None:
    number = 0
    for kind, text in blocks:
        if SEPARATOR.fullmatch(text.replace(OPEN, "").replace(CLOSE, "").replace("\n", " ")):
            continue
        if kind == "n":
            number += 1
            note = ws_inline(text.replace("\n", " ").lstrip("↑ "))
            out.chapters[-1]["blocks"].append(["n", f"[{number}] {note}"])
        elif kind in "hc":
            out.add("h", plain(text))
        elif kind == "v":
            out.add("v", ws_inline(text))
        else:
            out.add("v" if "\n" in text else "p", ws_inline(text.strip("| ")))


def load_manifest(book: Book, fetch: Fetcher) -> tuple[list[dict], int]:
    blocks = wiki_blocks(ws_page(fetch, "Manifest der Kommunistischen Partei (1848)"))
    size = sum(len(x) for _, x in blocks)
    out = Builder("Vorrede")
    start = next(i for i, (k, x) in enumerate(blocks) if x.lstrip(OPEN).startswith("Ein Gespenst"))
    for kind, text in blocks[start:]:
        m = re.fullmatch(r"([IV]+)\. (.+)", plain(text))
        if kind == "c" and m:
            out.chapter(tidy_title(f"{m.group(1)}. {m.group(2)}"), 1)
        else:
            ws_emit(out, [[kind, text]])
    return out.result(), size


def ws_next(html: str) -> str:
    m = re.search(r'title="([^"]+)"><b>&gt;&gt;&gt;', html)
    return m.group(1).replace("&amp;", "&").replace("&#039;", "'") if m else ""


def load_grimm(book: Book, fetch: Fetcher, volume: int, count: int) -> tuple[list[dict], int]:
    """Preface from the volume page, then the tales along the `next` links."""
    page = f"Kinder- und Haus-Märchen Band {volume} ({1812 if volume == 1 else 1815})"
    html = ws_page(fetch, page)
    blocks = wiki_blocks(html)
    size = sum(len(x) for _, x in blocks)
    out = Builder("Vorrede")
    a = next(i for i, (k, x) in enumerate(blocks) if re.fullmatch(r"Vorrede\.?", plain(x)))
    b = next(i for i, (k, x) in enumerate(blocks) if i > a and re.fullmatch(r"Inhalt\.?", plain(x)))
    out.chapter("Vorrede", 1)
    ws_emit(out, blocks[a + 1:b])
    ws_emit(out, [x for x in blocks[b:] if x[0] == "n"])
    title, numbers = ws_next(html), []
    while title and not title.startswith("Kinder- und Haus-Märchen Band"):
        if len(numbers) > count + 5:
            raise ValueError(f"{page}: Märchenkette endet nicht")
        html = ws_page(fetch, title)
        blocks = wiki_blocks(html)
        size += sum(len(x) for _, x in blocks)
        # number and title stand in one block or in two, after the page header
        i, head = next(((i, plain(x)) for i, (k, x) in enumerate(blocks[:5])
                        if re.match(r"\d+\.(\s|$)", plain(x))), (0, ""))
        if re.fullmatch(r"\d+\.", head):
            i += 1
            head += " " + plain(blocks[i][1])
        m = re.match(r"(\d+)\. (.+)", head)
        if not m:
            raise ValueError(f"{title}: Nummer fehlt ({plain(blocks[0][1])[:40]!r})")
        numbers.append(int(m.group(1)))
        out.chapter(f"{m.group(1)}. {tidy_title(m.group(2))}", 1)
        ws_emit(out, [["h", re.sub(r"Anhang( Band 2)?.*", r"Anmerkung der Brüder Grimm\1", plain(x[1]))]
                      if x[0] == "h" else x
                      for x in blocks[i + 1:]])
        title = ws_next(html)
    if numbers != list(range(1, count + 1)):
        raise ValueError(f"{page}: Märchen unvollständig: {numbers}")
    return out.result(), size


# --------------------------------------------------------------------------
# The books
# --------------------------------------------------------------------------
KAP = r"(?i)\w+ Kapitel\.?"

BOOKS = [
    Book("einstein_relativitaet", "Über die spezielle und die allgemeine Relativitätstheorie",
         "Albert Einstein", 1917, "Gemeinverständlich", pg=77850,
         start=r"^Vorwort\.$",
         emph="_+", prep=prep_einstein, single="v",
         heads=[Head(r"Vorwort\."), Head(r"(Erster|Zweiter|Dritter) Teil\.", 1, join=1),
                Head(r"§ \d+\. .*", 2)]),
    Book("darwin_arten", "Über die Entstehung der Arten", "Charles Darwin", 1863,
         "im Thier- und Pflanzen-Reich durch natürliche Züchtung", "Heinrich Georg Bronn", pg=69172,
         start=r"^Vorrede des Verfassers\.$", emph="_=+", strip="~", notes=r"Fußnoten:",
         heads=[Head(r"Vorrede des Verfassers\."), Head(r"Einleitung\."), Head(KAP, 1, join=1)]),
    Book("haeckel_weltraetsel", "Die Welträtsel", "Ernst Haeckel", 1909,
         "Gemeinverständliche Studien über monistische Philosophie", pg=59547,
         start=r"^Vorwort zur ersten Auflage", end=r"^Anmerkungen des Bearbeiters",
         drops=[(r"^Inhalt", r"^=Erstes Kapitel\.=$")],
         emph="=_", strip="~",
         heads=[Head(r"Vorwort.*", 1, gap=3), Head(KAP, 1, join=1), Head(r"Schlußbetrachtung\.")]),
    Book("lippmann_alchemie", "Entstehung und Ausbreitung der Alchemie", "Edmund O. von Lippmann", 1919,
         "Mit einem Anhange: Zur älteren Geschichte der Metalle", pg=77700,
         start=r"^Vorrede\.?$",
         drops=[(r"^Inhalts", r"^Verzeichnis der Abkürzungen"),
                (r"^Abgeschlossen am 1\. September", r"^Fußnoten:$")],
         emph="_=+", strip="~", notes=r"Fußnoten:",
         titles={"Sechster Abschnitt – (Anhang.)":
                 "Sechster Abschnitt – (Anhang) Zur älteren Geschichte der Metalle"},
         heads=[Head(r"Vorrede\.?"), Head(r"Verzeichnis der Abkürzungen.*"),
                Head(r"\w+ Abschnitt\.", 1, join=1), Head(r"Nachträge\."),
                Head(r"I+\. (Leidener|Stockholmer) Papyrus\.", "h"),
                Head(r"[IVX]+\. .{3,150}", "2p", gap=2), Head(r"\d+\. .{3,300}", 2, gap=2),
                Head(r"[a-z]\) .{3,120}", "h", gap=2)]),
    Book("spengler_1", "Der Untergang des Abendlandes, Band 1", "Oswald Spengler", 1918,
         "Umrisse einer Morphologie der Weltgeschichte: Gestalt und Wirklichkeit", pg=77042,
         start=r"^VORWORT$", drops=[(r"^INHALT$", r"^EINLEITUNG$")], emph="_=+", recase=True,
         end=r"^Ende des ersten Bandes", prep=bracket_notes, notes=r"Fußnoten:", table="columns",
         heads=[Head(r"VORWORT"), Head(r"EINLEITUNG"), Head(r"\w+ KAPITEL", 1, join=1),
                Head(r"I+\. TAFEL .*", 2), Head(r"I+\.? ?[A-ZÄÖÜ ,]*", 2, join=1, gap=3),
                Head(r"\d{1,2}", "h")]),
    Book("spengler_2", "Der Untergang des Abendlandes, Band 2", "Oswald Spengler", 1922,
         "Umrisse einer Morphologie der Weltgeschichte: Welthistorische Perspektiven", pg=77043,
         start=r"^ERSTES KAPITEL$", end=r"^OSWALD SPENGLER$", emph="_=+", recase=True,
         titles={"Das kosmische und der Mikrokosmos": "Das Kosmische und der Mikrokosmos"},
         heads=[Head(r"\w+ KAPITEL", 1, join=1), Head(r"[A-ZÄÖÜ][A-ZÄÖÜ ,:]{4,}", 2, gap=3),
                Head(r"\d{1,2}", "h")]),
    Book("manifest", "Manifest der Kommunistischen Partei", "Karl Marx, Friedrich Engels", 1848,
         loader=load_manifest, source="de.wikisource.org (Erstausgabe London 1848)",
         source_url=WS_PAGE.format("Manifest_der_Kommunistischen_Partei_(1848)")),
    Book("kant_frieden", "Zum ewigen Frieden", "Immanuel Kant", 1795, "Ein philosophischer Entwurf", pg=46873,
         start=r"^Zum ewigen Frieden\.$", end=r"^Verbesserungen zum ewigen", emph="_=",
         heads=[Head(r"Zum ewigen Frieden\.", title="Vorbemerkung"), Head(r"\w+ Abschnitt,", 1, join=1),
                Head(r"\w+ Definitivartikel zum ewigen Frieden\.", 2),
                Head(r"Zusatz\.", 1, join=1), Head(r"Anhang\."), Head(r"I+\.", 2, join=1)]),
    Book("kant_aufklaerung", "Was ist Aufklärung?", "Immanuel Kant", 1784,
         "Beantwortung der Frage", pg=30821, start=r"^Beantwortung der Frage", end=r"^Lesarten", emph="=_",
         heads=[Head(r"Beantwortung der Frage: Was ist Aufklärung\?")]),
    Book("freud_traumdeutung", "Die Traumdeutung", "Sigmund Freud", 1914,
         "Vierte, vermehrte Auflage, mit Beiträgen von Otto Rank", pg=40739,
         start=r"^Vorbemerkung|^Vorwort", drops=[(r"^Inhaltsverzeichnis\.$", r"^I\.$")],
         end=r"^\[ Im folgenden werden", emph="_~#", prep=prep_freud,
         heads=[Head(r"(Vorbemerkung|Vorwort).*"), Head(r"[IVX]+\.", 1, join=1, joiner=" "),
                Head(r"VIII\. Literaturverzeichnis\."), Head(r"Anhang"), Head(r"[12]\. Traum und \w+\.", 2),
                Head(r"[de]\) (Das Wecken|Der Primär).*", 2), Head(r"[a-h]\) .{5,200}", 2, gap=2), Head(r"[A-C]\. .*", "h", gap=2, within="VIII")]),
    Book("freud_massen", "Massenpsychologie und Ich-Analyse", "Sigmund Freud", 1921, pg=30843,
         start=r"^I\.$", end=r"^\[ Im folgenden werden", emph="_", strip="+",
         heads=[Head(r"[IVX]+\.", 1, join=1, joiner=" ")]),
    Book("freud_totem", "Totem und Tabu", "Sigmund Freud", 1913,
         "Einige Übereinstimmungen im Seelenleben der Wilden und der Neurotiker", pg=37065,
         start=r"^VORWORT\.$", end=r"^WERKE VON PROF",
         drops=[(r"^Inhalt\.$", r"^I\.$")], emph="_", strip="~", prep=prep_freud, recase=True,
         heads=[Head(r"VORWORT\."), Head(r"[IVX]+\.", 1, join=1, joiner=" "), Head(r"\d+\.?", "h")]),
    Book("freud_unheimlich", "Das Unheimliche", "Sigmund Freud", 1919, pg=34222,
         start=r"^I\.$", end=r"^\[ Im folgenden werden", emph="_", strip="~", heads=[Head(r"[IVX]+\.")]),
    Book("nietzsche_macht", "Der Wille zur Macht", "Friedrich Nietzsche", 1917,
         "Versuch einer Umwertung aller Werte. Ausgewählt und geordnet von Max Brahn", pg=60360,
         start=r"^Große Dinge verlangen", end=r"^Bei der Transkription vorgenommene",
         first="Der Plan", emph="*", strip="~",
         drops=[(r"^1917$", r"^\[Der Plan"), (r"^Inhalt", r"^Erstes Buch\.$")],
         heads=[Head(r"Vorwort\.?"), Head(r"\w+ Buch\.", 1, join=1),
                Head(r"[IVX]+\. .{3,60}", "2p", gap=2), Head(r"[a-d]\. .{3,60}", 2, gap=2),
                Head(r"\d\. .{3,80}", 2, gap=2), Head(r"\d+\.", "h")]),
    Book("nietzsche_jenseits", "Jenseits von Gut und Böse", "Friedrich Nietzsche", 1886,
         "Vorspiel einer Philosophie der Zukunft", pg=7204, prep=prep_jenseits, start=r"^Vorrede\.$", emph="_",
         heads=[Head(r"Vorrede\.?"), Head(r"\w+ Hauptstück[:.]", 1, join=1),
                Head(r"Aus hohen Bergen\..*"), Head(r"\d+\.", "h")]),
    Book("henne_symbolik", "Kurzgefaßte Symbolik der Freimaurerei", "Otto Henne am Rhyn", 1906, pg=73599,
         start=r"^Vorwort\.$", drops=[(r"^Inhaltsverzeichnis", r"^Einleitung\.$")], emph="+", strip="~",
         notes=r"(Fußnoten|Anmerkungen)[:.]",
         heads=[Head(r"Vorwort\."), Head(r"Einleitung\."), Head(r"Nachwort\."),
                Head(r"\w+ Abschnitt\.", 1, join=1), Head(r"\d+\. .{3,40}", 2, gap=3),
                Head(r"[a-z]\) .*", "h", gap=1), Head(r"Übersicht:", "h")]),
    Book("soldan_hexen_2", "Geschichte der Hexenprozesse, Band 2", "Wilhelm Gottlieb Soldan", 1880,
         "Neu bearbeitet von Heinrich Heppe", "Heinrich Heppe (Hg.)", pg=25048,
         start=r"^NEUNZEHNTES KAPITEL\.$", end=r"^Berichtigung\.$", emph="_=", strip="#",
         recase=True, prep=prep_soldan,
         notes=r"FUSSNOTEN:", heads=[Head(r"\w+ KAPITEL\.", 1, join=1), Head(r"Nachträge\.")]),
]

for _vol, _pg, _year, _span in ((1, 48345, 1896, "Reden 1 bis 50"), (2, 48901, 1900, "Reden 51 bis 100"),
                                (3, 49044, 1902, "Reden 101 bis 152")):
    BOOKS.append(Book(
        f"buddha_{_vol}", f"Die Reden Gotamo Buddhos, Band {_vol}", "Buddha", _year,
        f"Aus der mittleren Sammlung Majjhimanikāyo des Pāli-Kanons, {_span}", "Karl Eugen Neumann", pg=_pg,
        start=r"^VORREDE$", end=r"^NACHWEISE$", emph="_~", strip="/", prep=prep_buddha, recase=True,
        notes=r"FUSSNOTEN:|ANMERKUNGEN",
        heads=[Head(r"VORREDE"), Head(r"\w+ THEIL", 1, join=1), Head(r"\d+\.", 2, join=1, gap=2, joiner=" "),
               Head(r"(DER KANON|DIE KOMMENTARE|DIE UEBERSETZUNG|ZUR AUSSPRACHE)\.?", "h")]))

BOOKS += [
    Book("bhagavadgita", "Bhagavadgita: Des Erhabenen Sang", "überliefert", 1912, "",
         "Leopold von Schroeder", pg=33186, start=r"^EINLEITUNG$", end=r"^Anmerkungen zur Transkription",
         titles={"Der erhabene sprach": "Der Erhabene sprach"},
         drops=[(r"^RELIGIÖSE STIMMEN DER VÖLKER$", r"^Fußnoten:$")], emph="_", strip="$",
         prep=prep_verse_numbers, notes=r"Fußnoten:", verse=r"(?i)gesang", recase=True,
         heads=[Head(r"\w+ GESANG"), Head(r"EINLEITUNG"), Head(r"ANHANG", 1, join=1), Head(r".* SPRACH:?", "h")]),
    Book("nietzsche_zarathustra", "Also sprach Zarathustra", "Friedrich Nietzsche", 1883,
         "Ein Buch für Alle und Keinen", pg=7205, emph="_", toc=(r"^Inhaltsverzeichnis", r"^Das Zeichen$"),
         start=r"^Inhaltsverzeichnis",
         drops=[(r"^Inhaltsverzeichnis", r"^Das Zeichen$"), (r"^Das Zeichen$", r"^Erster Theil$")],
         heads=[Head(r"\w+ (und letzter )?Theil\.?"), Head(r"\d+\.", "h")]),
    Book("schopenhauer_aphorismen", "Aphorismen zur Lebensweisheit", "Arthur Schopenhauer", 1851, pg=47406,
         start=r"^Einleitung\.$", end=r"^Anmerkungen zur Transkription", emph="*", strip="_=",
         heads=[Head(r"Einleitung\."), Head(r"Kapitel [IVX]+\.", 1, join=1), Head(r"[A-D]\. .{5,80}", 2, gap=2)]),
    Book("kneipp_wasserkur", "Meine Wasserkur", "Sebastian Kneipp", 1886, pg=56814,
         start=r"^Vorwort zur ersten Auflage\.$",
         drops=[(r"^Inhalts-Verzeichnis", r"^Einleitung\.$"), (r"^Alphabetisches Register\.$", r"^Fußnoten:$")],
         emph="_=+", strip="~", notes=r"Fußnoten:",
         heads=[Head(r"(Vorwort|Aus dem Vorworte?) .*"), Head(r"\w+ Teil\.?", 1, join=1),
                Head(r"Einleitung\.", 1, within="Vorw"), Head(r"[A-G]\. .*", 2, gap=2),
                Head(r"(\d+|[IVX]+|[a-d]+)[.)] .{3,90}", "h", gap=2),
                Head(r"Alphabetisches Verzeichnis der Krankheiten\.?", "-"),
                Head(r"[^\[\]\d].{2,90}(?<!:)", 2, gap=2, within="Zweiter Teil|Dritter Teil"),
                Head(r"(Allgemeines|Abhärtungs-Mittel|Wasser-Anwendungen)\.", 2, gap=2)]),
    Book("kneipp_leben", "So sollt ihr leben!", "Sebastian Kneipp", 1889,
         "Winke und Rathschläge für Gesunde und Kranke", pg=37267,
         start=r"^Einleitung und Vorwort\.$",
         drops=[(r"^Inhalts-Verzeichni", r"^Zweiter Theil\.$"), (r"^Zweiter Theil\.$", r"^Erster Theil\.$")],
         end=r"^Alphabetisches Register\.$",
         emph="_", strip="+",
         heads=[Head(r"Einleitung und Vorwort\."), Head(r"\w+ Theil\.", 1, join=1), Head(KAP, "2p", join=1),
                Head(r"Anhang\."), Head(r"Nachwort\."), Head(r"Nachtrag zum I\. Theile\.", "2p"),
                Head(r"\d+\.", "h"), Head(r"\d\. .{3,90}", 2, gap=2), Head(r"[^\d][^\[\]]{3,90}", 2, gap=2)]),
    Book("steiner_freiheit", "Die Philosophie der Freiheit", "Rudolf Steiner", 1894,
         "Grundzüge einer modernen Weltanschauung", pg=53493, start=r"^WISSENSCHAFT DER FREIHEIT\.$",
         emph="_", recase=True, notes=r"ANMERKUNGEN",
         titles={"Die letzten fragen": "Die letzten Fragen",
                 "VI. Das erkennen der Welt": "VI. Das Erkennen der Welt",
                 "II. Das Bewusste menschliche Handeln": "II. Das bewusste menschliche Handeln"},
         heads=[Head(r"(WISSENSCHAFT DER FREIHEIT|DIE WIRKLICHKEIT DER FREIHEIT|DIE LETZTEN FRAGEN)\."),
                Head(r"[IVX]+\.", 2, join=1, joiner=" "), Head(r"ENDE\.", "-"), Head(r"DIE KONSEQUENZEN DES MONISMUS\.", 2)]),
    Book("kant_geisterseher", "Träume eines Geistersehers", "Immanuel Kant", 1766,
         "erläutert durch Träume der Metaphysik", pg=36076, start=r"^Ein Vorbericht,$", end=r"^Lesarten$",
         emph="=_",
         heads=[Head(r"Ein Vorbericht,", 1, join=1), Head(r"Der (erste|zweite) Teil,", 1, join=1),
                Head(r"\w+ Hauptstück\..*", 2)]),
    Book("tagore_gitanjali", "Gitanjali", "Rabindranath Tagore", 1914, "Sangesopfer", "Marie Luise Gothein",
         pg=65541, start=r"^1$", end=r"^INHALTSVERZEICHNIS$", emph="_",
         heads=[Head(r"(\d+)", title=lambda m, t: f"Gesang {m.group(1)}")]),
    Book("golther_mythologie", "Handbuch der germanischen Mythologie", "Wolfgang Golther", 1895, pg=77891,
         start=r"^Vorwort\.$",
         drops=[(r"^Inhaltsverzeichniss\.$", r"^EINLEITUNG\.$"), (r"^Namenverzeichniss\.$", r"^FUSSNOTEN:$")],
         emph="_=+", notes=r"FUSSNOTEN:", recase=True,
         heads=[Head(r"Vorwort\."), Head(r"Erläuterungen\."), Head(r"EINLEITUNG\."), Head(r"Nachträge\."),
                Head(r"\w+ HAUPTSTÜCK\.", 1, join=1),
                Head(r"[IVX]+\. .{3,150}", "2p", gap=2), Head(r"2\. Tempelbauten\.", 2),
                Head(r"\d+\. .{3,150}", 2, gap=2, chain=True),
                Head(r"(Übermenschliche Wesen|Elbe und Wichte|Die Riesen|Namen und Art|Die einzelnen Götter|"
                     r"Die Göttinnen).{0,100}", "2p", gap=2),
                Head(r"(?!Die Gestalten des Volks)[^\[\]]{3,70}", "h", gap=2)]),
    Book("nibelungenlied", "Das Nibelungenlied", "überliefert", 1200, "", "Karl Simrock", pg=14915,
         start=r"^Vorrede\.$", emph="_", prep=prep_verse_numbers, table="none", verse="Abenteuer|Nibelungenhort|Weihe|An Karl",
         heads=[Head(r"Vorrede\."), Head(r"Vorrede zur ersten Auflage der Uebersetzung\."),
                Head(r"Vorrede", 1, join=1, joiner=" "), Head(r"Weihe", 1, join=1, joiner=" "),
                Head(r"An Karl Simrock\."), Head(r"Einleitung\.", 1, join=1), Head(r"[IV]+\.", "h"),
                Head(r"\w+ Abenteuer\.", 1, join=1)]),
    Book("grimm_sagen", "Deutsche Sagen", "Brüder Grimm", 1816, "Erster Theil", pg=76558,
         start=r"^Vorrede\.$", end=r"^\+Druckfehler", drops=[(r"^Inhalt\.$", r"^1\.$")],
         emph="+", strip="~", prep=prep_sagen,
         heads=[Head(r"Vorrede\."), Head(r"\d+\.", 1, join=1, joiner=" ", gap=3)]),
    Book("grimm_maerchen_1", "Märchen der Brüder Grimm, Band 1", "Brüder Grimm", 1812,
         "Kinder- und Haus-Märchen, erste Ausgabe", loader=lambda b, f: load_grimm(b, f, 1, 86),
         source="de.wikisource.org (Erstausgabe Berlin 1812)",
         source_url=WS_PAGE.format("Kinder-_und_Haus-M%C3%A4rchen_Band_1_(1812)")),
    Book("grimm_maerchen_2", "Märchen der Brüder Grimm, Band 2", "Brüder Grimm", 1815,
         "Kinder- und Haus-Märchen, erste Ausgabe", loader=lambda b, f: load_grimm(b, f, 2, 70),
         source="de.wikisource.org (Erstausgabe Berlin 1815)",
         source_url=WS_PAGE.format("Kinder-_und_Haus-M%C3%A4rchen_Band_2_(1815)")),
]

_HUMBOLDT = dict(author="Alexander von Humboldt", translator="Hermann Hauff",
                 subtitle="Reise in die Aequinoctial-Gegenden des neuen Continents")
for _vol, _pg, _year, _start in ((1, 22492, 1859, r"^VORWORT"), (2, 24746, 1859, r"^NEUNTES KAPITEL"),
                                 (3, 28280, 1860, r"^ACHZEHNTES KAPITEL"),
                                 (4, 38638, 1860, r"^Vierundzwanzigstes Kapitel")):
    BOOKS.append(Book(
        f"humboldt_reise_{_vol}", f"Reise in die Äquinoktial-Gegenden, Band {_vol}", year=_year, pg=_pg,
        start=_start, end=r"^LISTE EXPLIZIT GENANNTER" if _vol in (2, 3) else "",
        drops=[(r"^Anmerkungen zur Transkription", r"^\[1\]")] if _vol == 4 else [], emph="_*", recase=True,
        prep=prep_humboldt4 if _vol == 4 else prep_humboldt,
        heads=[Head(r"VORWORT"), Head(KAP, 1, join=1, maxlen=320)], **_HUMBOLDT))

BOOKS += [
    Book("nordenskioeld_indianer", "Indianerleben", "Erland Nordenskiöld", 1912,
         "El Gran Chaco (Südamerika)", "Carl Auerbach", pg=73205, start=r"^Einleitung\.$",
         end=r"^Illustrationsverzeichnis\.$", emph="_=+", notes=r"Fußnoten:",
         heads=[Head(r"Einleitung\."), Head(KAP, 1, join=1), Head(r"Schlußwort\."),
                Head(r"[^\[\]]{3,90}\.", 2, gap=2)]),
    Book("tacitus_germania", "Die Germania", "Tacitus", 98, "", "Paul Stefan", pg=39573,
         start=r"^_1_$", end=r"^BEMERKUNGEN ZUR TEXTGESTALT", emph="_",
         drops=[(r"^INHALT DER GERMANIA", r"^ANMERKUNGEN DES")], recase=True,
         heads=[Head(r"ANMERKUNGEN DES ÜBERSETZERS"), Head(r"ERLÄUTERUNGEN"),
                Head(r"(\d+)", "h", within="Erl", title=lambda m, t: f"Zu Kapitel {m.group(1)}"),
                Head(r"(\d+)", title=lambda m, t: f"Kapitel {m.group(1)}")]),
]


# --------------------------------------------------------------------------
# Output and checks
# --------------------------------------------------------------------------
# Smallest plausible size of each finished book (about 90 % of the known result).
MIN_CHARS: dict[str, int] = {
    "einstein_relativitaet": 122000,
    "darwin_arten": 1062800,
    "haeckel_weltraetsel": 568800,
    "lippmann_alchemie": 2004200,
    "spengler_1": 1191800,
    "spengler_2": 1282800,
    "manifest": 65100,
    "kant_frieden": 99300,
    "kant_aufklaerung": 16100,
    "freud_traumdeutung": 1282700,
    "freud_massen": 142500,
    "freud_totem": 340500,
    "freud_unheimlich": 72100,
    "nietzsche_macht": 621700,
    "nietzsche_jenseits": 351100,
    "henne_symbolik": 175400,
    "soldan_hexen_2": 727500,
    "buddha_1": 856700,
    "buddha_2": 927700,
    "buddha_3": 819600,
    "bhagavadgita": 149200,
    "nietzsche_zarathustra": 457500,
    "schopenhauer_aphorismen": 390800,
    "kneipp_wasserkur": 741800,
    "kneipp_leben": 731700,
    "steiner_freiheit": 315300,
    "kant_geisterseher": 125400,
    "tagore_gitanjali": 58000,
    "golther_mythologie": 1437800,
    "nibelungenlied": 511300,
    "grimm_sagen": 547600,
    "grimm_maerchen_1": 540000,
    "grimm_maerchen_2": 424800,
    "humboldt_reise_1": 618200,
    "humboldt_reise_2": 627000,
    "humboldt_reise_3": 610700,
    "humboldt_reise_4": 630600,
    "nordenskioeld_indianer": 434900,
    "tacitus_germania": 72700,
}


def book_json(book: Book, chapters: list[dict]) -> dict:
    chars = sum(len(b["x"]) for c in chapters for b in c["blocks"])
    return {
        "id": book.id, "title": book.title, "subtitle": book.subtitle, "author": book.author,
        "translator": book.translator, "year": book.year,
        "source": book.source or f"Project Gutenberg #{book.pg}",
        "sourceUrl": book.source_url or PG_PAGE.format(book.pg),
        "license": "gemeinfrei", "chars": chars, "chapters": chapters,
    }


def check(book: Book, data: dict) -> None:
    """Raise ValueError if the book looks incomplete or badly cleaned."""
    if not data["chapters"]:
        raise ValueError("keine Kapitel erkannt")
    need = MIN_CHARS.get(book.id, 5000)
    if data["chars"] < need:
        raise ValueError(f"zu kurz: {data['chars']} statt mindestens {need} Zeichen")
    for chap in data["chapters"]:
        if not chap["title"] or not chap["blocks"]:
            raise ValueError(f"leeres Kapitel: {chap['title']!r}")
        for block in chap["blocks"]:
            if not block["x"].strip():
                raise ValueError(f"leerer Block in {chap['title']!r}")
            if "PROJECT GUTENBERG" in block["x"].upper():
                raise ValueError(f"Gutenberg-Vermerk im Text: {chap['title']!r}")


def build(book: Book, fetch: Fetcher) -> tuple[dict, int]:
    if book.loader:
        chapters, size = book.loader(book, fetch)
    else:
        raw = fetch.get(PG_URL.format(book.pg), f"{book.pg}.txt")
        chapters, size = parse_plain(book, raw), len(gutenberg_body(raw))
    data = book_json(book, chapters)
    check(book, data)
    return data, size


def main(argv: Optional[list[str]] = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--out", type=Path, default=OUT_DIR)
    ap.add_argument("--status", type=Path)
    ap.add_argument("--cache", type=Path)
    ap.add_argument("--only", default="")
    args = ap.parse_args(argv)
    status_file = args.status or (STATUS_FILE if args.out == OUT_DIR else args.out / "status.json")
    args.out.mkdir(parents=True, exist_ok=True)
    only = {x for x in args.only.split(",") if x}
    unknown = only - {b.id for b in BOOKS}
    if unknown:
        ap.error(f"unbekannte Bücher: {sorted(unknown)}")
    try:
        status = json.loads(status_file.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        status = {}
    status = {b.id: status[b.id] for b in BOOKS if b.id in status}
    fetch, failed = Fetcher(args.cache), []
    for book in BOOKS:
        if only and book.id not in only:
            continue
        target = args.out / f"{book.id}.json"
        try:
            data, size = build(book, fetch)
            if book.id in schreibung.BOOKS:
                schreibung.convert(data)
            target.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")),
                              encoding="utf-8", newline="")
            status[book.id] = {"chars": data["chars"], "chapters": len(data["chapters"]),
                               "ok": True, "fehler": ""}
            print(f"OK     {book.id:26} {len(data['chapters']):4} Kap. {data['chars']:8} Zeichen "
                  f"{100 * data['chars'] / size:5.1f} % der Rohdatei", flush=True)
        except Exception as exc:  # one bad book must not stop the others
            failed.append(book.id)
            old = status.get(book.id, {})
            status[book.id] = {"chars": old.get("chars", 0) if target.exists() else 0,
                               "chapters": old.get("chapters", 0) if target.exists() else 0,
                               "ok": False, "fehler": f"{type(exc).__name__}: {exc}"}
            print(f"FEHLER {book.id}: {type(exc).__name__}: {exc}", flush=True)
    status_file.write_text(json.dumps(status, ensure_ascii=False, indent=1) + "\n",
                           encoding="utf-8", newline="")
    print(f"{len(status) - len(failed)} in Ordnung, {len(failed)} fehlgeschlagen")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
