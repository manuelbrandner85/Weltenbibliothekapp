// Short, plain explanations of the technical words of the Spirit tools.
// Each text says what the word means in the tradition it comes from; it does
// not claim that the tradition is proven.

const Map<String, String> spiritGlossar = {
  // ── Astrologie ─────────────────────────────────────────────────────────
  'Aszendent': 'Das Tierkreiszeichen, das bei deiner Geburt im Osten am '
      'Horizont aufging. Man braucht dafür Geburtszeit und Geburtsort. In der '
      'Astrologie steht er für dein Auftreten und den ersten Eindruck, den du '
      'machst.',
  'Häuser': 'Die zwölf Abschnitte eines Horoskops. Sie werden aus Geburtszeit '
      'und Geburtsort berechnet, das erste Haus beginnt am Aszendenten. Jedes '
      'Haus steht für einen Lebensbereich, zum Beispiel Beziehungen oder '
      'Arbeit.',
  'Haus': 'Einer der zwölf Abschnitte eines Horoskops. Jedes Haus steht für '
      'einen Lebensbereich, zum Beispiel das 7. Haus für Partnerschaft.',
  'Aspekt': 'Ein bestimmter Winkel zwischen zwei Planeten, von der Erde aus '
      'gesehen. Die wichtigsten sind Konjunktion (0°), Sextil (60°), Quadrat '
      '(90°), Trigon (120°) und Opposition (180°).',
  'Konjunktion': 'Zwei Planeten stehen am Himmel fast an derselben Stelle, '
      'Winkel etwa 0 Grad. Ihre Themen verbinden sich und wirken nach der '
      'Überlieferung besonders stark.',
  'Sextil': 'Zwei Planeten stehen etwa 60 Grad auseinander. Das gilt als '
      'günstige Gelegenheit, die man aber selbst nutzen muss.',
  'Quadrat': 'Zwei Planeten stehen etwa 90 Grad auseinander. Das gilt als '
      'Spannung, die zum Handeln drängt.',
  'Trigon': 'Zwei Planeten stehen etwa 120 Grad auseinander, ein Drittel des '
      'Kreises. Das gilt als harmonisch: Dinge fallen leichter.',
  'Opposition': 'Zwei Planeten stehen sich gegenüber, etwa 180 Grad. Das gilt '
      'als Gegensatz, der oft über andere Menschen spürbar wird.',
  'Orbis': 'Wie viele Grad ein Winkel vom genauen Wert abweichen darf, damit '
      'er noch als Aspekt zählt. Zum Beispiel gilt 117 Grad bei einem Orbis '
      'von 8 Grad noch als Trigon.',
  'Transit': 'Ein Planet, wie er heute am Himmel steht, bildet einen Winkel zu '
      'einem Punkt deines Geburtshoroskops. Transite ändern sich ständig, '
      'langsame Planeten wirken über Monate.',
  'rückläufig': 'Von der Erde aus sieht es so aus, als laufe ein Planet einige '
      'Wochen rückwärts durch den Tierkreis. Das ist eine Täuschung durch die '
      'eigene Bewegung der Erde. Astrologisch gilt die Zeit als gut zum '
      'Überprüfen statt zum Neubeginn.',
  'Geburtshoroskop': 'Ein Bild des Himmels im Moment deiner Geburt: wo Sonne, '
      'Mond und Planeten standen. Ohne Geburtszeit fehlen Aszendent und '
      'Häuser.',
  'Tierkreiszeichen': 'Die zwölf gleich großen Abschnitte von je 30 Grad auf '
      'der Sonnenbahn, beginnend beim Frühlingspunkt mit dem Widder. Sie sind '
      'nicht dasselbe wie die Sternbilder am Himmel.',
  'Planetenstunde': 'Eine alte Zeiteinteilung: Die Zeit von Sonnenaufgang bis '
      'Sonnenuntergang wird in zwölf gleiche Teile geteilt, die Nacht ebenso. '
      'Jede Stunde gehört einem der sieben klassischen Wandelsterne.',
  'Jahresherrscher': 'Der Planet, der nach der Überlieferung dein persönliches '
      'Jahr von Geburtstag zu Geburtstag prägt. Er ergibt sich aus deinem Alter '
      'oder aus dem Zeichen am Aszendenten des Jahreshoroskops.',
  'Solar': 'Kurz für Solarhoroskop: das Horoskop für den Moment, in dem die '
      'Sonne jedes Jahr genau an ihren Platz bei deiner Geburt zurückkehrt.',
  // ── Chinesisch / Feng Shui ─────────────────────────────────────────────
  'Ba-Zi-Säulen': 'Ba Zi heißt „acht Zeichen“. Jahr, Monat, Tag und Stunde der '
      'Geburt werden je als Säule aus einem Himmelsstamm und einem Erdzweig '
      'geschrieben. Vier Säulen mal zwei Zeichen ergeben acht Zeichen.',
  'Säule': 'Im Ba Zi ein Paar aus Himmelsstamm (oben) und Erdzweig (unten), '
      'jeweils für Jahr, Monat, Tag oder Stunde der Geburt.',
  'Tagesmeister': 'Im Ba Zi der Himmelsstamm deiner Tagessäule. Er gilt als das '
      'Zeichen für dich selbst, alle anderen Zeichen werden auf ihn bezogen.',
  'Himmelsstamm': 'Eines von zehn Zeichen der chinesischen Zeitrechnung. Jedes '
      'gehört zu einem der fünf Elemente Holz, Feuer, Erde, Metall oder Wasser, '
      'jeweils als Yang oder Yin.',
  'Erdzweig': 'Eines von zwölf Zeichen der chinesischen Zeitrechnung, jedes mit '
      'einem Tier des chinesischen Tierkreises verbunden, zum Beispiel Ratte '
      'oder Drache.',
  'Fünf Elemente': 'Holz, Feuer, Erde, Metall und Wasser. In der chinesischen '
      'Lehre nähren oder bremsen sie sich gegenseitig in festen Kreisläufen.',
  'Kua-Zahl': 'Eine Zahl von 1 bis 9 aus Geburtsjahr und Geschlecht. Im Feng '
      'Shui zeigt sie, welche Himmelsrichtungen als günstig gelten.',
  'Jahresstern': 'Im Feng Shui der Stern von 1 bis 9, der für ein Kalenderjahr '
      'in der Mitte steht. Er wechselt jedes Jahr Anfang Februar.',
  // ── Maya ───────────────────────────────────────────────────────────────
  'Kin': 'Ein Tag im heiligen Maya-Kalender Tzolkin. Es gibt 260 Kin, jedes '
      'ist eine Verbindung aus einem Ton (1 bis 13) und einem Siegel (eines '
      'von 20).',
  'Ton': 'Im Maya-Kalender eine der Zahlen 1 bis 13. Sie zeigt, in welcher '
      'Phase einer Welle von dreizehn Tagen ein Tag steht.',
  'Siegel': 'Im Maya-Kalender eines der zwanzig Tageszeichen, zum Beispiel '
      'Drache, Wind oder Nacht. Zusammen mit dem Ton ergibt es den Tag, das Kin.',
  'Tzolkin': 'Der heilige Kalender der Maya mit 260 Tagen: 13 Töne mal 20 '
      'Siegel.',
  // ── Vedisch ────────────────────────────────────────────────────────────
  'Nakshatra':
      'Eines der 27 Mondhäuser der indischen Astrologie. Der Tierkreis '
          'wird dafür in 27 Abschnitte von je 13 Grad 20 Minuten geteilt. Das '
          'Nakshatra des Mondes bei deiner Geburt gilt als besonders wichtig.',
  'Dasha': 'In der indischen Astrologie ein Zeitabschnitt deines Lebens, über '
      'den ein Planet herrscht. Die Reihenfolge und Länge der Abschnitte '
      'ergeben sich aus dem Stand des Mondes bei der Geburt.',
  'Mahadasha': 'Ein großer Lebensabschnitt im System der Dashas, je nach Planet '
      '6 bis 20 Jahre lang. Alle neun Abschnitte zusammen dauern 120 Jahre.',
  'Antardasha': 'Ein kürzerer Abschnitt innerhalb einer Mahadasha, mit einem '
      'zweiten Planeten, der mitwirkt.',
  'Siderisch': 'Ein Tierkreis, der an den Sternbildern festgemacht ist. Die '
      'indische Astrologie nutzt ihn. Er liegt heute etwa 24 Grad neben dem '
      'westlichen Tierkreis.',
  // ── Human Design ───────────────────────────────────────────────────────
  'HD-Tor': 'Im Human Design einer von 64 Abschnitten des Tierkreises, '
      'angelehnt an die 64 Zeichen des I Ging. Steht bei deiner Geburt ein '
      'Planet darin, gilt das Tor als aktiviert.',
  'Tor': 'Im Human Design einer von 64 Abschnitten des Tierkreises, angelehnt '
      'an die 64 Zeichen des I Ging.',
  'HD-Kanal': 'Im Human Design die Verbindung zweier Tore zwischen zwei '
      'Zentren. Sind beide Tore aktiviert, ist der Kanal geschlossen und beide '
      'Zentren gelten als definiert.',
  'Kanal': 'Im Human Design die Verbindung zweier Tore zwischen zwei Zentren.',
  'Zentrum': 'Im Human Design einer der neun Knoten im Körperbild, zum Beispiel '
      'Kopf, Kehle oder Herz. Ein farbiges Zentrum gilt als definiert, also als '
      'beständige Eigenschaft.',
  'Typ': 'Im Human Design eine von fünf Grundarten: Generator, Manifestierender '
      'Generator, Manifestor, Projektor und Reflektor. Der Typ ergibt sich aus '
      'den definierten Zentren.',
  'Autorität': 'Im Human Design die Stelle im Körperbild, nach der du gute '
      'Entscheidungen treffen sollst, zum Beispiel Bauchgefühl oder Gefühle '
      'erst abwarten.',
  'Profil':
      'Im Human Design zwei Zahlen wie 3/5. Sie kommen aus den Linien der '
          'Sonnen-Tore bei Geburt und etwa 88 Tage davor und beschreiben deine '
          'Rolle im Leben.',
  'Strategie': 'Im Human Design die Art, wie dein Typ nach der Lehre am besten '
      'handelt, zum Beispiel „auf eine Gelegenheit antworten“.',
  // ── Runen ──────────────────────────────────────────────────────────────
  'Rune': 'Ein Schriftzeichen der alten Germanen. Jede Rune hat einen Laut, '
      'einen Namen und eine Bedeutung, zum Beispiel Fehu für Besitz.',
  'Futhark': 'Das älteste Runenalphabet mit 24 Zeichen. Der Name kommt von den '
      'ersten sechs Runen: F, U, Th, A, R, K.',
  'Binderune': 'Zwei oder mehr Runen, die zu einem Zeichen verbunden werden. '
      'Man findet sie auf alten Inschriften; heute nutzt man sie als '
      'persönliches Zeichen für einen Wunsch.',
  'Galdr': 'Das gesungene oder gesprochene Wiederholen von Runennamen, eine '
      'alte nordische Form von Zauberspruch und Meditation.',
  'Aett': 'Eine Reihe aus acht Runen. Das ältere Futhark hat drei Aettir.',
  'Merkstave': 'Eine Rune, die umgekehrt liegt. Bei Runen ohne oben und unten '
      'gibt es das nicht. Manche lesen sie als abgeschwächte Bedeutung.',
  // ── Kabbala ────────────────────────────────────────────────────────────
  'Sephira': 'Eine der zehn Kugeln am kabbalistischen Lebensbaum, zum Beispiel '
      'Kether (Krone) oben und Malkuth (Reich) unten. Jede steht für eine '
      'Eigenschaft. Mehrzahl: Sephiroth.',
  'Sephiroth':
      'Die zehn Kugeln am kabbalistischen Lebensbaum, Einzahl Sephira.',
  'Pfad': 'Am kabbalistischen Lebensbaum eine der 22 Verbindungen zwischen den '
      'Sephiroth. Jeder Pfad ist einem hebräischen Buchstaben zugeordnet.',
  'Lebensbaum': 'Das Bild der Kabbala aus zehn Sephiroth und 22 Pfaden. Es '
      'beschreibt den Weg vom Göttlichen bis in die Welt.',
  'Gematria': 'Jeder Buchstabe bekommt eine Zahl, die Zahlen eines Wortes '
      'werden zusammengezählt. Wörter mit gleicher Summe gelten in der '
      'Überlieferung als verwandt.',
  // ── Numerologie ────────────────────────────────────────────────────────
  'Lebenszahl': 'Die wichtigste Zahl der Numerologie. Man zählt Tag, Monat und '
      'Jahr der Geburt zusammen und rechnet so lange die Quersumme, bis eine '
      'Zahl von 1 bis 9 bleibt. 11, 22 und 33 bleiben stehen.',
  'Meisterzahl': 'Die Zahlen 11, 22 und 33. Sie werden in der Numerologie '
      'nicht weiter zusammengezählt und gelten als besonders starke Form von '
      '2, 4 und 6.',
  'Karmazahl': 'Die Zahlen 13, 14, 16 und 19, wenn sie unterwegs in einer '
      'Rechnung auftauchen. Sie gelten in der Numerologie als Hinweis auf ein '
      'Lebensthema, an dem man wachsen soll.',
  'Quersumme':
      'Alle Ziffern einer Zahl zusammengezählt. Die Quersumme von 1990 '
          'ist 1+9+9+0 = 19.',
  'Ausdruckszahl': 'Die Summe aller Buchstaben deines vollen Geburtsnamens, '
      'auf eine Ziffer gebracht. Sie steht für deine Begabungen.',
  'Seelenzahl': 'Die Summe der Vokale deines Namens. Sie steht in der '
      'Numerologie für deinen Herzenswunsch.',
  'Persönliches Jahr': 'Geburtstag und Geburtsmonat plus das laufende '
      'Kalenderjahr, auf eine Ziffer gebracht. Die Zahlen 1 bis 9 bilden einen '
      'Kreislauf von neun Jahren.',
  'Tageszahl': 'Dein persönlicher Tag in der Numerologie: persönliches Jahr '
      'plus Monat plus Tag, auf eine Ziffer von 1 bis 9 gebracht.',
  'Lo-Shu-Quadrat': 'Ein altes chinesisches Zahlenquadrat aus 3 mal 3 Feldern. '
      'Jede Zeile, Spalte und Diagonale ergibt 15. In der Numerologie trägt man '
      'die Ziffern des Geburtsdatums ein.',
  // ── Weitere ────────────────────────────────────────────────────────────
  'Chakra': 'Ein Energiezentrum nach indischer Lehre. Meist zählt man sieben '
      'entlang der Wirbelsäule, vom Wurzelchakra bis zum Kronenchakra. Messen '
      'lassen sie sich nicht.',
  'Meridian': 'In der chinesischen Medizin eine Leitbahn, durch die die '
      'Lebenskraft Qi fließen soll. Akupunkturpunkte liegen auf den '
      'Meridianen.',
  'Biorhythmus': 'Drei Wellen, die mit der Geburt beginnen: Körper alle 23 '
      'Tage, Gefühl alle 28 und Geist alle 33. Die Idee stammt um 1900; Studien '
      'konnten keine Wirkung belegen.',
  'Wechseltag': 'Beim Biorhythmus der Tag, an dem eine Welle die Mitte '
      'kreuzt. Er gilt als unruhiger Tag.',
  'Archetyp': 'Ein Urbild, das in Märchen, Träumen und Mythen überall auftaucht, '
      'zum Beispiel der Held oder die weise Alte. Der Begriff stammt von C. G. '
      'Jung.',
  'Mudra': 'Eine Haltung der Hände aus Yoga und Buddhismus, zum Beispiel '
      'Daumen und Zeigefinger zum Kreis. Sie wird in der Meditation gehalten.',
  'Mantra': 'Ein Wort, eine Silbe oder ein Satz, die man wiederholt, laut oder '
      'still, um sich zu sammeln. Bekannt ist „Om“.',
  'Sigille':
      'Ein selbst gezeichnetes Zeichen für einen Wunsch. Man formt es aus '
          'den Buchstaben des Wunsches, bis man den Satz nicht mehr lesen kann.',
  'Tageskarte':
      'Eine Karte, die du einmal am Tag ziehst. Sie gilt als Anregung '
          'für den Tag, nicht als Vorhersage.',
};

String _schluessel(String wort) => wort
    .trim()
    .toLowerCase()
    .replaceAll(RegExp(r'[\s\-–]+'), '')
    .replaceAll('ä', 'ae')
    .replaceAll('ö', 'oe')
    .replaceAll('ü', 'ue')
    .replaceAll('ß', 'ss');

final Map<String, String> _nachSchluessel = {
  for (final e in spiritGlossar.entries) _schluessel(e.key): e.value,
};

/// Explanation of [wort], or null if the glossary does not know it. Case,
/// spaces, hyphens and umlaut spellings do not matter ("ba zi säulen",
/// "Ba-Zi-Saeulen").
String? glossar(String wort) {
  final direkt = spiritGlossar[wort];
  if (direkt != null) return direkt;
  final key = _schluessel(wort);
  if (key.isEmpty) return null;
  return _nachSchluessel[key];
}
