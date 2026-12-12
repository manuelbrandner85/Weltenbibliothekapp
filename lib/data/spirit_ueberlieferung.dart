// What each tradition says about its own calculation, where it comes from,
// and how well that is backed. Shown under "Rechenweg" in the Spirit tools.

import '../services/welten_wissen_service.dart';

class Ueberlieferung {
  const Ueberlieferung({
    required this.tradition,
    required this.herkunft,
    required this.wirkung,
    required this.quelle,
    required this.url,
    this.beleg = Beleg.berichtet,
  });

  /// What the tradition says the result means, in plain words.
  final String tradition;

  /// Where the method comes from, with time and people.
  final String herkunft;

  /// What is known about its effect, honestly.
  final String wirkung;
  final String quelle;
  final String url;

  /// How well the origin story is backed.
  final Beleg beleg;
}

const _keineWirkung =
    'Eine Wirkung im wissenschaftlichen Sinn ist nicht nachgewiesen. Nimm das '
    'Ergebnis als Anstoß zum Nachdenken, nicht als Vorhersage.';

const ueberlieferungen = <String, Ueberlieferung>{
  'numerologie': Ueberlieferung(
    tradition: 'Die westliche Zahlenlehre sieht in jeder Zahl von 1 bis 9 '
        'eine Grundkraft. Die Quersumme des Geburtstags zeigt danach deinen '
        'Lebensweg, die Buchstaben deines Namens zeigen, wie du dich zeigst. '
        '11, 22 und 33 gelten als Meisterzahlen und werden nicht weiter '
        'zusammengezählt.',
    herkunft: 'Die Zahlenmystik geht auf die Schule des Pythagoras zurück '
        '(6. Jahrhundert v. Chr.). Die heutige Form mit Lebenszahl und '
        'Buchstabentabelle entstand um 1900, vor allem durch L. Dow Balliett '
        'und später Juno Jordan.',
    wirkung: _keineWirkung,
    quelle: 'Wikipedia: Numerologie',
    url: 'https://de.wikipedia.org/wiki/Numerologie',
  ),
  'biorhythmus': Ueberlieferung(
    tradition: 'Drei Wellen beginnen bei der Geburt: Körper (23 Tage), Gefühl '
        '(28 Tage) und Geist (33 Tage). Oben auf der Welle gilt ein Bereich '
        'als stark, unten als ruhebedürftig, an der Nulllinie als unsicher.',
    herkunft: 'Wilhelm Fließ, ein Berliner Arzt und Freund Sigmund Freuds, '
        'beschrieb die 23- und 28-Tage-Zyklen um 1900. Die 33-Tage-Welle kam '
        'in den 1920er-Jahren durch Alfred Teltscher dazu.',
    wirkung: 'Mehrere Studien haben keinen Zusammenhang zwischen diesen Wellen '
        'und Leistung oder Unfällen gefunden. $_keineWirkung',
    quelle: 'Wikipedia: Biorhythmus (Pseudowissenschaft)',
    url: 'https://de.wikipedia.org/wiki/Biorhythmus_(Pseudowissenschaft)',
    beleg: Beleg.belegt,
  ),
  'chakren': Ueberlieferung(
    tradition: 'Sieben Kraftzentren liegen entlang der Wirbelsäule, von der '
        'Wurzel bis zum Scheitel. Jedes steht für einen Lebensbereich, etwa '
        'Halt, Gefühl, Wille, Liebe, Ausdruck, Einsicht und Verbundenheit.',
    herkunft: 'Chakren werden in indischen Tantra-Schriften ab etwa dem 8. '
        'Jahrhundert beschrieben, mit unterschiedlicher Zahl. Das heutige '
        'Siebener-System prägte vor allem Arthur Avalons Buch "The Serpent '
        'Power" von 1919.',
    wirkung: 'Für Chakren als körperliche Organe gibt es keinen Nachweis. Die '
        'Lebensbereiche können dir trotzdem beim Nachdenken helfen.',
    quelle: 'Wikipedia: Chakra',
    url: 'https://de.wikipedia.org/wiki/Chakra',
  ),
  'kabbala': Ueberlieferung(
    tradition: 'Der Lebensbaum hat zehn Sephiroth und 22 Pfade dazwischen. '
        'Jede Sephira steht für eine Eigenschaft Gottes, die auch im Menschen '
        'wirkt, etwa Weisheit, Strenge, Schönheit oder Beständigkeit.',
    herkunft: 'Das Sefer Jetzira (etwa 2. bis 6. Jahrhundert) nennt zehn '
        'Sephiroth und 22 Buchstaben. Den Baum in seiner heutigen Form '
        'zeichneten Kabbalisten im 16. und 17. Jahrhundert. Die Zuordnung zu '
        'Geburtszahlen ist eine neuere westliche Deutung.',
    wirkung: _keineWirkung,
    quelle: 'Wikipedia: Sefirot',
    url: 'https://de.wikipedia.org/wiki/Sefirot',
  ),
  'hermetik': Ueberlieferung(
    tradition: 'Sieben Gesetze beschreiben, wie alles zusammenhängt: '
        'Geistigkeit, Entsprechung, Schwingung, Polarität, Rhythmus, Ursache '
        'und Wirkung sowie Geschlecht.',
    herkunft: 'Die sieben Gesetze stammen aus dem Buch "Kybalion" von 1908, '
        'erschienen unter dem Namen "Drei Eingeweihte". Es beruft sich auf '
        'Hermes Trismegistos und die antiken Hermetischen Schriften (etwa 1. '
        'bis 3. Jahrhundert), deren Inhalt aber anders ist.',
    wirkung: 'Die Gesetze sind Lebensregeln, keine Naturgesetze im Sinn der '
        'Physik.',
    quelle: 'Wikipedia: Kybalion',
    url: 'https://de.wikipedia.org/wiki/Kybalion',
    beleg: Beleg.belegt,
  ),
  'alltagszahlen': Ueberlieferung(
    tradition: 'Auch Hausnummern, Telefonnummern und Daten werden auf eine '
        'Ziffer von 1 bis 9 zusammengezählt. Die Ziffer soll den Ton eines '
        'Ortes oder Anlasses beschreiben.',
    herkunft: 'Diese Anwendung stammt aus der Numerologie des 20. '
        'Jahrhunderts, vor allem aus Ratgebern der 1970er- bis 1990er-Jahre.',
    wirkung: _keineWirkung,
    quelle: 'Wikipedia: Numerologie',
    url: 'https://de.wikipedia.org/wiki/Numerologie',
  ),
  'horoskop': Ueberlieferung(
    tradition: 'Das Geburtshoroskop zeigt, wo Sonne, Mond und Planeten zur '
        'Geburt im Tierkreis standen. Die Sonne steht danach für den Kern, '
        'der Mond für Gefühle, der Aszendent für die Art, wie man auf andere '
        'wirkt.',
    herkunft: 'Die ältesten erhaltenen Geburtshoroskope stammen aus Babylon '
        '(um 410 v. Chr.). Die Häuser und Aspekte ordnete Claudius Ptolemäus '
        'im Tetrabiblos (2. Jahrhundert). Die Planetenstände selbst sind '
        'astronomisch genau berechnet.',
    wirkung: 'Die Stände der Planeten stimmen. Dass sie den Charakter prägen, '
        'konnte in Studien nicht gezeigt werden, etwa in Shawn Carlsons '
        'Doppelblindtest von 1985.',
    quelle: 'Wikipedia: Astrologie',
    url: 'https://de.wikipedia.org/wiki/Astrologie',
    beleg: Beleg.belegt,
  ),
  'human_design': Ueberlieferung(
    tradition: 'Human Design mischt Astrologie, I Ging, Kabbala und Chakren. '
        'Aus Geburt und dem Stand der Sonne 88 Grad davor ergeben sich Typ, '
        'Strategie und Autorität.',
    herkunft: 'Das System stammt von Alan Robert Krakower, genannt Ra Uru Hu, '
        'der es nach eigener Aussage 1987 auf Ibiza in einer Eingebung '
        'empfing.',
    wirkung: _keineWirkung,
    quelle: 'Wikipedia (englisch): Human Design',
    url: 'https://en.wikipedia.org/wiki/Human_Design',
  ),
  'mondkalender': Ueberlieferung(
    tradition: 'Der zunehmende Mond gilt als Zeit für Anfang und Aufbau, der '
        'Vollmond als Höhepunkt, der abnehmende Mond als Zeit zum Loslassen '
        'und Aufräumen.',
    herkunft: 'Mondregeln für Saat und Ernte sind aus vielen Kulturen '
        'überliefert, etwa bei Hesiod (um 700 v. Chr.). Die heutigen '
        'Mondkalender gehen stark auf Johanna Paungger und Thomas Poppe '
        '(1991) zurück.',
    wirkung: 'Die Mondphase ist astronomisch genau berechnet. Für die Regeln '
        'zu Garten, Haarschnitt oder Gesundheit gibt es keinen Nachweis.',
    quelle: 'Wikipedia: Mondkalender',
    url: 'https://de.wikipedia.org/wiki/Mondkalender',
  ),
  'gematria': Ueberlieferung(
    tradition: 'Jeder Buchstabe hat einen Zahlenwert. Wörter mit gleicher '
        'Summe gelten als innerlich verwandt.',
    herkunft: 'Die hebräische Gematria ist seit der Zeit des Zweiten Tempels '
        'belegt und wird in Talmud und Midrasch verwendet. Griechische '
        'Zahlbuchstaben (Isopsephie) kannte man schon im 5. Jahrhundert v. '
        'Chr.',
    wirkung: 'Gematria ist eine Auslegungskunst. Gleiche Summen sind oft '
        'Zufall, weil viele Wörter auf dieselbe Zahl kommen.',
    quelle: 'Wikipedia: Gematria',
    url: 'https://de.wikipedia.org/wiki/Gematria',
    beleg: Beleg.belegt,
  ),
  'planetenstunden': Ueberlieferung(
    tradition: 'Jede Stunde des Tages und der Nacht wird von einem der sieben '
        'klassischen Planeten regiert. Die erste Stunde nach Sonnenaufgang '
        'gehört dem Herrscher des Wochentags.',
    herkunft: 'Die chaldäische Reihenfolge Saturn, Jupiter, Mars, Sonne, '
        'Venus, Merkur, Mond ist seit hellenistischer Zeit belegt. Aus ihr '
        'folgen auch die Namen unserer Wochentage, etwa Sonntag und Montag.',
    wirkung: _keineWirkung,
    quelle: 'Wikipedia: Planetenstunde',
    url: 'https://de.wikipedia.org/wiki/Planetenstunde',
    beleg: Beleg.belegt,
  ),
};
