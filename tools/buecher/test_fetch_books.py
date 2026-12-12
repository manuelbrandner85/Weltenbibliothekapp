"""Tests for the parsing functions of fetch_books.py (no network needed)."""
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_books as fb  # noqa: E402

PROSE = ("Dies ist ein laengerer Absatz mit genug Text, damit die uebliche Breite\n"
         "der Zeilen erkannt wird und niemand ihn fuer ein Gedicht halten kann, so\n"
         "dass er als gewoehnlicher Absatz in einem Stueck im Ergebnis stehen muss\n"
         "und nicht zerfaellt.")


def raw(body: str) -> str:
    return ("Kopf\n*** START OF THE PROJECT GUTENBERG EBOOK X ***\n" + body
            + "\n*** END OF THE PROJECT GUTENBERG EBOOK X ***\nLizenz")


def parse(body: str, **rules) -> list:
    rules.setdefault("heads", [fb.Head(r"\w+ Kapitel\.", 1, join=1)])
    return fb.parse_plain(fb.Book("x", "X", "A", 1900, pg=1, **rules), raw(body))


class PlainText(unittest.TestCase):
    def test_body_without_licence(self):
        self.assertEqual(fb.gutenberg_body(raw("Text")).strip(), "Text")
        with self.assertRaises(ValueError):
            fb.gutenberg_body("<html>404</html>")

    def test_chapters_contents_and_end(self):
        out = parse(f"Titelei\n\nVorwort.\n\n{PROSE}\n\nInhalt.\n\nErstes Kapitel 5\n\n\n"
                    f"Erstes Kapitel.\n\nDer Anfang.\n\n{PROSE}\n\nRegister.\n\nA 5",
                    start=r"^Vorwort\.$", end=r"^Register\.$",
                    drops=[(r"^Inhalt\.$", r"^Erstes Kapitel\.$")],
                    heads=[fb.Head(r"Vorwort\."), fb.Head(r"\w+ Kapitel\.", 1, join=1)])
        self.assertEqual([c["title"] for c in out], ["Vorwort", "Erstes Kapitel – Der Anfang"])
        self.assertEqual([b["t"] for b in out[1]["blocks"]], ["p"])
        self.assertNotIn("\n", out[1]["blocks"][0]["x"])

    def test_missing_mark_is_an_error(self):
        with self.assertRaises(ValueError):
            parse(PROSE, start=r"^Gibt es nicht$")

    def test_verse_keeps_lines(self):
        out = parse(f"Erstes Kapitel.\n\nTitel.\n\n{PROSE}\n\n    Kurze Zeile,\n    noch eine,\n    Schluss.")
        self.assertEqual(out[0]["blocks"][1], {"t": "v", "x": "Kurze Zeile,\nnoch eine,\nSchluss."})

    def test_emphasis_and_dash(self):
        out = parse(f"Erstes Kapitel.\n\nTitel.\n\n{PROSE}\n\nDas ist _wichtig_ -- und =fett=.", emph="_=")
        self.assertEqual(out[0]["blocks"][1]["x"], "Das ist *wichtig* – und *fett*.")

    def test_notes_move_to_their_chapter(self):
        out = parse(f"Erstes Kapitel.\n\nA.\n\n{PROSE} Eins[1].\n\nZweites Kapitel.\n\nB.\n\n{PROSE} Zwei[2].\n\n"
                    "Fußnoten:\n\n[1] Erste Note.\n\n[2] Zweite Note.", notes=r"Fußnoten:")
        self.assertEqual(out[0]["blocks"][-1], {"t": "n", "x": "[1] Erste Note."})
        self.assertEqual(out[1]["blocks"][-1], {"t": "n", "x": "[2] Zweite Note."})

    def test_bracket_notes_with_paragraphs(self):
        text = fb.bracket_notes("Wort[3].\n\n[Fußnote 3: Eins [sic].\n\nZwei.]\n\nWeiter")
        self.assertEqual(text, f"Wort[3].\n\n[3] Eins [sic].\n\n{fb.NOTE_MORE}Zwei.\n\nWeiter")

    def test_link_numbered_notes_ignores_years(self):
        text = fb.link_numbered_notes("Im Jahr (12) sagt er(12).\n\n  (12) Die Note.", r"^ {2}\((?P<n>\d+)\) ")
        self.assertEqual(text, "Im Jahr (12) sagt er[12].\n\n  [12] Die Note.")

    def test_table_stays_readable(self):
        self.assertTrue(fb.is_table(["Auge      táte", "Ohr       óte"]))
        self.assertEqual(fb.table_rows(["+---+---+", "|Auge | táte|"]), "Auge | táte")

    def test_formula_is_kept(self):
        self.assertIn("√(1−v²/c²)", json.dumps(parse(
            f"Erstes Kapitel.\n\nT.\n\n{PROSE}\n\n    t = 1/sqrt(1−v^2/c^2).", prep=fb.prep_einstein, single="v"),
            ensure_ascii=False))

    def test_recase(self):
        fix = fb.Recaser("Der Untergang des Abendlandes und die Zahl")
        self.assertEqual(fix("ERSTES KAPITEL – DIE ZAHL DES ABENDLANDES"), "Erstes Kapitel – Die Zahl des Abendlandes")
        self.assertEqual(fix("II. Der Staat"), "II. Der Staat")

    def test_large_chapter_is_cut_at_numbers(self):
        out = fb.Builder("Start")
        out.chapter("Kapitel", 1)
        for n in range(1, 7):
            out.add("h", str(n))
            out.add("p", "x" * 30_000)
        titles = [c["title"] for c in out.result()]
        self.assertEqual(titles, ["Kapitel", "Abschnitte 1 bis 2", "Abschnitte 3 bis 4", "Abschnitte 5 bis 6"])


