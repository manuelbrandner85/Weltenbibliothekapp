// Shapes in the cup and what an old book says about them. The meanings are
// translated, in own words, from "Tea-Cup Reading and Fortune-Telling by Tea
// Leaves" by "a Highland Seer" (free of rights, Project Gutenberg 18241).
// Signs of death and illness are told as the end of a matter.

enum FormGruppe {
  tier('Tiere'),
  pflanze('Pflanzen und Natur'),
  ding('Dinge'),
  mensch('Menschen und Bauwerke'),
  zeichen('Linien und Zeichen');

  const FormGruppe(this.titel);
  final String titel;
}

class TassenForm {
  const TassenForm(this.name, this.gruppe, this.ton, this.sinn,
      [this.auch = '']);
  final String name;
  final FormGruppe gruppe;

  /// 1 friendly, 0 open, -1 a warning.
  final int ton;

  /// Fits after "Der alte Text sagt:".
  final String sinn;

  /// Other words for it, separated by spaces, for search and picture help.
  final String auch;
}

const _t = FormGruppe.tier;
const _p = FormGruppe.pflanze;
const _d = FormGruppe.ding;
const _m = FormGruppe.mensch;
const _z = FormGruppe.zeichen;

const tassenFormen = <TassenForm>[
  TassenForm('Adler', _t, 1, 'Ehre und Wohlstand durch einen Ortswechsel.'),
  TassenForm('Affe', _t, -1, 'jemand macht dir in der Liebe etwas vor.'),
  TassenForm('Bär', _t, 0, 'eine lange Zeit des Reisens.'),
  TassenForm('Dachs', _t, 1, 'ein langes, gutes Leben auf eigene Art.'),
  TassenForm('Drache', _t, 0, 'große und plötzliche Veränderungen.'),
  TassenForm('Elefant', _t, 1, 'ein Glückszeichen, es steht für gute Kraft.'),
  TassenForm('Ente', _t, 1, 'mehr Wohlstand durch Arbeit und Handel.'),
  TassenForm(
      'Esel', _t, 1, 'etwas lange Erwartetes kommt durch Geduld zu dir.'),
  TassenForm('Eule', _t, -1,
      'eine Warnung, gerade jetzt nichts Neues anzufangen.', 'Uhu Kauz'),
  TassenForm('Falke', _t, -1, 'jemand ist hartnäckig gegen dich.',
      'Habicht Raubvogel'),
  TassenForm('Fisch', _t, 1, 'gute Nachricht aus der Ferne.', 'Fische'),
  TassenForm(
      'Fledermaus', _t, -1, 'ein Weg oder eine Mühe, die nichts bringt.'),
  TassenForm('Frosch', _t, 1, 'Erfolg in der Liebe und bei der Arbeit.'),
  TassenForm('Fuchs', _t, -1, 'eine vertraute Person ist nicht ehrlich.'),
  TassenForm('Gans', _t, 1, 'Glück und ein Vorhaben, das gelingt.'),
  TassenForm('Geier', _t, -1, 'erbitterte Gegner.'),
  TassenForm('Hahn', _t, 1, 'viel Wohlstand.'),
  TassenForm('Hase', _t, 1,
      'eine lange Reise, oder ein Mensch kommt zurück, der dir gefehlt hat.'),
  TassenForm(
      'Henne', _t, 1, 'mehr Besitz oder Zuwachs in der Familie.', 'Huhn Küken'),
  TassenForm('Hirsch', _t, -1, 'Streit und Geschäfte, die stocken.', 'Reh'),
  TassenForm('Hund', _t, 1,
      'treue Freunde. Am Boden der Tasse gilt er dagegen als Warnung.'),
  TassenForm('Kamel', _t, 0, 'eine Last, die du mit Geduld trägst.'),
  TassenForm('Kaninchen', _t, 1, 'ordentlicher Erfolg in einer Stadt.'),
  TassenForm(
      'Katze', _t, -1, 'Schwierigkeiten, weil jemand nicht ehrlich ist.'),
  TassenForm(
      'Kröte', _t, -1, 'Täuschung und Gegner, mit denen du nicht rechnest.'),
  TassenForm('Kuh', _t, 1, 'Wohlstand.', 'Rind Rinder'),
  TassenForm('Löwe', _t, 1, 'Größe durch einflussreiche Freunde.'),
  TassenForm('Maus', _t, -1, 'gib gut auf dein Geld acht.'),
  TassenForm('Papagei', _t, 0, 'eine lange Zeit in einem anderen Land.'),
  TassenForm('Pfau', _t, 1, 'Erfolg, Besitz und eine glückliche Ehe.'),
  TassenForm('Pferd', _t, 1, 'Wünsche erfüllen sich durch eine Reise.', 'Pony'),
  TassenForm(
      'Rabe', _t, -1, 'Enttäuschung und Abschied von einer Sache.', 'Krähe'),
  TassenForm(
      'Ratte',
      _t,
      -1,
      'Verluste durch Menschen, denen du nicht trauen '
          'kannst.'),
  TassenForm('Schaf', _t, 1, 'Erfolg und Wohlstand.', 'Lamm'),
  TassenForm(
      'Schlange',
      _t,
      -1,
      'ein schlechtes Vorzeichen, sei besonders '
          'umsichtig.',
      'Reptil Echse'),
  TassenForm('Schmetterling', _t, 1, 'Erfolg und Vergnügen.', 'Falter'),
  TassenForm('Schwalbe', _t, 1, 'eine Reise, die schön endet.'),
  TassenForm('Schwan', _t, 1, 'Glück und eine gute Ehe.'),
  TassenForm(
      'Schwein',
      _t,
      0,
      'Glück und Pech gemischt: treue Liebe, aber neidische Freunde.',
      'Ferkel'),
  TassenForm('Spinne', _t, 1, 'Geld ist auf dem Weg zu dir.'),
  TassenForm(
      'Stier', _t, -1, 'jemand redet schlecht über dich.', 'Bulle Ochse'),
  TassenForm(
      'Taube', _t, 1, 'es geht voran, bei Geld und in der Liebe.', 'Tauben'),
  TassenForm('Vogel', _t, 1,
      'gute Nachricht, wenn er fliegt, sonst eine glückliche Reise.', 'Vögel'),
  TassenForm('Wolf', _t, -1, 'hüte dich vor Eifersucht und Ränken.'),
  TassenForm('Wurm', _t, -1, 'heimliche Gegner.', 'Raupe'),
  TassenForm('Ziege', _t, -1, 'Gegner und etwas Pech.', 'Ziegenbock'),
  TassenForm('Apfel', _p, 1, 'langes Leben und Gewinn durch Handel.', 'Äpfel'),
  TassenForm(
      'Baum', _p, 1, 'ein sicheres Zeichen für Glück und Wohlstand.', 'Bäume'),
  TassenForm('Apfelbaum', _p, 1, 'eine Veränderung zum Besseren.', 'Obstbaum'),
  TassenForm(
      'Berg',
      _p,
      1,
      'mächtige Freunde. Viele Berge stehen für ebenso mächtige Gegner.',
      'Gebirge Hügel'),
  TassenForm('Birne', _p, 1, 'Wohlstand, Anerkennung und Erfolg.'),
  TassenForm('Blume', _p, 1, 'Glück, Erfolg und eine gute Partnerschaft.',
      'Blumen Blüte'),
  TassenForm('Busch', _p, 1, 'eine Einladung unter Menschen.', 'Strauch'),
  TassenForm('Efeu', _p, 1, 'Ehre und Glück durch treue Freunde.'),
  TassenForm(
      'Eiche', _p, 1, 'sehr viel Glück, langes Leben und gute Geschäfte.'),
  TassenForm('Eichel', _p, 1, 'Kraft und gutes Gelingen.'),
  TassenForm('Kiefer', _p, 1, 'Glück, das anhält.', 'Tanne Fichte Nadelbaum'),
  TassenForm('Kleeblatt', _p, 1,
      'ein großes Glückszeichen. Oben in der Tasse kommt es schnell.', 'Klee'),
  TassenForm(
      'Lilie', _p, 1, 'oben Glück und Kraft, unten in der Tasse eher Ärger.'),
  TassenForm('Mond', _p, 1, 'Wohlstand und gutes Gelingen.', 'Mondsichel'),
  TassenForm('Palme', _p, 1, 'Glück und Erfolg bei allem, was du anfängst.'),
  TassenForm('Pilz', _p, -1, 'zwei Liebende trennen sich plötzlich im Streit.'),
  TassenForm('Rose', _p, 1, 'Glück und Freude.'),
  TassenForm('Sonne', _p, 1, 'Glück und Erfolg.'),
  TassenForm('Stern', _p, 1,
      'ein Glückszeichen, mit Punkten ringsum sogar für Reichtum.', 'Sterne'),
  TassenForm('Wald', _p, 1, 'eine baldige Hochzeit.'),
  TassenForm('Wolke', _p, -1,
      'Sorgen. Was zwischen Wolken liegt, verliert an Kraft.', 'Wolken'),
  TassenForm('Anker', _d, 1, 'Erfolg im Beruf und Beständigkeit in der Liebe.'),
  TassenForm('Axt', _d, 1, 'Schwierigkeiten sind überwunden.', 'Beil'),
  TassenForm(
      'Blumenstrauß',
      _d,
      1,
      'eines der besten Zeichen: treue Freunde, Erfolg, eine glückliche Ehe.',
      'Strauß'),
  TassenForm(
      'Boot', _d, 1, 'ein Freund oder eine Freundin besucht dich.', 'Kahn'),
  TassenForm(
      'Brief',
      _d,
      0,
      'eine Nachricht. Mit Punkten bringt sie Geld, mit Wolken eher Ärger.',
      'Umschlag'),
  TassenForm('Dolch', _d, 1, 'Freunde tun dir einen Gefallen.'),
  TassenForm(
      'Drachen',
      _d,
      1,
      'weite Reisen, die dir Ansehen bringen. Gemeint ist der Drachen an der '
          'Schnur.',
      'Papierdrachen'),
  TassenForm('Dreizack', _d, 1, 'Erfolg und Ehre auf See.'),
  TassenForm('Fahne', _d, -1, 'Vorsicht vor einem Angriff.', 'Flagge'),
  TassenForm('Flugzeug', _d, -1, 'Pläne, aus denen nichts wird.'),
  TassenForm('Hammer', _d, 1, 'du setzt dich gegen Widerstände durch.'),
  TassenForm(
      'Harfe', _d, 1, 'Glück in der Liebe, vielleicht eine Hochzeit.', 'Leier'),
  TassenForm('Hufeisen', _d, 1, 'eine glückliche Reise oder Partnerwahl.'),
  TassenForm('Hut', _d, 1, 'Erfolg im Leben.', 'Mütze'),
  TassenForm('Kette', _d, 1,
      'eine baldige Hochzeit. Ist sie zerrissen, steht Ärger ins Haus.'),
  TassenForm('Korb', _d, 1, 'Zuwachs in der Familie.'),
  TassenForm('Krone', _d, 1, 'Erfolg und Ehre.'),
  TassenForm('Krug', _d, 1, 'gute Kraft.', 'Kanne'),
  TassenForm('Leiter', _d, 0, 'eine Reise.'),
  TassenForm('Messer', _d, -1, 'eine Warnung vor Streit.'),
  TassenForm('Rad', _d, 1, 'eine Erbschaft.'),
  TassenForm('Ring', _d, 1,
      'eine Hochzeit. Ganz unten in der Tasse kommt sie nicht zustande.'),
  TassenForm('Säge', _d, -1, 'Fremde bringen Unruhe.'),
  TassenForm('Sanduhr', _d, -1, 'etwas eilt, warte nicht zu lange.'),
  TassenForm('Sarg', _d, -1, 'ein Abschied. Lies es als Ende einer Sache.'),
  TassenForm('Schere', _d, -1, 'Streit, zwei Menschen gehen auseinander.'),
  TassenForm('Schiff', _d, 1, 'eine Reise, die sich lohnt.', 'Segelschiff'),
  TassenForm(
      'Schlüssel',
      _d,
      1,
      'Geld, bessere Geschäfte und eine gute '
          'Partnerschaft.'),
  TassenForm('Schirm', _d, -1, 'Ärger und Mühe.', 'Regenschirm'),
  TassenForm('Schwert', _d, -1, 'Streit unter Liebenden.', 'Säbel'),
  TassenForm('Stuhl', _d, 1, 'Zuwachs in der Familie.', 'Sessel'),
  TassenForm('Waage', _d, 0, 'ein Rechtsstreit.'),
  TassenForm(
      'Wagen', _d, 1, 'Wohlstand und Besuch von Freunden.', 'Auto Kutsche'),
  TassenForm('Zirkel', _d, 0, 'ein Beruf, der dich viel reisen lässt.'),
  TassenForm('Bogen', _m, 0, 'eine Reise ins Ausland.', 'Torbogen Tor'),
  TassenForm('Brücke', _m, 1, 'eine günstige Reise.'),
  TassenForm('Burg', _m, 1, 'unerwartetes Glück oder ein Erbe.', 'Schloss'),
  TassenForm('Engel', _m, 1, 'gute Nachricht, vor allem in der Liebe.'),
  TassenForm('Frau', _m, 1, 'Freude und Glück.', 'Mädchen'),
  TassenForm(
      'Hand',
      _m,
      0,
      'sie zeigt auf etwas. Schau, welches Zeichen in dieser Richtung liegt.',
      'Finger'),
  TassenForm('Haus', _m, 1, 'Erfolg im Beruf.', 'Hütte'),
  TassenForm('Kirche', _m, 1, 'ein Erbe.', 'Kapelle Dom'),
  TassenForm(
      'Mann',
      _m,
      0,
      'ein Besucher kommt. Ist sein Arm ausgestreckt, bringt er ein Geschenk.',
      'Mensch Person Figur Junge'),
  TassenForm('Reiter', _m, 1, 'gute Nachricht aus der Ferne, es geht um Geld.'),
  TassenForm(
      'Turm', _m, -1, 'der spitze Kirchturm gilt als Pech.', 'Kirchturm'),
  TassenForm(
      'Windmühle', _m, 1, 'Erfolg bei einem gewagten Vorhaben.', 'Mühle'),
  TassenForm('Dreieck', _z, 1, 'immer Glück, oft ein unerwartetes Erbe.'),
  TassenForm('Fragezeichen', _z, -1, 'Zweifel oder eine Enttäuschung.'),
  TassenForm(
      'Gerade Linie',
      _z,
      1,
      'eine angenehme Reise. Mehrere stehen für '
          'Ruhe und Glück.',
      'Linie Strich'),
  TassenForm(
      'Herz',
      _z,
      1,
      'Schönes kommt. Mit einem Ring daneben bringt es '
          'eine Hochzeit.'),
  TassenForm('Kreis', _z, 1, 'Geld oder Geschenke.', 'Kreise'),
  TassenForm('Kreuz', _z, -1, 'Ärger und Verzögerung.'),
  TassenForm('Pfeil', _z, -1,
      'eine unangenehme Nachricht aus der Richtung, aus der er kommt.'),
  TassenForm('Quadrat', _z, 1, 'Behaglichkeit und Frieden.', 'Viereck'),
  TassenForm('Rechteck', _z, -1, 'Streit in der Familie oder bei der Arbeit.'),
  TassenForm('Viele Punkte', _z, 1,
      'Geld. Sie machen das Zeichen neben sich stärker.', 'Punkt Punkte'),
  TassenForm('Wellenlinie', _z, -1, 'eine mühsame Reise oder ein Verlust.',
      'Welle Wellen'),
];

