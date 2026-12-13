"""Tests for the conversion into today's spelling."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from schreibung import convert, modern  # noqa: E402


class SpellingTest(unittest.TestCase):
    def test_old_words(self):
        self.assertEqual(modern("Ein Theil der Thiere giebt es zu."),
                         "Ein Teil der Tiere gibt es zu.")
        self.assertEqual(modern("Ueberdieß war die Hülfe groß."),
                         "Überdies war die Hilfe groß.")

    def test_names_and_today_stay(self):
        text = "Themis und Thales sahen das Theater, das Thema und den Wirt."
        self.assertEqual(modern(text), text)

    def test_the_god_is_no_gate(self):
        def title(book_id):
            book = {"id": book_id, "title": "Thor", "source": "", "chapters": []}
            convert(book)
            return book["title"]
        self.assertEqual(title("edda_simrock"), "Thor")
        self.assertEqual(title("grimm_sagen"), "Tor")

    def test_nothing_but_the_spelling_changes(self):
        text = "Er that es, weil er's *konnte* [12]; seyn Muth blieb."
        self.assertEqual(len(modern(text).split()), len(text.split()))
        self.assertEqual(modern(modern(text)), modern(text))

    def test_book(self):
        book = {"title": "Thiere", "source": "X", "chars": 1, "chapters": [
            {"title": "Erster Theil", "blocks": [{"t": "p", "x": "Thiere"}]}]}
        convert(book)
        convert(book)
        self.assertEqual(book["chars"], 6)
        self.assertEqual(book["rev"], 2)
        self.assertEqual(book["source"], "X, Schreibung an heute angepasst")
        self.assertEqual(book["chapters"][0]["title"], "Erster Teil")


if __name__ == "__main__":
    unittest.main()