class WikiPages(unittest.TestCase):
    def test_blocks(self):
        blocks = fb.wiki_blocks('<div class="mw-parser-output"><p>Ein <i>altes</i> Wort</p></div>')
        self.assertEqual([(k, fb.ws_inline(x)) for k, x in blocks], [("p", "Ein *altes* Wort")])

    def test_next_link(self):
        self.assertEqual(fb.ws_next('<a title="A &amp; B (1812)"><b>&gt;&gt;&gt;</b></a>'), "A & B (1812)")


class Output(unittest.TestCase):
    def test_every_book_is_configured(self):
        ids = [b.id for b in fb.BOOKS]
        self.assertEqual(len(ids), len(set(ids)))
        self.assertEqual(set(ids), set(fb.MIN_CHARS))

    def test_failure_keeps_other_books_and_old_file(self):
        good = fb.Book("gut", "Gut", "A", 1900, loader=lambda b, f: (
            [{"title": "K", "level": 1, "blocks": [{"t": "p", "x": "y" * 6000}]}], 6000))
        bad = fb.Book("kurz", "Kurz", "A", 1900, loader=lambda b, f: (
            [{"title": "K", "level": 1, "blocks": [{"t": "p", "x": "y"}]}], 1))
        with tempfile.TemporaryDirectory() as tmp, mock.patch.object(fb, "BOOKS", [bad, good]):
            out = Path(tmp)
            (out / "kurz.json").write_text("alt", encoding="utf-8")
            self.assertEqual(fb.main(["--out", tmp]), 1)
            status = json.loads((out / "status.json").read_text(encoding="utf-8"))
            self.assertTrue(status["gut"]["ok"])
            self.assertFalse(status["kurz"]["ok"])
            self.assertIn("zu kurz", status["kurz"]["fehler"])
            self.assertEqual((out / "kurz.json").read_text(encoding="utf-8"), "alt")
            self.assertEqual(json.loads((out / "gut.json").read_text(encoding="utf-8"))["license"], "gemeinfrei")


if __name__ == "__main__":
    unittest.main()
