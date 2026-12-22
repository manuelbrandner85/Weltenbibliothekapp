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
  'jahreshoroskop': Ueberlieferung(
    tradition: 'Jedes Jahr kehrt die Sonne an ihren Platz bei der Geburt '
        'zurück. Das Horoskop dieses Moments, Solar genannt, soll zeigen, '
        'worum es bis zum nächsten Geburtstag geht.',
    herkunft: 'Horoskope für den Jahrestag der Geburt kennt schon die Antike. '
        'Besonders ausführlich wurden sie im Mittelalter in der arabischen '
        'Astrologie beschrieben.',
    wirkung: _keineWirkung,
    quelle: 'Wikipedia: Astrologie',
    url: 'https://de.wikipedia.org/wiki/Astrologie',
  ),
  'profektion': Ueberlieferung(
    tradition: 'Jedes Lebensjahr gehört zu einem der zwölf Häuser. Mit dem '
        'ersten Jahr beginnt das erste Haus, mit jedem Geburtstag folgt das '
        'nächste. Der Planet, dem das Zeichen dieses Hauses gehört, führt '
        'durch das Jahr. Gerechnet wird mit den sieben Himmelskörpern, die man '
        'mit bloßem Auge sieht.',
    herkunft: 'Das Verfahren heißt Profektion und stammt aus der griechischen '
        'Astrologie der Antike. Ausführlich beschreibt es Vettius Valens im '
        '2. Jahrhundert. Arabische und persische Astrologen gaben es ins '
        'Mittelalter weiter.',
    wirkung: _keineWirkung,
    quelle: 'Wikipedia: Vettius Valens',
    url: 'https://de.wikipedia.org/wiki/Vettius_Valens',
  ),
  'geburtskarte': Ueberlieferung(
    tradition: 'Tag, Monat und Jahr der Geburt werden zusammengezählt, dann '
        'die Ziffern der Summe. Die Zahl führt zu einer der 22 großen '
        'Tarotkarten. Viele sehen in der höheren Zahl deine Art, nach außen zu '
        'leben, und in der kleineren dein Inneres.',
    herkunft: 'Tarotkarten sind seit dem 15. Jahrhundert ein Kartenspiel, erst '
        'Ende des 18. Jahrhunderts wurden sie zum Wahrsagen genutzt. Die '
        'Geburtskarten sind noch viel jünger. Bekannt wurden sie im späten 20. '
        'Jahrhundert durch Bücher aus den USA. Die Nummern folgen dem Deck von '
        'Waite und Smith, dort ist die 8 die Kraft und die 11 die '
        'Gerechtigkeit. In manchen Decks ist es umgekehrt.',
    wirkung: _keineWirkung,
    quelle: 'Wikipedia: Tarot',
    url: 'https://de.wikipedia.org/wiki/Tarot',
  ),
  'buchorakel': Ueberlieferung(
    tradition: 'Man denkt an eine Frage, schlägt ein Buch an einer zufälligen '
        'Stelle auf und liest den Satz als Antwort.',
    herkunft: 'Schon in der Antike nahm man dafür Homer und Vergil, später die '
        'Bibel. Eine Kirchenversammlung in Vannes verbot das im Jahr 465. Im '
        'Iran fragen bis heute viele den Dichter Hafis.',
    wirkung: 'Welche Stelle kommt, ist reiner Zufall. Was sie auslöst, sind '
        'deine eigenen Gedanken. $_keineWirkung',
    quelle: 'Wikipedia: Stichomantie',
    url: 'https://de.wikipedia.org/wiki/Stichomantie',
    beleg: Beleg.belegt,
  ),
  'neumond': Ueberlieferung(
    tradition: 'Der Neumond gilt als Anfang, der Vollmond als Höhepunkt. Wer '
        'am Neumond etwas aufschreibt, soll am Vollmond sehen, was gewachsen '
        'ist.',
    herkunft: 'Den neuen Mond feiern Menschen schon sehr lange. Im Judentum '
        'heißt der Tag Rosch Chodesch. Wunschlisten zum Neumond sind dagegen '
        'ein junger Brauch aus der heutigen Esoterik.',
    wirkung: 'Neumond und Vollmond sind astronomisch berechnet. Dass der Mond '
        'Wünsche erfüllt, ist nicht nachgewiesen. Aufschreiben kann dir aber '
        'helfen, dir über ein Ziel klar zu werden.',
    quelle: 'Wikipedia: Rosch Chodesch',
    url: 'https://de.wikipedia.org/wiki/Rosch_Chodesch',
  ),
  'chinesisch': Ueberlieferung(
    tradition: 'Zehn Himmelsstämme und zwölf Erdzweige bilden eine Runde von '
        '60. Mit ihr zählt man Jahre, Monate, Tage und Stunden. Die zwölf '
        'Tiere gehören zu den Erdzweigen. Vier solche Paare heißen vier '
        'Säulen oder Ba Zi, acht Zeichen.',
    herkunft: 'Die Tage zählt man in China schon seit der Shang-Zeit so, vor '
        'über 3000 Jahren. Die Deutung von Geburtsdaten mit Säulen entstand '
        'vor allem in der Tang- und Song-Zeit.',
    wirkung: _keineWirkung,
    quelle: 'Wikipedia: Chinesische Astrologie',
    url: 'https://de.wikipedia.org/wiki/Chinesische_Astrologie',
  ),
  'maya': Ueberlieferung(
    tradition: 'Der Tzolkin verbindet 13 Zahlen mit 20 Zeichen zu 260 Tagen. '
        'Der Tag der Geburt soll einen Menschen prägen. Im Hochland von '
        'Guatemala zählen Tageshüter bis heute so.',
    herkunft: 'Der Kalender ist in Mittelamerika seit über 2000 Jahren belegt. '
        'Für die Umrechnung nehmen wir die Zahl 584283, die am besten zu '
        'alten Inschriften und zur heutigen Zählung passt.',
    wirkung: _keineWirkung,
    quelle: 'Wikipedia: Tzolkin',
    url: 'https://de.wikipedia.org/wiki/Tzolkin',
    beleg: Beleg.belegt,
  ),
  'baumkreis': Ueberlieferung(
    tradition: 'Jedem Geburtstag gehört einer von 21 Bäumen. Er soll zeigen, '
        'was einen Menschen ausmacht.',
    herkunft: 'Oft heißt es, der Baumkreis sei keltisch. Das stimmt nicht. '
        'Robert Graves dachte sich 1948 einen Baumkalender aus. Die heutige '
        'Liste erschien um 1971 in Frankreich und kam in den 1980er-Jahren '
        'als Buch nach Deutschland.',
    wirkung: _keineWirkung,
    quelle: 'Wikipedia: Baumhoroskop',
    url: 'https://de.wikipedia.org/wiki/Baumhoroskop',
    beleg: Beleg.belegt,
  ),
  'vedisch': Ueberlieferung(
    tradition: 'Der Mond wandert durch 27 Häuser, die Nakshatras. Jedes hat '
        'einen Herrscher. Vom Haus bei der Geburt aus laufen neun '
        'Lebensphasen, zusammen 120 Jahre. Das heißt Vimshottari Dasha.',
    herkunft: 'Die Mondhäuser stehen schon in den alten Veden. Die Deutung '
        'von Geburtshoroskopen kam später dazu, auch mit Ideen aus '
        'Griechenland. Den Wert nach Lahiri legte Indien in den 1950er-Jahren '
        'für seinen Kalender fest.',
    wirkung: _keineWirkung,
    quelle: 'Wikipedia: Nakshatra',
    url: 'https://de.wikipedia.org/wiki/Nakshatra',
  ),
  'feng_shui': Ueberlieferung(
    tradition: 'Jeder Mensch hat nach der Lehre der acht Häuser eine Zahl, '
        'Kua genannt. Vier Himmelsrichtungen sollen ihn stärken. Das '
        'Neun-Sterne-Ki gibt jedem Jahr und Monat eine Zahl von 1 bis 9.',
    herkunft: 'Feng Shui ist in China über 1000 Jahre alt und half zuerst bei '
        'Gräbern und Häusern. Das Neun-Sterne-Ki in seiner heutigen Form '
        'stammt aus Japan, aus dem frühen 20. Jahrhundert.',
    wirkung: _keineWirkung,
    quelle: 'Wikipedia: Feng Shui',
    url: 'https://de.wikipedia.org/wiki/Feng_Shui',
  ),
  'lo_shu': Ueberlieferung(
    tradition: 'Im Lo-Shu hat jede Zahl von 1 bis 9 ihren Platz. Alle Linien '
        'ergeben 15. Die Ziffern des Geburtstags sollen zeigen, was stark ist '
        'und was man üben kann.',
    herkunft: 'Das Quadrat kennt man in China seit über 2000 Jahren. Nach der '
        'Sage trug es eine Schildkröte aus dem Fluss Luo auf dem Rücken. Die '
        'Deutung von Geburtstagen damit ist jung und kommt aus Büchern des '
        '20. Jahrhunderts.',
    wirkung: _keineWirkung,
    quelle: 'Wikipedia: Magisches Quadrat',
    url: 'https://de.wikipedia.org/wiki/Magisches_Quadrat',
  ),
  'guter_tag': Ueberlieferung(
    tradition: 'Zunehmender Mond soll stärken, was wachsen soll, abnehmender '
        'Mond hilft beim Loslassen. Dazu kommen das Zeichen, in dem der Mond '
        'steht, und der Planet des Wochentags.',
    herkunft: 'Gute und schlechte Tage suchte man schon im alten Ägypten und '
        'in Mesopotamien. Mondregeln standen später in vielen Bauern- und '
        'Hauskalendern.',
    wirkung: _keineWirkung,
    quelle: 'Wikipedia: Tagewählkalender',
    url: 'https://de.wikipedia.org/wiki/Hemerologie',
  ),
  // Origin of the tools without a calculation.
  'tarot': Ueberlieferung(
    tradition:
        'Das Tarot hat 78 Karten: 22 große Arkana mit Bildern wie dem Narren '
        'oder der Sonne und 56 kleine Arkana in vier Farben. In der Deutung '
        'steht jede Karte für eine Lage oder eine Haltung, und der Platz in '
        'der Legung sagt, worauf sie sich bezieht.',
    herkunft:
        'Tarot war zuerst ein Kartenspiel. Es entstand im 15. Jahrhundert in '
        'Norditalien. Erst 1781 schrieb der Geistliche Antoine Court de '
        'Gébelin, die Karten enthielten geheimes Wissen aus Ägypten. Einen '
        'Beleg dafür fand er nicht, Hieroglyphen konnte damals noch niemand '
        'lesen. Das bekannteste Deck von heute zeichnete Pamela Colman Smith '
        '1909 nach Vorgaben von Arthur Edward Waite.',
    wirkung:
        'Die Karten fallen zufällig. Was sie leisten können, ist ein neuer '
        'Blick: Du siehst ein Bild und merkst, woran es dich erinnert.',
    quelle: 'Wikipedia: Tarot',
    url: 'https://de.wikipedia.org/wiki/Tarot',
  ),
  'runen': Ueberlieferung(
    tradition:
        'Jede Rune hat einen Laut und einen Namen, etwa Vieh, Hagel oder '
        'Tag. Im heutigen Orakel deutet man diesen Namen: Vieh steht für '
        'Besitz, Hagel für eine Störung, Tag für Klarheit. Galdr nennt man '
        'gesungene Runenlaute, eine Binderune verbindet mehrere Runen an '
        'einem Stab. Wyrd ist das altenglische Wort für das, was einem '
        'geschieht.',
    herkunft: 'Runen sind die Schrift der germanischen Völker, die ältesten '
        'Inschriften sind aus dem 2. Jahrhundert. Die Namen kennen wir aus '
        'Gedichten des Mittelalters. Wie man vor 1500 Jahren mit Runen ein '
        'Orakel befragte, hat niemand aufgeschrieben. Die heutigen Deutungen '
        'und das Singen der einzelnen Laute entstanden im 20. Jahrhundert. '
        'Auch die Nationalsozialisten haben Runen benutzt und umgedeutet. '
        'Mit dem alten Gebrauch hat das nichts zu tun.',
    wirkung:
        'Welche Rune du ziehst, ist Zufall. Nimm sie als Stichwort, über das '
        'du nachdenkst.',
    quelle: 'Wikipedia: Runen',
    url: 'https://de.wikipedia.org/wiki/Runen',
  ),
  'iging': Ueberlieferung(
    tradition: 'Aus sechs Würfen entsteht ein Zeichen aus durchgezogenen und '
        'geteilten Linien. Es gibt 64 davon. Jedes beschreibt eine Lage, zum '
        'Beispiel den Anfang, das Warten oder den Streit, und rät zu einem '
        'Verhalten. Linien, die sich wandeln, zeigen auf ein zweites Zeichen.',
    herkunft:
        'Der älteste Teil des Buchs stammt aus der Zeit der Westlichen Zhou, '
        'also aus den Jahrhunderten nach 1000 vor Christus. Früher zählte '
        'man dafür 50 Stängel der Schafgarbe ab. Konfuzius galt lange als '
        'Verfasser der Kommentare, heute nimmt man das nicht mehr an. In '
        'Deutschland wurde das Buch 1924 durch die Übersetzung von Richard '
        'Wilhelm bekannt.',
    wirkung:
        'Der Wurf ist Zufall. Viele lesen das Buch deshalb als Sammlung von '
        'Lebensregeln, die zum Nachdenken anregt.',
    quelle: 'Wikipedia: I Ging',
    url: 'https://de.wikipedia.org/wiki/I_Ging',
  ),
  'kristalle': Ueberlieferung(
    tradition:
        'Wer mit Steinen arbeitet, ordnet jedem Stein eine Eigenschaft zu, '
        'oft nach seiner Farbe: Rosenquarz der Liebe, Amethyst der Ruhe. Man '
        'trägt ihn bei sich oder legt ihn auf.',
    herkunft:
        'Schon im alten Ägypten trugen Menschen Amulette aus Stein, und die '
        'Griechen hielten Bergkristall für Eis, das nicht mehr schmilzt. '
        'Hildegard von Bingen schrieb im 12. Jahrhundert über die Kraft der '
        'Edelsteine. Die heutigen Listen mit Chakren und Schwingungen kommen '
        'aus der New-Age-Bewegung des 20. Jahrhunderts.',
    wirkung:
        'Eine Heilwirkung von Steinen ist nicht nachgewiesen. 1999 gaben die '
        'Forscher French und Williams 80 Menschen echte und falsche '
        'Kristalle. Beide Gruppen spürten etwa das Gleiche. Bei Beschwerden '
        'geh bitte zum Arzt. Leg Steine auch nicht in dein Trinkwasser, '
        'manche geben giftige Stoffe ab.',
    quelle: 'Wikipedia (englisch): Crystal healing',
    url: 'https://en.wikipedia.org/wiki/Crystal_healing',
  ),
  'pendel': Ueberlieferung(
    tradition:
        'Das Pendel soll Fragen beantworten, auf die der Kopf keine Antwort '
        'hat. Zuerst legst du fest, welche Bewegung Ja und welche Nein '
        'bedeutet. Wer pendelt, sagt oft, die Antwort komme aus dem '
        'Unterbewusstsein.',
    herkunft:
        'Den ersten Bericht schrieb Ammianus Marcellinus. Im Jahr 371 ließen '
        'die Männer eines Komplotts gegen Kaiser Valens einen Ring an '
        'einem Faden über einer Schale mit Buchstaben schwingen, um den '
        'Namen des nächsten Kaisers zu erfahren. Im Zweiten Weltkrieg '
        'versuchte die deutsche '
        'Marine sogar, mit Pendeln Schiffe zu finden.',
    wirkung:
        'Deine Hand bewegt das Pendel selbst, ohne dass du es merkst. Schon '
        'der Gedanke an eine Bewegung spannt die Muskeln ein wenig an. Der '
        'Forscher William Carpenter beschrieb das 1852. Nutze das Pendel '
        'deshalb nie für Fragen zu Krankheit oder Geld.',
    quelle: 'Wikipedia: Siderisches Pendel',
    url: 'https://de.wikipedia.org/wiki/Siderisches_Pendel',
  ),
  'aura': Ueberlieferung(
    tradition:
        'Menschen, die eine Aura sehen, beschreiben farbiges Licht um den '
        'Körper. Jede Farbe soll für eine Stimmung oder eine Anlage stehen, '
        'Rot etwa für Kraft und Blau für Ruhe.',
    herkunft: 'Verbreitet hat die Vorstellung der Theosoph Charles Webster '
        'Leadbeater. Er ließ kurz nach 1900 in seinem Buch „Man Visible and '
        'Invisible“ farbige Tafeln der Aura drucken und verband sie später '
        'mit den Chakren. Die Reihe in Regenbogenfarben von heute geht auf '
        'ein Buch von Christopher Hills aus dem Jahr 1977 zurück.',
    wirkung: 'In Versuchen konnten Menschen, die Auren sehen, nicht sagen, ob '
        'hinter einer Trennwand jemand stand. Dieses Quiz misst nichts. Es '
        'ordnet deine Antworten einer Farbe zu.',
    quelle: 'Wikipedia (englisch): Aura',
    url: 'https://en.wikipedia.org/wiki/Aura_(paranormal)',
  ),
  'akasha': Ueberlieferung(
    tradition:
        'Nach dieser Lehre bleibt alles, was je gedacht und getan wurde, in '
        'einem großen Gedächtnis erhalten. Wer sich darauf einlässt, soll '
        'darin lesen können wie in einem Buch, auch über sein eigenes Leben.',
    herkunft: 'Akasha ist das Sanskritwort für Himmel oder Äther. Die Chronik '
        'selbst ist aber keine indische Lehre. Helena Blavatsky sprach 1877 '
        'von Tafeln im Astrallicht, Charles Webster Leadbeater benutzte den '
        'Namen 1899. Bekannt machte ihn bei uns Rudolf Steiner mit seiner '
        'Aufsatzreihe „Aus der Akasha-Chronik“ (1904 bis 1908).',
    wirkung:
        'Ob es ein solches Gedächtnis gibt, lässt sich nicht prüfen. Was du '
        'hier aufschreibst, kommt aus dir, und das kann schon viel sein.',
    quelle: 'Wikipedia: Akasha-Chronik',
    url: 'https://de.wikipedia.org/wiki/Akasha-Chronik',
  ),
  'frequenzen': Ueberlieferung(
    tradition: 'Bestimmte Töne sollen beruhigen, wach machen oder heilen. Oft '
        'genannt werden 432 Hertz, 528 Hertz und die sogenannten '
        'Solfeggio-Töne. Binaurale Töne spielen rechts und links zwei leicht '
        'verschiedene Töne, das Gehirn hört daraus ein Schweben.',
    herkunft:
        'Das Schweben im Kopf entdeckte der Physiker Heinrich Wilhelm Dove '
        '1839. Den Kammerton von 440 Hertz legte eine Konferenz in London '
        '1939 fest. Davor stimmte jede Stadt anders, und Giuseppe Verdi '
        'erwähnte 1884 auch 432 Schwingungen. Die Solfeggio-Reihe ist jung. '
        'Joseph Puleo leitete sie in den 1970er-Jahren mit Zahlenmystik aus '
        'der Bibel ab.',
    wirkung:
        'Eine Übersicht von 2023 wertete 14 Studien aus, ob binaurale Töne '
        'die Gehirnwellen verändern. Sechs sprachen dafür, acht dagegen. '
        'Musik kann dir guttun, eine Krankheit heilt sie nicht. Stell den '
        'Ton leise, vor allem mit Kopfhörern.',
    quelle: 'Wikipedia: Binaurale Beats',
    url: 'https://de.wikipedia.org/wiki/Binaurale_Beats',
  ),
  'traum': Ueberlieferung(
    tradition:
        'Seit Jahrtausenden suchen Menschen in Träumen nach einer Nachricht. '
        'Früher fragte man, was der Traum ankündigt. Heute fragt man eher, '
        'was er über die eigenen Gefühle erzählt.',
    herkunft:
        'Im alten Ägypten und in Griechenland schliefen Kranke im Tempel, um '
        'einen heilenden Traum zu bekommen. Artemidor schrieb im 2. '
        'Jahrhundert ein Traumbuch, das noch arabische Gelehrte benutzten. '
        'Sigmund Freud veröffentlichte 1899 „Die Traumdeutung“. Für ihn '
        'verbarg sich in jedem Traum ein Wunsch.',
    wirkung:
        'Wozu Träume da sind, ist nicht geklärt. Einige Hirnforscher halten '
        'sie für ein Nebenprodukt des Schlafs, andere sehen darin '
        'verarbeitete Gefühle. Ein Symbol bedeutet nicht für jeden das '
        'Gleiche. Wenn dich Albträume lange quälen, hol dir Hilfe bei einer '
        'Ärztin oder einem Arzt.',
    quelle: 'Wikipedia: Traumdeutung',
    url: 'https://de.wikipedia.org/wiki/Traumdeutung',
  ),
  'schamanen': Ueberlieferung(
    tradition:
        'Eine Schamanin oder ein Schamane reist für die Gemeinschaft in die '
        'Welt der Geister, oft mit Trommel und Gesang. Dort holt sie Rat '
        'oder bringt etwas Verlorenes zurück. Viele Völker kennen dabei '
        'Tiere als Helfer.',
    herkunft:
        'Das Wort kommt aus der Sprache der Ewenken in Sibirien. In Europa '
        'wurde es um 1700 durch Reiseberichte bekannt. Die geführte Reise '
        'mit gleichmäßigem Trommeln, wie du sie hier findest, geht auf den '
        'Amerikaner Michael Harner zurück. Er stellte sie 1980 als Methode '
        'für jeden vor. Mit den Bräuchen eines bestimmten Volkes ist sie '
        'nicht dasselbe.',
    wirkung:
        'Gleichmäßiges Trommeln und geschlossene Augen helfen vielen, sich '
        'innere Bilder vorzustellen. Wenn du an einer Psychose oder '
        'Epilepsie leidest, sprich vorher mit deiner Ärztin oder deinem Arzt.',
    quelle: 'Wikipedia: Schamanismus',
    url: 'https://de.wikipedia.org/wiki/Schamanismus',
  ),
  'yoga': Ueberlieferung(
    tradition:
        'Yoga soll Körper, Atem und Geist zusammenbringen. Die Haltungen '
        'heißen Asanas. In den alten Schriften sind sie nur ein Teil des '
        'Weges, dazu gehören auch Regeln für das Leben, Atemübungen und '
        'Meditation.',
    herkunft:
        'Die ältesten Texte zum Yoga stehen in den Upanishaden. Patanjali '
        'fasste die Lehre zwischen dem 2. Jahrhundert vor und dem 4. '
        'Jahrhundert nach Christus in kurzen Merksätzen zusammen. Die '
        'Körperübungen beschreibt die „Hathapradipika“ aus dem 15. '
        'Jahrhundert. Viele der heutigen Haltungen und der Sonnengruß in '
        'seiner jetzigen Form sind aus dem 20. Jahrhundert.',
    wirkung:
        'Regelmäßiges Üben kann beweglicher machen und entspannen. Hör auf, '
        'wenn etwas weh tut. Mit Rückenleiden, Bluthochdruck oder in der '
        'Schwangerschaft frag vorher deine Ärztin oder deinen Arzt.',
    quelle: 'Wikipedia: Yoga',
    url: 'https://de.wikipedia.org/wiki/Yoga',
  ),
  'mantras': Ueberlieferung(
    tradition: 'Ein Mantra ist eine Silbe, ein Wort oder ein Vers, den man '
        'wiederholt, laut, leise oder nur in Gedanken. Der Klang soll den '
        'Geist sammeln und mit einer Gottheit oder Kraft verbinden.',
    herkunft:
        'Die ältesten Mantras sind Gebete und Opfersprüche aus den indischen '
        'Veden. Das Wort kommt aus dem Sanskrit und heißt Spruch oder Hymne. '
        'Im Hinduismus ist Om die wichtigste Silbe, im Buddhismus und im '
        'Sikhismus gibt es eigene Mantras. Auch das Christentum kennt '
        'wiederholte Gebete, zum Beispiel das Jesusgebet.',
    wirkung: 'Wiederholtes Sprechen macht den Atem ruhig und hält die Gedanken '
        'fest. Dafür musst du nichts Bestimmtes glauben.',
    quelle: 'Wikipedia: Mantra',
    url: 'https://de.wikipedia.org/wiki/Mantra',
  ),
  'enneagramm': Ueberlieferung(
    tradition: 'Das Enneagramm beschreibt neun Typen. Jeder achtet auf etwas '
        'anderes zuerst, zum Beispiel auf Fehler, auf andere Menschen oder '
        'auf Gefahr. Die Zahl daneben, die stärker ist, heißt Flügel. Eine '
        'Linie zeigt, von welchem Typ man sich etwas abschauen kann.',
    herkunft: 'Das Zeichen mit den neun Punkten zeigte Georges Gurdjieff 1916 '
        'seinen Schülern. Er sagte, er habe es bei Sufis gefunden, '
        'nachprüfen ließ sich das nicht. Mit neun Persönlichkeiten verband '
        'es erst in den 1960er-Jahren der Bolivianer Óscar Ichazo. Der '
        'Psychiater Claudio Naranjo machte diese Lehre im Westen bekannt.',
    wirkung:
        'Das Enneagramm ist kein geprüfter psychologischer Test. Die Fragen '
        'hier haben wir selbst geschrieben. Nimm das Ergebnis als Anstoß und '
        'steck dich und andere nicht in eine Schublade.',
    quelle: 'Wikipedia: Enneagramm',
    url: 'https://de.wikipedia.org/wiki/Enneagramm',
  ),
  'ikigai': Ueberlieferung(
    tradition:
        'Ikigai heißt ungefähr: das, wofür es sich zu leben lohnt. In Japan '
        'meint man damit oft kleine Dinge wie die Enkel, den Garten oder die '
        'Musik.',
    herkunft: 'Das Wort steht schon im 14. Jahrhundert in einer japanischen '
        'Kriegschronik. Die Psychiaterin Mieko Kamiya schrieb 1966 ein viel '
        'gelesenes Buch darüber. Das Bild mit den vier Kreisen stammt nicht '
        'aus Japan. Es zeigte zuerst etwas anderes, den Lebenssinn nach '
        'Andrés Zuzunaga (2011), und Marc Winn schrieb das Wort Ikigai '
        'hinein.',
    wirkung: 'Vier Fragen geben dir noch keinen Lebenssinn. Sie helfen dir, in '
        'Ruhe zu sehen, was dir wichtig ist.',
    quelle: 'Wikipedia: Ikigai',
    url: 'https://de.wikipedia.org/wiki/Ikigai',
  ),
  'handlinien': Ueberlieferung(
    tradition:
        'In der Handlesekunst steht die Herzlinie für Gefühle, die Kopflinie '
        'für das Denken, die Lebenslinie für die Kraft und die '
        'Schicksalslinie für den eigenen Weg.',
    herkunft: 'Aus der Hand las man schon im alten Indien und in Babylon. Der '
        'Pfarrer Johannes Indagine aus Steinheim am Main veröffentlichte '
        '1522 ein Lehrbuch, das auf Deutsch „Die Kunst der Chiromantzey“ '
        'hieß und lange nachgedruckt wurde. Die Deutungen in diesem Werkzeug '
        'stehen so bei dem Iren Cheiro, der um 1900 Mark Twain und vielen '
        'anderen Berühmten aus der Hand las.',
    wirkung:
        'Dass Linien etwas über Charakter oder Zukunft verraten, ist nicht '
        'nachgewiesen. Der Psychologe Ray Hyman las als junger Mann aus der '
        'Hand und sagte seinen Kunden einmal das Gegenteil von dem, was die '
        'Linien zeigten. Sie fanden es genauso treffend. Die Länge der '
        'Lebenslinie sagt nichts über die Länge des Lebens.',
    quelle: 'Wikipedia: Handlesen',
    url: 'https://de.wikipedia.org/wiki/Handlesen',
  ),
  'krafttiere': Ueberlieferung(
    tradition: 'Ein Krafttier ist in dieser Vorstellung ein Tier, das einen '
        'Menschen begleitet und ihm eine Stärke zeigt. Man findet es im '
        'Traum, auf einer Trommelreise oder weil es einem immer wieder '
        'begegnet.',
    herkunft:
        'Tiere als Helfer kennen viele Völker, jedes auf seine eigene Weise. '
        'Das heutige Krafttier für jeden kommt aus dem Buch, mit dem Michael '
        'Harner 1980 seinen Schamanismus vorstellte. Was wir über die Tiere '
        'erzählen, steht jeweils bei dem Volk, aus dem die Geschichte kommt.',
    wirkung:
        'Niemand kann dir sagen, welches dein Tier ist. Nimm das, an dem du '
        'hängen bleibst, und lies, wie es wirklich lebt.',
    quelle: 'Wikipedia: Schamanismus',
    url: 'https://de.wikipedia.org/wiki/Schamanismus',
  ),
  'astralreise': Ueberlieferung(
    tradition:
        'Bei einer Astralreise soll sich das Bewusstsein vom Körper lösen '
        'und umherwandern. Viele berichten, sie hätten sich selbst von oben '
        'gesehen.',
    herkunft:
        'Geschichten von der Reise der Seele gibt es in vielen Kulturen. Im '
        '20. Jahrhundert schrieb der Amerikaner Robert Monroe Bücher über '
        'seine Erlebnisse und gründete ein Institut, das sie erforschen '
        'wollte.',
    wirkung:
        'Das Erlebnis gibt es wirklich. 2002 löste das Team von Olaf Blanke '
        'es aus, als es bei einer Patientin eine Stelle im Gehirn reizte. '
        'Dass dabei etwas den Körper verlässt, ist nicht gezeigt. Schlaf '
        'nicht absichtlich zu wenig, um so ein Erlebnis zu haben.',
    quelle: 'Wikipedia: Außerkörperliche Erfahrung',
    url: 'https://de.wikipedia.org/wiki/Au%C3%9Ferk%C3%B6rperliche_Erfahrung',
  ),
  'archetypen': Ueberlieferung(
    tradition: 'Zwölf Urbilder wie Held, Weiser oder Rebell sollen zeigen, '
        'welche Muster einen Menschen antreiben.',
    herkunft: 'Die Idee der Archetypen als Urbilder in der Seele stammt von '
        'C. G. Jung. Die zwölf Typen gehen auf das Buch „The Hero and the '
        'Outlaw“ von Margaret Mark und Carol S. Pearson (2001) zurück. Jung '
        'und Pearson verbinden Archetypen nicht mit Zahlen; die Zuordnung zu '
        'einer Zahl ist eine Spielregel dieser App.',
    wirkung: 'Die zwölf Typen sind ein Werkzeug zum Nachdenken und aus der '
        'Werbung bekannt, kein geprüfter Persönlichkeitstest.',
    quelle: 'Wikipedia: Archetyp (Psychologie)',
    url: 'https://de.wikipedia.org/wiki/Archetyp_(Psychologie)',
    beleg: Beleg.belegt,
  ),
  'ayurveda': Ueberlieferung(
    tradition: 'Drei Kräfte, Vata, Pitta und Kapha genannt, sollen in jedem '
        'Menschen in eigener Mischung wirken. Wer seine Mischung kennt, soll '
        'Essen, Schlaf und Tageslauf danach richten.',
    herkunft: 'Die Lehre von den drei Doshas steht in den alten indischen '
        'Lehrbüchern der Heilkunde, vor allem in der Charaka Samhita, die '
        'über mehrere Jahrhunderte um die Zeitenwende entstand.',
    wirkung: 'Dass es die drei Typen gibt und sie mit einem Fragebogen '
        'bestimmt werden können, ist wissenschaftlich nicht bestätigt. '
        'Ayurveda ersetzt keinen Arzt.',
    quelle: 'Wikipedia: Ayurveda',
    url: 'https://de.wikipedia.org/wiki/Ayurveda',
    beleg: Beleg.belegt,
  ),
  'ihr_zwei': Ueberlieferung(
    tradition: 'Hier kommen drei Lehren zusammen: die Zahlen beider Namen und '
        'Geburtstage, der Vergleich zweier Horoskope und die Wellen des '
        'Biorhythmus von zwei Menschen.',
    herkunft: 'Zwei Horoskope zu vergleichen, kennt schon die Astrologie der '
        'Antike. Die Zahlenlehre in ihrer heutigen Form entstand im 20. '
        'Jahrhundert, den Biorhythmus beschrieb Wilhelm Fließ um 1900.',
    wirkung: 'Ob zwei Menschen zueinander passen, lässt sich mit keiner '
        'dieser Lehren vorhersagen. $_keineWirkung',
    quelle: 'Wikipedia: Astrologie',
    url: 'https://de.wikipedia.org/wiki/Astrologie',
  ),
};