TassenForm? tassenForm(String name) {
  final n = name.trim().toLowerCase();
  if (n.isEmpty) return null;
  for (final f in tassenFormen) {
    if (f.name.toLowerCase() == n ||
        f.auch.toLowerCase().split(' ').contains(n)) {
      return f;
    }
  }
  return null;
}

/// Sources: name and address.
const tassenQuellen = <String, String>{
  'A Highland Seer: Tea-Cup Reading, Project Gutenberg (englisch)':
      'https://www.gutenberg.org/ebooks/18241',
  'Wikipedia: Kaffeesatzlesen': 'https://de.wikipedia.org/wiki/Kaffeesatzlesen',
  'Wikipedia: Tasseography (englisch)':
      'https://en.wikipedia.org/wiki/Tasseography',
};

const wachsQuellen = <String, String>{
  'Umweltbundesamt: Silvester':
      'https://www.umweltbundesamt.de/umwelttipps-fuer-den-alltag/'
          'silvester-ohne-viel-schall-rauch-ins-neue-jahr',
  'Öko-Test: Wachs statt Bleigießen':
      'https://www.oekotest.de/freizeit-technik/'
          'Silvester-Wachs-statt-Bleigiessen_600757_1.html',
  'Wikipedia: Bleigießen': 'https://de.wikipedia.org/wiki/Bleigie%C3%9Fen',
};
