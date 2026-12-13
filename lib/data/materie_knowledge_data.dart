import '../models/knowledge_extended_models.dart';

// Matter: files, people and institutions, first part.
// Pictures, sources and links: lib/data/wissen/artikel_beilagen_*.dart.
// The reading time follows from the length of the text.

final List<KnowledgeEntry> materieKnowledgeDatabase = [
  KnowledgeEntry(
    id: 'mat_001',
    world: 'materie',
    title: 'MK-Ultra: Die Versuche der CIA mit dem menschlichen Geist',
    description:
        'Zwanzig Jahre lang ließ die CIA an ahnungslosen Menschen Drogen und '
        'Verhörmethoden testen. Was davon in den Akten steht und was mit ihnen '
        'verschwand.',
    fullContent: '''
Im April 1953 genehmigte der Direktor der CIA, Allen Dulles, ein Programm mit dem Decknamen MK-Ultra. Es sollte klären, ob sich das Verhalten eines Menschen durch Drogen, Hypnose, Reizentzug oder Druck steuern lässt. Der Anlass war die Angst, die Sowjetunion und China könnten solche Methoden bereits beherrschen.

## Wer beteiligt war
Geleitet wurde das Programm von dem Chemiker Sidney Gottlieb. Geforscht wurde nicht nur in eigenen Räumen. Mehr als 80 Einrichtungen waren beteiligt, darunter Universitäten, Krankenhäuser und Gefängnisse. Viele bekamen ihr Geld über Tarnstiftungen und erfuhren nicht, wer dahinterstand.

Ein Teil der Versuchspersonen hatte zugestimmt. Andere wussten von nichts. Menschen bekamen LSD, ohne dass man es ihnen sagte. Der bekannteste Fall ist Frank Olson, ein Wissenschaftler der US-Armee. Er stürzte im November 1953 aus einem Hotelfenster in New York, wenige Tage nachdem ihm Gottlieb heimlich LSD verabreicht hatte. 1994 ließ seine Familie den Leichnam untersuchen. Der beauftragte Gerichtsmediziner James Starrs sprach danach von einem Tötungsdelikt. Vor Gericht wurde das nie geklärt.

## Warum so vieles fehlt
1973 befahl der damalige CIA-Direktor Richard Helms, die Akten des Programms zu vernichten. Etwa 20.000 Seiten blieben übrig, weil sie in einem Lager für Finanzunterlagen am falschen Platz lagen. Sie kamen 1977 durch eine Anfrage nach dem Informationsfreiheitsgesetz ans Licht.

## Zwei verschiedene Untersuchungen
Oft wird beides vermischt. Der Church-Ausschuss des Senats deckte 1975 viele Übergriffe der Geheimdienste auf, auch die Drogenversuche. Die eigene große Anhörung zu MK-Ultra fand erst im August 1977 statt, nachdem die Finanzakten aufgetaucht waren.

## Was sich daraus sagen lässt
Die Versuche gab es, ebenso den Schaden, den sie angerichtet haben. Dass die CIA am Ende eine verlässliche Gedankensteuerung gefunden hätte, geht aus den erhaltenen Papieren nicht hervor. Gottlieb selbst hielt die Ergebnisse für wenig brauchbar. Weil die meisten Unterlagen vernichtet sind, bleibt ein Teil der Geschichte für immer offen. In unserer Akte im Bereich Vorhang findest du die Dokumente dazu.
''',
    category: 'Geheimdienste',
    type: 'research',
    tags: ['CIA', 'MK-Ultra', 'LSD', 'Kalter Krieg', 'Menschenversuche'],
    createdAt: DateTime(2024, 1, 15),
  ),
  KnowledgeEntry(
    id: 'mat_002',
    world: 'materie',
    title: 'Operation Northwoods: Der Plan, den Kennedy nicht ausführte',
    description:
        '1962 schlugen die höchsten Militärs der USA vor, Anschläge '
        'vorzutäuschen, um in Kuba einmarschieren zu können. Das Papier ist '
        'erhalten.',
    fullContent: '''
Am 13. März 1962 legte der Vorsitzende der Vereinigten Stabschefs, General Lyman Lemnitzer, dem Verteidigungsminister Robert McNamara ein streng geheimes Papier vor. Die Überschrift lautet übersetzt „Rechtfertigung für ein militärisches Eingreifen der USA in Kuba“. Es ist eine Sammlung von Vorwänden.

## Was darin steht
Ein knappes Jahr vorher war die Landung in der Schweinebucht gescheitert. Die Regierung suchte nach Wegen, Fidel Castro loszuwerden. Die Stabschefs schlugen unter anderem vor:

- einen Angriff auf den US-Stützpunkt Guantánamo durch verkleidete Kubaner vorzutäuschen
- ein amerikanisches Schiff zu sprengen und Kuba die Schuld zu geben
- eine Terrorwelle in Miami und Washington zu inszenieren, die Kuba zugeschrieben wird
- den Abschuss einer Passagiermaschine vorzutäuschen, wobei ein unbemanntes Flugzeug das echte ersetzt

Einige Vorschläge hätten nur vorgetäuschte Opfer gebraucht. Bei anderen, etwa Angriffen auf Boote mit Flüchtlingen aus Kuba, hätten echte Menschen verletzt werden können. Das Papier sagt es selbst: Verlustlisten in den Zeitungen würden eine hilfreiche Welle der Empörung auslösen.

## Was daraus wurde
Nichts davon wurde ausgeführt. Präsident Kennedy lehnte einen Einmarsch in dieser Zeit ab. Lemnitzer wurde im Herbst 1962 nicht für eine weitere Amtszeit als Vorsitzender der Stabschefs bestätigt und übernahm später den Oberbefehl der NATO in Europa.

Bekannt wurde das Dokument erst 1997. Die Behörde, die Akten zum Mord an Kennedy prüfte, gab es damals frei. 2001 beschrieb es der Journalist James Bamford in einem Buch, und das National Security Archive stellte es ins Netz.

## Wie man es einordnet
Northwoods zeigt, dass hohe Militärs bereit waren, die eigene Bevölkerung zu täuschen, und dass dieser Plan an der politischen Führung scheiterte. Manche ziehen daraus den Schluss, auch spätere Ereignisse seien inszeniert gewesen. Das Papier beweist das nicht. Es zeigt, dass man über solche Wege nachgedacht hat, und es erklärt, warum viele Menschen offiziellen Darstellungen seither genauer auf den Grund gehen.
''',
    category: 'Krieg und Politik',
    type: 'research',
    tags: ['Northwoods', 'Kuba', 'Kennedy', 'Falsche Flagge', 'Pentagon'],
    createdAt: DateTime(2024, 1, 16),
  ),
  KnowledgeEntry(
    id: 'mat_003',
    world: 'materie',
    title: 'COINTELPRO: Wie das FBI die eigenen Bürger bekämpfte',
    description:
        'Von 1956 bis 1971 überwachte und zersetzte das FBI politische Gruppen '
        'in den USA. Ans Licht kam es durch einen Einbruch.',
    fullContent: '''
COINTELPRO ist die Abkürzung für „Counterintelligence Program“, also Programm zur Spionageabwehr. Das FBI unter J. Edgar Hoover begann damit 1956. Zuerst richtete es sich gegen die Kommunistische Partei der USA. Später kamen die Bürgerrechtsbewegung, die Black Panther Party, Gegner des Vietnamkriegs, die Unabhängigkeitsbewegung Puerto Ricos und auch der Ku-Klux-Klan dazu.

## Die Methoden
Das FBI sammelte nicht nur Informationen. Es sollte Gruppen „aufdecken, stören, irreführen, diskreditieren oder anderweitig neutralisieren“. So steht es sinngemäß in den eigenen Anweisungen. Beamte schrieben anonyme Briefe, um Freunde gegeneinander aufzubringen. Sie verbreiteten falsche Nachrichten, setzten Arbeitgeber und Vermieter unter Druck und schleusten Spitzel ein.

Besonders bekannt ist der Umgang mit Martin Luther King. Nach seiner Rede in Washington 1963 nannte ihn ein leitender FBI-Beamter den gefährlichsten Schwarzen der Zukunft in diesem Land. Im November 1964 schickte das FBI ihm Tonaufnahmen aus Hotelzimmern und einen anonymen Brief, den King als Aufforderung zum Selbstmord verstand.

Am 4. Dezember 1969 erschoss die Polizei in Chicago Fred Hampton, einen jungen Anführer der Black Panther. Ein Spitzel des FBI hatte zuvor den Grundriss der Wohnung weitergegeben. Die Familien der Opfer erhielten später eine Entschädigung. Ob das FBI den Tod gewollt hat, ist nicht geklärt.

## Wie es aufflog
In der Nacht des 8. März 1971 brachen Kriegsgegner in ein kleines FBI-Büro in Media im Staat Pennsylvania ein. Viele Menschen hörten gerade den Boxkampf von Muhammad Ali gegen Joe Frazier. Die Gruppe nahm die Akten mit und schickte sie an Zeitungen. Noch im April 1971 beendete Hoover das Programm offiziell. Wer die Einbrecher waren, erfuhr die Öffentlichkeit erst 2014.

## Was blieb
Der Church-Ausschuss des Senats untersuchte das Programm 1975 und 1976 und kam zu dem Ergebnis, dass viele der Methoden in einer Demokratie untragbar seien. 1978 entstand ein Gesetz, das Überwachung aus Gründen der nationalen Sicherheit an die Zustimmung eines Gerichts bindet. Viele Originalseiten kannst du heute beim FBI selbst lesen, einige mit geschwärzten Stellen.
''',
    category: 'Geheimdienste',
    type: 'research',
    tags: [
      'FBI',
      'COINTELPRO',
      'Martin Luther King',
      'Bürgerrechte',
      'Überwachung',
    ],
    createdAt: DateTime(2024, 1, 17),
  ),
  KnowledgeEntry(
    id: 'mat_004',
    world: 'materie',
    title: 'Gladio: Die geheimen Armeen der NATO-Staaten',
    description:
        'In vielen Ländern Westeuropas gab es verborgene Gruppen, die nach '
        'einem sowjetischen Einmarsch im Untergrund kämpfen sollten. Was '
        'feststeht und worüber bis heute gestritten wird.',
    fullContent: '''
Nach dem Zweiten Weltkrieg rechneten westliche Staaten damit, dass die Sowjetunion Westeuropa überrollen könnte. Deshalb bauten Geheimdienste kleine Gruppen auf, die sich überrollen lassen sollten. Sie hätten dann hinter der Front gefunkt, sabotiert und Flüchtlinge geschleust. Man nennt sie „Stay-behind“, übersetzt „Zurückbleiben“. Der italienische Zweig hieß Gladio, nach dem Kurzschwert der Römer.

## Wie es bekannt wurde
Am 24. Oktober 1990 bestätigte der italienische Ministerpräsident Giulio Andreotti vor dem Parlament, dass es Gladio gab, mit Waffenlagern und mehreren Hundert zivilen Mitgliedern. Danach kamen ähnliche Gruppen in Belgien, Frankreich, Deutschland, den Niederlanden, der Schweiz und weiteren Ländern ans Licht. In Westdeutschland gehörte das Netz zum Bundesnachrichtendienst.

Das Europäische Parlament verurteilte diese Strukturen im November 1990 in einer Entschließung, weil sie ohne Kontrolle der Parlamente bestanden hatten. Eigene Untersuchungen führten nur Italien, Belgien und die Schweiz durch.

## Der Streit um die Anschläge
In Italien starben von 1969 bis in die 1980er Jahre viele Menschen durch Bomben, etwa 1969 an der Piazza Fontana in Mailand und 1980 im Bahnhof von Bologna. Für mehrere dieser Taten verurteilten Gerichte Rechtsextreme.

Einer von ihnen, Vincenzo Vinciguerra, gestand 1984 den Anschlag von Peteano aus dem Jahr 1972, bei dem drei Carabinieri starben. Er sagte, Teile des Staates hätten die Täter gedeckt, um das Land durch Angst zu lenken. Dafür hat sich der Ausdruck „Strategie der Spannung“ eingebürgert.

Dass einzelne Geheimdienstleute Spuren verwischten, stellten italienische Gerichte in mehreren Verfahren fest. Ob Gladio als Organisation an Anschlägen beteiligt war, ist dagegen umstritten. Der Historiker Daniele Ganser sieht deutliche Hinweise darauf. Andere Fachleute werfen ihm vor, aus Verbindungen einzelner Personen zu viel abzuleiten. Auch ein Handbuch der US-Armee, das oft als Beweis gilt, halten die USA für eine Fälschung des sowjetischen Geheimdienstes.

## Worauf du achten kannst
Wenn du etwas über Gladio liest, frag dich bei jedem Satz: Geht es um die geheimen Netze selbst? Sie sind von Regierungen bestätigt. Oder geht es um Terror im Auftrag der NATO? Dafür müsste ein eigenes Dokument oder ein eigenes Urteil genannt werden.
''',
    category: 'Geheimdienste',
    type: 'research',
    tags: ['Gladio', 'NATO', 'Italien', 'Stay-behind', 'Kalter Krieg'],
    createdAt: DateTime(2024, 1, 18),
  ),
  KnowledgeEntry(
    id: 'mat_005',
    world: 'materie',
    title: 'Wer bestimmt, was in der Zeitung steht?',
    description:
        'Edward Herman und Noam Chomsky beschrieben 1988 fünf Filter, durch '
        'die Nachrichten laufen. Ein Werkzeug, mit dem du Medien selbst prüfen '
        'kannst.',
    fullContent: '''
Muss jemand Journalisten Befehle geben, damit sie alle ähnlich berichten? Der Wirtschaftswissenschaftler Edward S. Herman und der Sprachforscher Noam Chomsky sagten: nein. In ihrem Buch „Manufacturing Consent“ von 1988 beschrieben sie, wie das ganz ohne Befehl und ohne Absprache entsteht.

## Die fünf Filter
- **Eigentum:** Große Medien gehören großen Unternehmen oder sehr reichen Familien. Das prägt, wer dort aufsteigt.
- **Werbung:** Wer von Anzeigen lebt, braucht ein Umfeld, das den Anzeigenkunden gefällt.
- **Quellen:** Behörden und Konzerne liefern täglich fertige Meldungen. Das ist billig und wirkt zuverlässig, also wird es oft übernommen.
- **Gegendruck:** Wer unbequem berichtet, muss mit Beschwerden, Klagen und Kampagnen rechnen.
- **Feindbild:** Ein gemeinsamer Gegner macht Fragen verdächtig. 1988 war das der Kommunismus. Später nannte Chomsky den Kampf gegen den Terror.

## Ein Beispiel aus dem Buch
Die Autoren verglichen, wie US-Zeitungen über Morde an Geistlichen schrieben. Über einen in Polen getöteten Priester gab es weit mehr und viel empörtere Artikel als über zahlreiche getötete Geistliche in Ländern Lateinamerikas, die mit den USA verbündet waren.

## Was dagegen gesagt wird
Kritiker wenden ein, das Modell mache Journalisten zu willenlosen Rädchen. Große Enthüllungen wie Watergate oder die Akten von Edward Snowden kamen gerade durch Zeitungen ans Licht. Herman und Chomsky antworteten, sie beschrieben eine Neigung des Systems und keine lückenlose Kontrolle. Heute kommt etwas hinzu, das es 1988 nicht gab: Netzwerke, deren Rechenregeln bestimmen, was du überhaupt siehst.

## So kannst du es selbst ausprobieren
Nimm eine Nachricht und suche drei Berichte darüber, möglichst aus verschiedenen Ländern. Notiere bei jedem: Wem gehört das Medium? Wer wird als Quelle genannt? Wer fehlt? Für Deutschland kannst du bei der Kommission zur Ermittlung der Konzentration im Medienbereich nachsehen, welchem Konzern ein Fernsehsender gehört.
''',
    category: 'Medien',
    type: 'article',
    tags: ['Medien', 'Chomsky', 'Propaganda', 'Nachrichten'],
    createdAt: DateTime(2024, 1, 19),
  ),
  KnowledgeEntry(
    id: 'mat_006',
    world: 'materie',
    title: 'Iran-Contra: Geheime Waffen und ein verschwiegener Krieg',
    description:
        'Mitarbeiter von Präsident Reagan verkauften heimlich Waffen an den '
        'Iran und finanzierten damit Rebellen in Nicaragua, obwohl der '
        'Kongress es verboten hatte.',
    fullContent: '''
In den 1980er Jahren führte die Regierung von Ronald Reagan zwei geheime Vorhaben, die sich überschnitten. Beide widersprachen dem, was sie öffentlich sagte.

## Der erste Teil: Waffen für den Iran
Im Libanon hielt die Hisbollah amerikanische Geiseln fest. Offiziell verhandelten die USA nicht mit Terroristen, und für den Iran galt ein Waffenembargo. Trotzdem lieferten sie ab 1985 heimlich Panzerabwehrraketen und Ersatzteile an den Iran, zuerst über Israel. Man hoffte, Teheran werde die Freilassung der Geiseln erreichen.

## Der zweite Teil: Geld für die Contras
In Nicaragua kämpften die sogenannten Contras gegen die linke Regierung der Sandinisten. Der Kongress hatte mit den Boland-Gesetzen verboten, sie weiter zu unterstützen. Oberstleutnant Oliver North vom Nationalen Sicherheitsrat leitete trotzdem einen Teil der Einnahmen aus den Waffenverkäufen an sie weiter.

## Das Ende
Im November 1986 berichtete die libanesische Zeitschrift Ash-Shiraa über die Lieferungen. North und seine Sekretärin vernichteten Unterlagen. Der Sonderermittler Lawrence Walsh arbeitete mehrere Jahre. Elf Menschen wurden verurteilt oder bekannten sich schuldig, einige Urteile wurden später aufgehoben. An Weihnachten 1992 begnadigte Präsident George Bush sechs Beteiligte, darunter den früheren Verteidigungsminister Caspar Weinberger. Walsh schrieb in seinem Bericht, hohe Regierungsmitglieder hätten gemeinsam versucht, die Wahrheit zurückzuhalten. Für eine Straftat Reagans fand er keinen ausreichenden Nachweis.

## Die Sache mit dem Kokain
Schon 1989 stellte ein Senatsausschuss unter John Kerry fest, dass Menschen aus dem Umfeld der Contras mit Drogen handelten und Behörden davon wussten. 1996 schrieb der Journalist Gary Webb, Geld aus Kokain, das in Los Angeles verkauft wurde, sei an die Contras geflossen. Große Zeitungen griffen ihn an, seine eigene Zeitung rückte von ihm ab. Ein interner Bericht der CIA räumte 1998 ein, dass der Dienst mit Leuten weitergearbeitet hatte, gegen die es Vorwürfe wegen Drogenhandels gab. Für die Behauptung, die CIA habe Kokain gezielt in schwarze Stadtviertel gebracht, fand er keinen Nachweis.

Webb starb 2004 an zwei Kopfschüssen. Das klingt verdächtig, und deshalb wird oft von Mord gesprochen. Der Gerichtsmediziner stellte einen Selbstmord fest, und auch seine frühere Frau ging davon aus. Er hatte über lange Zeit an Depressionen gelitten.
''',
    category: 'Krieg und Politik',
    type: 'research',
    tags: ['Iran-Contra', 'Reagan', 'Oliver North', 'CIA', 'Nicaragua'],
    createdAt: DateTime(2024, 1, 20),
  ),
  KnowledgeEntry(
    id: 'mat_007',
    world: 'materie',
    title: 'Nikola Tesla: Was er erfand und was man ihm andichtet',
    description:
        'Wechselstrom, Funk, ein Turm für drahtlose Energie und beschlagnahmte '
        'Papiere. Teslas Leben ist spannend genug, auch ohne erfundene Zitate.',
    fullContent: '''
Nikola Tesla wurde 1856 im heutigen Kroatien geboren und kam 1884 nach New York. Für seinen Motor, der mit Wechselstrom läuft, bekam er 1888 Patente. Der Unternehmer George Westinghouse kaufte die Rechte. Zusammen setzten sie ein System durch, das im Grunde bis heute in deiner Steckdose steckt.

## Der Streit mit Edison
Thomas Edison verdiente mit Gleichstrom und warnte vor dem Wechselstrom. In dieser Zeit entstand auch der elektrische Stuhl. Oft heißt es, Edison habe ihn erfunden. Das stimmt nicht. Die Idee stammt von dem Zahnarzt Alfred Southwick, gebaut hat ihn vor allem Harold Brown. Edison unterstützte Brown allerdings, weil der Stuhl mit Wechselstrom lief und die Technik seines Gegners gefährlich aussehen ließ.

## Der Turm von Wardenclyffe
1901 begann Tesla auf Long Island einen hohen Turm zu bauen. Er sollte Nachrichten und später auch Energie ohne Kabel um die Erde schicken. Der Bankier J. P. Morgan sagte 150.000 Dollar zu. Als Tesla die Pläne vergrößerte und mehr Geld brauchte, lehnte Morgan ab. Inzwischen hatte Marconi mit einfacheren Mitteln über den Atlantik gefunkt. 1917 wurde der Turm abgerissen, um Schulden zu begleichen.

Vielleicht kennst du den Satz, Morgan habe gefragt, wo man denn den Stromzähler anbringen solle. Für dieses Zitat gibt es keine zeitgenössische Quelle. Erhalten sind Briefe, in denen es um Geld geht. Nach heutigem Wissen hätte der Turm die Erde auch nicht mit Strom versorgen können, weil sich die Energie auf dem Weg zu stark verteilt.

## Die Papiere nach seinem Tod
Tesla starb am 7. Januar 1943 mit 86 Jahren allein in einem Hotelzimmer in New York. Die Behörde für feindliches Eigentum ließ seine Sachen beschlagnahmen, obwohl er längst US-Bürger war. Der Physiker John G. Trump prüfte sie und schrieb, es handle sich überwiegend um Überlegungen und Werbung, nicht um fertige neue Verfahren. Später kam der Nachlass nach Belgrad, wo er bis heute im Museum liegt. Die Akte des FBI dazu kannst du selbst lesen. Sie ist an manchen Stellen geschwärzt, und genau das hält die Vermutung am Leben, dass etwas fehlt.

## Und die freie Energie?
Tesla suchte nach Energie aus der Umgebung, etwa aus Sonnenlicht und Wasserkraft. In seinem Patent von 1901 beschreibt er eine Platte, die durch Strahlung elektrisch geladen wird. Das ist kein Gerät, das aus nichts Strom macht, sondern ein früher Verwandter der Fotozelle.
''',
    category: 'Technik',
    type: 'research',
    tags: ['Tesla', 'Wechselstrom', 'Wardenclyffe', 'Energie', 'Patente'],
    createdAt: DateTime(2024, 1, 21),
  ),
  KnowledgeEntry(
    id: 'mat_008',
    world: 'materie',
    title: 'Milton William Cooper und sein Buch „Behold a Pale Horse“',
    description:
        'Kaum ein Buch hat die Szene der Geheimnissucher in den USA so '
        'geprägt. Warum du es nur mit Vorsicht lesen solltest.',
    fullContent: '''
Milton William Cooper wurde 1943 in Kalifornien geboren. Er diente in der US-Marine, auch in Vietnam. Ende der 1980er Jahre trat er mit der Behauptung auf, er habe dort geheime Unterlagen über Außerirdische gesehen. Nachgewiesen ist nur sein einfacher Dienst, nicht ein Zugang zu solchen Papieren.

## Das Buch
1991 erschien „Behold a Pale Horse“, auf Deutsch etwa „Siehe, ein fahles Pferd“. Der Titel stammt aus der Offenbarung des Johannes. Das Buch ist eine Mischung aus eigenen Erinnerungen, Gesetzestexten, Zeitungsausschnitten und angeblichen Geheimpapieren. Es handelt von UFOs, vom Mord an Kennedy, von Notstandsgesetzen und von einer verborgenen Weltregierung. Cooper hatte auch eine Radiosendung mit vielen Hörern. In den USA ist das Buch bis heute bekannt, auch in Gefängnissen und in der Musik des Hip-Hop.

## Was man unbedingt wissen muss
Cooper druckte in seinem Buch die „Protokolle der Weisen von Zion“ ab. Das ist eine judenfeindliche Fälschung. Sie tauchte 1903 in Russland auf und ist zu großen Teilen aus einem französischen Text abgeschrieben, in dem von Juden gar nicht die Rede ist. Schon 1921 wies die Londoner Times das nach. Die Nationalsozialisten benutzten die Schrift zur Hetze, die am Ende in den Mord an Millionen Menschen führte.

Cooper schrieb dazu, man solle statt Juden „Illuminati“ lesen. Das macht eine Fälschung nicht wahr. Spätere Ausgaben des Verlags kamen ohne diesen Teil aus.

## Was sonst nicht stimmt
Eine Seite des Buches beschreibt, der Fahrer habe John F. Kennedy erschossen. Auf dem Film von Abraham Zapruder ist das nicht zu sehen. Auch die angeblichen Geheimpapiere konnte niemand einer Behörde zuordnen. Einen Teil seiner Geschichten über Außerirdische nahm Cooper später selbst zurück und sagte, man habe ihn getäuscht.

## Sein Ende
Cooper zahlte keine Steuern und verschanzte sich in seinem Haus in Arizona. Am 5. November 2001 wollten Polizisten ihn festnehmen, weil er einen Nachbarn bedroht hatte. Er schoss einem Beamten in den Kopf und wurde selbst erschossen. Seine Anhänger sehen darin einen Mord an einem Unbequemen.

Wer das Buch liest, liest ein Zeugnis seiner Zeit. Als Nachschlagewerk taugt es nicht. Es zeigt gut, wie echte Dokumente und Erfundenes nebeneinander stehen können, bis man beides kaum noch trennt.
''',
    category: 'Menschen und Bücher',
    type: 'article',
    tags: ['William Cooper', 'Bücher', 'Radio', 'USA', 'Quellenkritik'],
    createdAt: DateTime(2024, 1, 22),
  ),
  KnowledgeEntry(
    id: 'mat_009',
    world: 'energie',
    title: 'Das Kybalion: Sieben hermetische Prinzipien',
    description:
        'Das Büchlein von 1908 nennt sich uraltes Wissen aus Ägypten. Wer es '
        'wirklich schrieb und was die sieben Prinzipien dir heute sagen können.',
    fullContent: '''
1908 erschien in Chicago ein schmales Buch mit dem Titel „The Kybalion“. Als Verfasser standen darauf „Drei Eingeweihte“. Das Buch sagt, es gebe die Lehre des Hermes Trismegistos aus dem alten Ägypten und Griechenland weiter.

## Wer es schrieb
Die Forschung geht davon aus, dass William Walker Atkinson dahintersteckt, ein amerikanischer Anwalt und Autor. Er veröffentlichte unter vielen Namen und gehörte zur Neugeist-Bewegung, die lehrte, dass Gedanken das Leben formen. Vieles im Kybalion klingt deshalb nach 1900 und weniger nach Ägypten. Echte hermetische Schriften gibt es auch. Sie heißen „Corpus Hermeticum“ und stammen aus den ersten Jahrhunderten nach Christus.

## Die sieben Prinzipien
- **Geistigkeit:** Das All ist Geist.
- **Entsprechung:** Wie oben, so unten. Der Gedanke ist alt, er steht ähnlich in der Smaragdtafel.
- **Schwingung:** Nichts ruht, alles bewegt sich.
- **Polarität:** Gegensätze sind zwei Enden derselben Sache, wie heiß und kalt.
- **Rhythmus:** Alles steigt und fällt, wie Ebbe und Flut.
- **Ursache und Wirkung:** Zufall ist ein Name für eine Ursache, die man nicht kennt.
- **Geschlecht:** In allem wirken eine gebende und eine empfangende Kraft.

## Was du damit anfangen kannst
Du musst die Prinzipien nicht für Naturgesetze halten, um sie zu nutzen. Nimm das Prinzip der Polarität: Wenn du dich ängstlich fühlst, denke dir die Linie von Angst zu Mut. Wo stehst du gerade? Was wäre ein kleiner Schritt weiter? Oder den Rhythmus: Nach einer schweren Woche daran zu denken, dass auch das wieder kippt, kann ruhiger machen.

Vorsicht ist dort gut, wo jemand die Sätze mit moderner Physik beweisen will. Dass in einem Atom alles in Bewegung ist, sagt nichts darüber, ob deine Gedanken Ereignisse anziehen.

Den englischen Volltext kannst du kostenlos lesen, weil das Urheberrecht abgelaufen ist. In unserer App findest du die hermetischen Gesetze auch als persönliche Auswertung.
''',
    category: 'consciousness',
    type: 'article',
    tags: ['Kybalion', 'Hermetik', 'Hermes Trismegistos', 'sieben Prinzipien'],
    createdAt: DateTime(2024, 1, 23),
  ),
  KnowledgeEntry(
    id: 'mat_010',
    world: 'energie',
    title: 'Kabbala: Der Lebensbaum und seine Geschichte',
    description:
        'Die Kabbala ist die mystische Überlieferung des Judentums. Woher sie '
        'kommt, was die zehn Sefirot bedeuten und was später daraus gemacht '
        'wurde.',
    fullContent: '''
Kabbala heißt auf Hebräisch „das Überlieferte“. Gemeint ist die mystische Seite des Judentums. Sie fragt, wie aus einem unendlichen Gott eine endliche Welt werden konnte und was der Mensch darin zu tun hat.

## Woher sie kommt
Die ersten Schriften, die man im engen Sinn Kabbala nennt, entstanden im 12. und 13. Jahrhundert in Südfrankreich und Spanien. Das wichtigste Buch ist der Zohar, auf Deutsch „der Glanz“. Er erschien Ende des 13. Jahrhunderts in Spanien durch Mosche de León. Die Überlieferung schreibt ihn dem Rabbi Schimon bar Jochai aus dem 2. Jahrhundert zu. Der Forscher Gershom Scholem kam zu dem Schluss, dass Mosche de León ihn im Wesentlichen selbst verfasst hat.

Im 16. Jahrhundert lehrte Isaak Luria in der Stadt Safed. Von ihm stammt ein starkes Bild: Gott zog sich zusammen, um Platz für die Welt zu schaffen. Die Gefäße, die sein Licht halten sollten, zerbrachen. Seitdem liegen überall Funken verstreut, und jede gute Tat hilft, sie wieder zu sammeln.

## Der Lebensbaum
Zehn Sefirot zeigen, wie das Göttliche in die Welt wirkt. Von oben nach unten heißen sie Krone, Weisheit, Einsicht, Güte, Strenge, Schönheit, Ausdauer, Pracht, Fundament und Königreich. 22 Wege verbinden sie, so viele wie das hebräische Alphabet Buchstaben hat. Rechts steht die gebende Seite, links die begrenzende, in der Mitte der Ausgleich.

## Was später dazukam
In der Renaissance begannen Christen wie Giovanni Pico della Mirandola, die Kabbala für ihren Glauben zu nutzen. Im 19. Jahrhundert verband der Orden der Goldenen Dämmerung den Lebensbaum mit Tarot, Planeten und Magie. Diese westliche Form wird auf Deutsch oft mit Q geschrieben. Mit dem Glauben jüdischer Gemeinden hat sie wenig zu tun. Es lohnt sich, beides auseinanderzuhalten und die Herkunft zu achten.

## Eine Übung dazu
Nimm das Paar Güte und Strenge. Denk an einen Menschen, mit dem es gerade schwierig ist. Gibst du zu viel oder ziehst du zu harte Grenzen? Was wäre die Mitte, also Schönheit? So benutzt, ist der Lebensbaum ein Spiegel, in dem du dich selbst besser siehst.
''',
    category: 'consciousness',
    type: 'research',
    tags: ['Kabbala', 'Lebensbaum', 'Sefirot', 'Zohar', 'Mystik'],
    createdAt: DateTime(2024, 1, 24),
  ),
  KnowledgeEntry(
    id: 'mat_011',
    world: 'materie',
    title: 'Die Spiegel-Affäre 1962: Als die Polizei in der Redaktion stand',
    description:
        'Ein Artikel über die Schwäche der Bundeswehr brachte Journalisten ins '
        'Gefängnis und am Ende einen Minister zu Fall.',
    fullContent: '''
Am 10. Oktober 1962 erschien im Spiegel der Artikel „Bedingt abwehrbereit“. Conrad Ahlers und Hans Schmelz beschrieben darin das NATO-Manöver Fallex 62. Ihr Ergebnis: Im Ernstfall könnte die Bundeswehr das Land kaum verteidigen. Das traf vor allem Verteidigungsminister Franz Josef Strauß, der stark auf Atomwaffen setzte.

## Die Nacht vom 26. Oktober
Die Bundesanwaltschaft sah Landesverrat. Am späten Abend des 26. Oktober besetzte die Polizei die Redaktion in Hamburg und das Büro in Bonn. Die Räume blieben wochenlang gesperrt. Der Herausgeber Rudolf Augstein stellte sich kurz darauf und saß 103 Tage in Untersuchungshaft. Conrad Ahlers wurde im Urlaub in Spanien verhaftet, das damals von dem Diktator Franco regiert wurde.

Bundeskanzler Konrad Adenauer sprach im Bundestag von einem „Abgrund von Landesverrat“. Auf den Straßen protestierten Studenten, Professoren und viele andere. Andere Hamburger Zeitungen gaben den Spiegel-Leuten Räume und Schreibmaschinen, damit das Heft weiter erscheinen konnte.

## Wie der Minister stürzte
Strauß sagte zuerst, er habe mit der Sache nichts zu tun. Dann musste er zugeben, dass er selbst für die Festnahme in Spanien gesorgt hatte. Innenminister Hermann Höcherl räumte ein, das sei „etwas außerhalb der Legalität“ gewesen. Am 19. November traten die fünf Minister der FDP zurück. Strauß verlor sein Amt, und Adenauer blieb nur noch bis 1963 Kanzler.

## Das Ergebnis vor Gericht
Der Bundesgerichtshof eröffnete gegen Augstein und Ahlers kein Hauptverfahren, weil die Beweise für einen Verrat von Staatsgeheimnissen nicht reichten. 1966 entschied das Bundesverfassungsgericht über die Beschwerde des Verlags. Vier Richter hielten die Durchsuchung für verfassungswidrig, vier nicht. Bei Gleichstand hatte der Spiegel formal verloren. Trotzdem wurde das Urteil wichtig, denn es beschreibt eine freie Presse als unverzichtbar für die Demokratie.

## Warum das heute noch zählt
Die Affäre zeigt beides: wie schnell ein Staat die Grenze überschreitet und dass Öffentlichkeit ihn zurückdrängen kann. Wer heute einen Fall prüft, in dem „Geheimnisverrat“ im Raum steht, kann dieselbe Frage stellen wie damals: Schadet die Veröffentlichung dem Land, oder ist sie nur der Regierung peinlich?
''',
    category: 'Medien',
    type: 'article',
    tags: [
      'Spiegel-Affäre',
      'Pressefreiheit',
      'Strauß',
      'Adenauer',
      'Deutschland',
    ],
    createdAt: DateTime(2026, 12, 13),
  ),
  KnowledgeEntry(
    id: 'mat_012',
    world: 'materie',
    title: 'Das Celler Loch 1978: Ein Anschlag vom Staat',
    description:
        'Eine Bombe riss ein Loch in eine Gefängnismauer, und alle hielten '
        'Terroristen für die Täter. Acht Jahre später kam heraus, dass es der '
        'Verfassungsschutz war.',
    fullContent: '''
Am 25. Juli 1978 explodierte an der Außenmauer des Gefängnisses in Celle ein Sprengsatz. Zurück blieb ein Loch von etwa 40 Zentimetern Durchmesser. Im Gebäude saß Sigurd Debus, der als Terrorist galt. Alles sah so aus, als wollten Gesinnungsfreunde ihn befreien.

## Was wirklich geschah
Die Sprengung hieß intern „Aktion Feuerzauber“. Geplant hatte sie der niedersächsische Verfassungsschutz, ausgeführt wurde sie mit Hilfe der Sondereinheit GSG 9. Eingeweiht waren die Landesregierung unter Ernst Albrecht und die Leitung des Gefängnisses. Andere Behörden, die Bundesregierung und die Polizei sollen vorher nichts gewusst haben.

Der Plan: Zwei angeworbene Straftäter sollten als vermeintliche Befreier das Vertrauen der Roten Armee Fraktion gewinnen. Damit die Geschichte glaubhaft wirkte, ließ der Verfassungsschutz Ausbruchswerkzeug in die Zelle von Debus schmuggeln. Er präparierte außerdem ein gestohlenes Auto mit Munition und gefälschten Pässen, einer davon mit dem Foto von Debus.

## Die Folgen für Debus
Debus wusste von all dem nichts. Seine Anträge auf leichtere Haft wurden mit Hinweis auf den Anschlag abgelehnt. 1981 beteiligte er sich in einem Hamburger Gefängnis an einem Hungerstreik, wurde zwangsernährt und starb.

## Wie es herauskam
1986 fanden Journalisten die Wahrheit heraus. Der Landtag in Hannover setzte einen Untersuchungsausschuss ein. Die Regierung verteidigte die Aktion als nötig, die Opposition sprach von Betrug an der Öffentlichkeit. Ein Informant in der Roten Armee Fraktion wurde mit der Sprengung nicht gewonnen.

## Was der Fall lehrt
Oft wird gefragt, ob ein demokratischer Staat überhaupt Anschläge vortäuscht. In Celle hat er es getan, und es ist durch einen Ausschuss des Parlaments untersucht. Verletzt wurde dabei niemand. Aus diesem einen Fall folgt nicht, dass es anderswo genauso war. Er ist aber ein guter Grund, nach Unterlagen zu fragen, bevor man eine Möglichkeit ausschließt.
''',
    category: 'Geheimdienste',
    type: 'article',
    tags: [
      'Celler Loch',
      'Verfassungsschutz',
      'RAF',
      'Falsche Flagge',
      'Deutschland',
    ],
    createdAt: DateTime(2026, 12, 13),
  ),
  KnowledgeEntry(
    id: 'mat_013',
    world: 'materie',
    title: 'Stasi und Gifte: Was die Akten zeigen',
    description:
        'Der Geheimdienst der DDR verletzte Menschen seelisch und in einzelnen '
        'Fällen auch körperlich. Was nachgewiesen ist und was offen blieb.',
    fullContent: '''
Das Ministerium für Staatssicherheit war Geheimpolizei und Geheimdienst der DDR zugleich. Die meisten Menschen wurden nicht mit Gift bekämpft, sondern mit stiller Zermürbung. Der eigene Fachausdruck dafür war „Zersetzung“.

## Zersetzung
Eine Richtlinie von 1976 beschreibt, wie man Gegner verunsichert, ohne sie zu verhaften. Mitarbeiter streuten Gerüchte, zerstörten Freundschaften, sorgten für Misserfolge im Beruf und drangen heimlich in Wohnungen ein. Oft verrückten sie dort nur Kleinigkeiten. Wer davon erzählte, galt schnell als verwirrt. Für viele war das schlimmer als eine offene Strafe, weil sich nichts beweisen ließ.

## Ein vergifteter Fluchthelfer
Wolfgang Welsch half vom Westen aus vielen Menschen bei der Flucht aus der DDR. Die Stasi setzte einen Mann auf ihn an, der sein Freund wurde. 1981 machten beide mit Welschs Familie Urlaub in Israel. Dort mischte der Agent Thallium in das Essen, ein Gift ohne Geruch und Geschmack. Welsch überlebte nur knapp nach Monaten voller Schmerzen. Ärzte erkannten die Ursache erst spät. Nach der Wende wurde der Täter vor Gericht gestellt und verurteilt.

Auch zu dem Pfarrer Rainer Eppelmann und dem Bürgerrechtler Ralf Hirsch fanden sich in den Akten Überlegungen, sie zu töten. Ausgeführt wurde das nicht.

## Die Frage nach der Strahlung
Drei bekannte Gegner der DDR, die zur gleichen Zeit in Haft gesessen hatten, starben zwischen 1997 und 1999 an Krebs: Rudolf Bahro, Gerulf Pannach und der Schriftsteller Jürgen Fuchs. Fuchs vermutete, man habe ihn im Gefängnis absichtlich bestrahlt.

Die Behörde für die Stasi-Unterlagen untersuchte das und legte 2000 einen Bericht vor. Die Stasi hatte tatsächlich radioaktive Stoffe benutzt, etwa um Geldscheine und Manuskripte zu markieren. Sie durchleuchtete auch Autos an der Grenze mit starken Strahlenquellen. Dabei ging sie leichtfertig mit der Gesundheit von Menschen um. Einen Nachweis, dass Häftlinge gezielt bestrahlt wurden, fand die Behörde in den erhaltenen Akten nicht. Weil Ende 1989 viel vernichtet wurde, ist das keine endgültige Antwort.

## Selbst nachsehen
Wenn du wissen willst, ob es über dich oder über verstorbene nahe Angehörige eine Akte gibt, kannst du beim Stasi-Unterlagen-Archiv kostenlos einen Antrag stellen. Das Archiv gehört heute zum Bundesarchiv.
''',
    category: 'Geheimdienste',
    type: 'article',
    tags: ['Stasi', 'DDR', 'Zersetzung', 'Gift', 'Strahlung', 'Deutschland'],
    createdAt: DateTime(2026, 12, 13),
  ),
];
