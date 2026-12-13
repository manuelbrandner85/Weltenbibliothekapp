import '../models/knowledge_extended_models.dart';

// Matter: files, people and institutions, second part.
// Pictures, sources and links: lib/data/wissen/artikel_beilagen_*.dart.
// The reading time follows from the length of the text.

final List<KnowledgeEntry> materieKnowledgeComplete = [
  KnowledgeEntry(
    id: 'mat_016',
    world: 'materie',
    title: 'Der Mord an John F. Kennedy',
    description:
        'Dallas, 22. November 1963. Zwei amtliche Untersuchungen kamen zu '
        'verschiedenen Ergebnissen. Was in beiden steht und was die '
        'freigegebenen Akten zeigen.',
    fullContent: '''
Am 22. November 1963 fuhr Präsident John F. Kennedy im offenen Wagen durch Dallas. Gegen halb eins fielen Schüsse. Kennedy wurde in Hals und Kopf getroffen und starb kurz darauf im Krankenhaus. Der Gouverneur von Texas, John Connally, überlebte schwer verletzt. Am selben Tag nahm die Polizei Lee Harvey Oswald fest. Zwei Tage später erschoss ihn der Nachtclubbesitzer Jack Ruby vor laufenden Kameras. Einen Prozess gab es deshalb nie.

## Der Warren-Bericht von 1964
Eine Kommission unter dem obersten Richter Earl Warren kam zu dem Schluss, dass Oswald allein handelte. Drei Schüsse seien aus dem sechsten Stock des Schulbuchlagers gekommen. Nach ihrer Darstellung durchschlug eine einzige Kugel erst Kennedys Hals und verletzte dann Connally. Diese Annahme ist der meistdiskutierte Punkt des Berichts.

## Der Ausschuss von 1979
Ein Ausschuss des Repräsentantenhauses prüfte den Fall noch einmal. Auch er sagte, Oswald habe die tödlichen Schüsse abgegeben. Er hielt aber eine Verschwörung für wahrscheinlich, vor allem wegen einer Tonaufnahme des Polizeifunks. Auf ihr meinten Fachleute vier Schüsse zu hören. 1982 kam die Nationale Akademie der Wissenschaften zu dem Ergebnis, dass die Geräusche wohl erst etwa eine Minute nach dem Attentat entstanden. Damit fiel die wichtigste Stütze weg.

## Was die Akten zeigen
Nach einem Gesetz von 1992 wurden Millionen Seiten freigegeben, ein weiterer großer Teil im März 2025. Deutlich wird darin vor allem, was die CIA der Kommission verschwieg. Sie hatte Oswald schon vor dem Mord beobachtet, etwa bei seinem Besuch in den Botschaften Kubas und der Sowjetunion in Mexiko-Stadt. Auch ihre Pläne, Fidel Castro töten zu lassen, erwähnte sie nicht. Ein Dokument, das einen anderen Schützen oder einen Auftraggeber nennt, ist bisher nicht bekannt.

## Die offenen Fragen
Der Film von Abraham Zapruder zeigt, wie Kennedys Kopf nach hinten kippt. Viele sehen darin einen Schuss von vorn. Ärzte erklären die Bewegung mit einer Reaktion der Muskeln und dem Druck im Kopf. Dazu kommen Fehler bei der Obduktion und Zeugen, die Schüsse vom Grashügel gehört haben wollen.

Wenn du dir selbst ein Bild machen willst, lies beide Berichte. Sie stehen vollständig im Netz. Achte darauf, welche Aussage auf einem Beweisstück beruht und welche auf einer Erinnerung Jahre später.
''',
    category: 'Geschichte',
    type: 'research',
    tags: ['Kennedy', 'Dallas', 'Oswald', 'Warren-Kommission', 'CIA'],
    createdAt: DateTime(2024, 1, 30),
  ),
  KnowledgeEntry(
    id: 'mat_017',
    world: 'materie',
    title: '11. September 2001: Der Einsturz von Gebäude 7',
    description:
        'Ein Hochhaus, das kein Flugzeug traf, stürzte am Nachmittag ein. Was '
        'die Behörde sagt, was Kritiker fragen und wie man beides prüft.',
    fullContent: '''
Am 11. September 2001 entführten 19 Männer des Netzwerks al-Qaida vier Flugzeuge. Fast 3.000 Menschen starben. Zwei Maschinen trafen die Türme des World Trade Centers, eine das Pentagon, die vierte stürzte in Pennsylvania ab. Um 17.20 Uhr fiel auch das Gebäude 7, ein Hochhaus mit 47 Stockwerken. Es war von keinem Flugzeug getroffen worden. Tote gab es dort nicht, denn es war längst geräumt.

## Die Erklärung der Behörde
Das Institut NIST untersuchte den Einsturz und legte 2008 seinen Bericht vor. Trümmer des Nordturms setzten mehrere Stockwerke in Brand. Die Wasserversorgung war ausgefallen, also brannte es stundenlang. Laut NIST dehnten sich Stahlträger durch die Hitze aus und schoben einen wichtigen Träger von seinem Auflager. Dann versagte eine Hauptstütze, die Säule 79, und das Innere stürzte nach und nach ein. Zuletzt fiel die Fassade.

## Der Streitpunkt freier Fall
Auf den Videos sieht der Einsturz sehr gleichmäßig aus. Der Physiklehrer David Chandler maß, dass das Gebäude eine Zeit lang ungebremst fiel. Im Entwurf des Berichts stand das nicht. Im Endbericht bestätigte NIST es: Für etwa 2,25 Sekunden, also acht Stockwerke, fiel die Nordseite im freien Fall. NIST erklärt das damit, dass die äußeren Stützen in dieser Phase schon geknickt waren und keinen Widerstand mehr leisteten.

Die Gruppe Architects & Engineers for 9/11 Truth hält das für unmöglich ohne Sprengung. Eine von ihr bezahlte Studie der Universität in Fairbanks kam 2020 zu dem Schluss, Feuer habe das Gebäude nicht zu Fall gebracht. NIST entgegnet, eine Sprengung hätte einen Knall erzeugt, der kilometerweit zu hören gewesen wäre. Eine solche Aufnahme gibt es nicht.

## Was an anderer Stelle schiefging
Die Kommission von 2004 beschrieb ein klares Versagen der Behörden: CIA und FBI teilten ihr Wissen über die Täter nicht, und Warnungen blieben liegen. Danach folgten Kriege, Folter in Geheimgefängnissen und weitreichende Überwachungsgesetze. Der Angriff auf den Irak 2003 wurde mit Waffen begründet, die es nicht gab.

Daran lässt sich sehen, warum das Misstrauen so groß ist. Dass eine Regierung nach einem Anschlag die Unwahrheit sagt, beweist aber noch nicht, dass sie den Anschlag verübt hat. Das sind zwei Fragen, und jede braucht ihre eigenen Belege.
''',
    category: 'Geschichte',
    type: 'research',
    tags: ['11. September', 'WTC 7', 'NIST', 'New York'],
    createdAt: DateTime(2024, 1, 31),
  ),
  KnowledgeEntry(
    id: 'mat_018',
    world: 'materie',
    title: 'Bohemian Grove: Das Sommerlager der Mächtigen',
    description:
        'Jeden Juli treffen sich einflussreiche Männer zwei Wochen lang in '
        'einem Wald in Kalifornien. Warum dort eine Eule aus Beton steht.',
    fullContent: '''
Nördlich von San Francisco liegt ein Privatwald mit uralten Mammutbäumen. Er gehört dem Bohemian Club, der 1872 von Journalisten, Künstlern und Musikern gegründet wurde. Bald kamen reiche Geschäftsleute dazu. Seit 1878 zelten die Mitglieder dort jeden Sommer. Frauen werden bis heute nicht als Vollmitglieder aufgenommen.

## Wer dort war
Viele Präsidenten aus der Republikanischen Partei waren Mitglieder oder Gäste, darunter Herbert Hoover, Richard Nixon und Ronald Reagan. 1950 lernten sich Dwight Eisenhower und Nixon dort beim Mittagessen kennen. Zwei Jahre später traten sie gemeinsam zur Wahl an. 1942 fand in einem Haus auf dem Gelände eine Besprechung für den Bau der Atombombe statt. Der Physiker Ernest Lawrence war Mitglied und hatte den Raum besorgt.

## Die Zeremonie vor der Eule
Am ersten Abend wird die „Verbrennung der Sorge“ aufgeführt. Männer in Kutten rudern über einen See und verbrennen vor einer etwa zwölf Meter hohen Eule eine Puppe, die für die Sorgen des Alltags steht. Musik und Feuerwerk gehören dazu. Das Stück gibt es seit dem 19. Jahrhundert. Eine Zeit lang lieh der Nachrichtensprecher Walter Cronkite der Eule seine Stimme.

Im Jahr 2000 schlich sich der Radiomoderator Alex Jones ein und filmte heimlich. Er deutete die Szene als Opferritual für den Gott Moloch. Auf seinen Bildern ist eine Puppe zu sehen. Schon 1981 hatten eine Zeitschrift und der Sender ABC von innen berichtet. Beide beschrieben ein Männerlager mit viel Alkohol, Theater und Vorträgen. Für Verbrechen auf dem Gelände gibt es keinen Beleg.

## Was trotzdem bemerkenswert ist
Das Motto des Clubs stammt aus Shakespeares „Sommernachtstraum“ und lautet übersetzt: „Webende Spinnen, kommt nicht her.“ Geschäfte sollen draußen bleiben. Der Soziologe William Domhoff hat das Lager untersucht. Er fand keine geheimen Beschlüsse, aber etwas anderes: Wer zwei Wochen gemeinsam zeltet, vertraut sich danach und ruft sich an.

Genau das ist die sachliche Kritik. Bei den Gesprächen am See sind keine Wähler dabei, keine Presse und kaum Frauen. Man braucht keinen Moloch, um das bedenklich zu finden.
''',
    category: 'Netzwerke',
    type: 'research',
    tags: [
      'Bohemian Grove',
      'Bohemian Club',
      'Kalifornien',
      'Netzwerke',
      'Rituale',
    ],
    createdAt: DateTime(2024, 2, 1),
  ),
  KnowledgeEntry(
    id: 'mat_019',
    world: 'materie',
    title: 'Operation Paperclip: Hitlers Fachleute für Amerika',
    description:
        'Nach 1945 holte das US-Militär rund 1.600 deutsche Fachleute ins '
        'Land. Bei manchen wurde die Vergangenheit in den Akten geschönt.',
    fullContent: '''
Als Deutschland im Frühjahr 1945 zusammenbrach, suchten die Siegermächte nach seinen Fachleuten. Das US-Militär wollte sie für sich gewinnen und zugleich verhindern, dass die Sowjetunion sie bekam. Die Aktion hieß zuerst Overcast und seit 1946 Paperclip, auf Deutsch Büroklammer. Mit einer Klammer wurden die Akten der Ausgewählten gekennzeichnet.

## Wer das Programm führte
Zuständig war eine Stelle des Militärs, die Joint Intelligence Objectives Agency. Oft wird die CIA genannt. Sie wurde aber erst 1947 gegründet. Bis 1959 kamen rund 1.600 Fachleute mit ihren Familien in die USA.

Präsident Truman hatte angeordnet, dass überzeugte Nationalsozialisten ausgeschlossen bleiben. Die Stelle umging das. Sie ließ belastende Berichte umschreiben, damit die Einreise genehmigt wurde. Das geht aus den eigenen Akten hervor, die heute im Nationalarchiv liegen.

## Drei Lebensläufe
- **Wernher von Braun** entwickelte die Rakete V2. Er war Mitglied der NSDAP und der SS. Gebaut wurde die Rakete im Lager Mittelbau-Dora von Häftlingen. Tausende starben dabei, mehr als durch den Einsatz der Waffe. 1960 wurde er Direktor des Marshall-Raumfahrtzentrums der NASA und leitete die Entwicklung der Saturn V, die Menschen zum Mond brachte. Chef der gesamten NASA war er nie.
- **Arthur Rudolph** leitete die Fertigung im Lager und später das Programm der Saturn V. Als das Justizministerium seine Rolle untersuchte, verließ er 1984 die USA und gab die Staatsbürgerschaft auf.
- **Hubertus Strughold** galt als Vater der Raumfahrtmedizin. Später wurde bekannt, dass er von Versuchen an Häftlingen in Dachau wusste. Auszeichnungen mit seinem Namen wurden abgeschafft.

## Auch andere Staaten machten mit
Die Sowjetunion brachte im Oktober 1946 in einer einzigen Nacht mehrere Tausend Deutsche in ihr Land, meist gegen ihren Willen. Auch Großbritannien und Frankreich holten Fachleute.

## Was daran bis heute beschäftigt
Niemand bestreitet, dass es Paperclip gab. Die Frage ist moralisch: Darf ein Staat Täter schützen, weil er ihr Wissen braucht? Für die Überlebenden von Mittelbau-Dora war die Antwort klar. Einige von ihnen sahen im Fernsehen, wie ihr früherer Vorgesetzter für die Mondlandung gefeiert wurde.
''',
    category: 'Geschichte',
    type: 'research',
    tags: [
      'Paperclip',
      'Wernher von Braun',
      'NASA',
      'Nationalsozialismus',
      'Raketen',
    ],
    createdAt: DateTime(2024, 2, 2),
  ),
  KnowledgeEntry(
    id: 'mat_020',
    world: 'materie',
    title: 'Tuskegee: 40 Jahre ohne Behandlung',
    description:
        'Eine US-Behörde beobachtete fast 400 schwarze Männer mit Syphilis und '
        'verschwieg ihnen die Krankheit. Als es Penicillin gab, bekamen sie es '
        'nicht.',
    fullContent: '''
1932 begann der staatliche Gesundheitsdienst der USA im Bezirk Macon in Alabama eine Beobachtung. 600 arme Landarbeiter nahmen teil, alle schwarz. 399 von ihnen hatten Syphilis in einem späten Stadium, 201 waren gesund und dienten zum Vergleich. Man wollte sehen, wie die Krankheit verläuft, wenn niemand eingreift.

## Was man den Männern sagte
Sie erfuhren nicht, dass sie Syphilis hatten. Man sprach von „schlechtem Blut“. Schmerzhafte Untersuchungen des Rückenmarks wurden als besondere kostenlose Behandlung angekündigt. Dafür gab es warme Mahlzeiten, Fahrten zur Klinik und Geld für die Beerdigung, wenn die Familie einer Obduktion zustimmte.

Ein verbreiteter Irrtum lautet, die Behörde habe die Männer angesteckt. Das stimmt nicht. Sie waren schon krank. Das Unrecht lag darin, dass man es ihnen verschwieg und sie nicht behandelte. Künstlich angesteckt hat derselbe Gesundheitsdienst aber Menschen in Guatemala, in den Jahren 1946 bis 1948. Darüber kannst du in unserer Akte lesen.

## Penicillin gab es längst
Seit Ende der 1940er Jahre war Penicillin die übliche und wirksame Behandlung. Die Männer bekamen es nicht. Die Behörde sorgte sogar dafür, dass sie bei der Musterung im Krieg nicht behandelt wurden. 28 starben an Syphilis und etwa 100 an ihren Folgen. 40 Ehefrauen steckten sich an, 19 Kinder kamen mit der Krankheit zur Welt.

## Wie es endete
Der Mitarbeiter Peter Buxtun beschwerte sich seit 1966 intern, ohne Erfolg. 1972 gab er die Unterlagen an die Presse. Am 25. Juli erschien der erste Artikel, kurz danach wurde die Studie gestoppt. Nach einer Klage zahlte der Staat zehn Millionen Dollar und versprach medizinische Versorgung auf Lebenszeit. 1997 entschuldigte sich Präsident Bill Clinton im Weißen Haus bei den letzten Überlebenden.

## Was sich dadurch änderte
Seit 1974 regelt ein Gesetz in den USA die Forschung an Menschen. Wer an einer Studie teilnimmt, muss aufgeklärt werden und freiwillig zustimmen. Eine Ethikkommission muss vorher prüfen. In vielen schwarzen Familien wirkt der Vertrauensbruch bis heute nach. Wer verstehen will, warum Menschen Gesundheitsbehörden misstrauen, findet hier einen sehr guten Grund.
''',
    category: 'Medizin',
    type: 'research',
    tags: [
      'Tuskegee',
      'Syphilis',
      'Menschenversuche',
      'Rassismus',
      'Medizinethik',
    ],
    createdAt: DateTime(2024, 2, 3),
  ),
  KnowledgeEntry(
    id: 'mat_021',
    world: 'materie',
    title: 'HAARP: Was die Antennen in Alaska tun',
    description:
        '180 Antennen senden Radiowellen in die obere Atmosphäre. Kann man '
        'damit das Wetter steuern? Was die Anlage leistet und woher der '
        'Verdacht kommt.',
    fullContent: '''
Bei Gakona in Alaska stehen 180 Antennen auf einem Feld von rund 14 Hektar. Sie gehören zum High-frequency Active Auroral Research Program, kurz HAARP. Geplant und bezahlt wurde es von Luftwaffe, Marine und der Forschungsbehörde DARPA. Seit August 2015 betreibt die Universität von Alaska die Anlage. An Tagen der offenen Tür kannst du sie besichtigen.

## Wie es funktioniert
Die Antennen senden Kurzwellen mit bis zu 3,6 Megawatt nach oben. In der Ionosphäre, ab etwa 80 Kilometern Höhe, regen sie einen kleinen Bereich an. Dort ist die Luft so dünn, dass sie elektrisch geladen ist. Diese Schicht wirft Funkwellen zurück. Das Militär wollte verstehen, wie man Funk mit U-Booten verbessert und Satelliten schützt. Schaltet man den Sender ab, verschwindet die Wirkung meist in Sekunden bis Minuten.

Solche Anlagen gibt es auch anderswo, zum Beispiel bei Tromsø in Norwegen.

## Und das Wetter?
Wetter entsteht in den untersten zehn bis fünfzehn Kilometern. Die Universität erklärt, dass die Wellen von HAARP dort nicht aufgenommen werden. Dazu kommt ein Vergleich: Ein gewöhnliches Gewitter setzt viel mehr Energie um, als die Anlage abstrahlen kann. Auch Erdbeben lassen sich so nicht auslösen, denn die Radiowellen gehen nicht kilometertief in den Boden.

## Woher der Verdacht kommt
Er hat Gründe. Der Physiker Bernard Eastlund meldete in den 1980er Jahren Patente an, in denen er von viel stärkeren Sendern und auch von Wetterbeeinflussung sprach. Gebaut wurden sie nie. 1995 erschien das Buch „Angels Don't Play This HAARP“ von Nick Begich und Jeane Manning. 1999 verlangte ein Ausschuss des Europäischen Parlaments mehr Auskunft über mögliche Risiken. Und das Militär gab lange nur knappe Antworten.

Dazu kommt, dass Staaten wirklich versucht haben, das Wetter als Waffe zu benutzen. Von 1967 bis 1972 ließ die US-Luftwaffe über Vietnam Wolken impfen, um Wege durch Regen aufzuweichen. Das hieß Operation Popeye. Seit 1978 verbietet ein internationales Abkommen solche Einsätze.

## Achte auf die Größenordnung
Wenn jemand einen Sturm mit HAARP erklärt, frag nach zwei Dingen: War die Anlage zu dieser Zeit überhaupt in Betrieb? Ihre Messkampagnen werden angekündigt. Und wie soll die Energie von dort an den Ort des Sturms gekommen sein?
''',
    category: 'Technik',
    type: 'research',
    tags: ['HAARP', 'Ionosphäre', 'Wetter', 'Alaska', 'Radiowellen'],
    createdAt: DateTime(2024, 2, 4),
  ),
  KnowledgeEntry(
    id: 'mat_022',
    world: 'materie',
    title: 'Area 51 und die Geschichte von Bob Lazar',
    description:
        'Auf einem Salzsee in Nevada testeten die USA ihre geheimsten '
        'Flugzeuge. Ein Mann sagt, er habe dort an Raumschiffen gearbeitet.',
    fullContent: '''
Am trockenen Salzsee Groom Lake in Nevada liegt ein Testgelände der US-Luftwaffe. Jahrzehntelang bestritt die Regierung, dass es dort etwas Besonderes gibt. 2013 gab die CIA nach einer Anfrage des National Security Archive eine Chronik frei. Darin stehen der Name Area 51 und eine Karte.

## Was dort geflogen wurde
1955 suchte man einen abgelegenen Platz für das Spionageflugzeug U-2. Es flog über 18 Kilometer hoch, doppelt so hoch wie Verkehrsflugzeuge damals. Piloten und Fluglotsen sahen plötzlich glänzende Punkte, wo nichts sein durfte. Laut der CIA-Chronik ging ein großer Teil der UFO-Meldungen dieser Zeit auf solche Flüge zurück. Sagen durfte man es den Leuten nicht. Später folgten die A-12 und das Tarnkappenflugzeug F-117.

## Was Bob Lazar erzählt
1989 trat in einem Fernsehsender in Las Vegas ein Mann auf, zuerst ohne Gesicht und unter falschem Namen. Bob Lazar sagte, er habe südlich von Area 51 an einem Ort namens S-4 gearbeitet. Dort stünden neun Flugkörper, die nicht von der Erde stammen. Ihr Antrieb benutze das Element 115, um die Schwerkraft zu verändern.

## Was sich nachprüfen lässt
- Lazar nennt Abschlüsse am MIT und am Caltech. Beide Hochschulen haben keine Unterlagen über ihn. Er sagt, man habe sie gelöscht.
- Im Labor von Los Alamos hat er nachweislich gearbeitet. Sein Name steht in einem Telefonbuch, mit dem Kürzel einer Fremdfirma. Als was, ist strittig.
- Das Element 115 wurde 2003 in Russland hergestellt und heißt heute Moscovium. Das klingt nach einer Bestätigung. Dass es ein solches Element geben müsste, wusste man aber schon vorher aus dem Periodensystem. Die hergestellten Atome zerfallen in weniger als einer Sekunde. Lazar spricht von einer stabilen Form, die bisher niemand gefunden hat.

## Wie man damit umgehen kann
Lazar erzählt seit Jahrzehnten fast dieselbe Geschichte und wirkt auf viele glaubwürdig. Ein Beweisstück hat er nicht vorgelegt. Geheim war in Area 51 sehr viel, und die Regierung hat darüber die Unwahrheit gesagt. Beides zusammen erklärt, warum der Ort die Fantasie nicht loslässt.
''',
    category: 'Technik',
    type: 'research',
    tags: ['Area 51', 'Bob Lazar', 'UFO', 'Element 115', 'U-2'],
    createdAt: DateTime(2024, 2, 5),
  ),
  KnowledgeEntry(
    id: 'mat_023',
    world: 'materie',
    title: 'Pearl Harbor: Wusste Roosevelt vom Angriff?',
    description:
        'Am 7. Dezember 1941 überfiel Japan die Flotte der USA auf Hawaii. '
        'Welche Warnungen es gab und warum Historiker dennoch von Versagen '
        'sprechen.',
    fullContent: '''
Am Morgen des 7. Dezember 1941 griffen 353 japanische Flugzeuge den Hafen Pearl Harbor an. Sie waren von sechs Flugzeugträgern gestartet. 2.403 Amerikaner starben. Von den acht Schlachtschiffen im Hafen wurden alle beschädigt und vier versenkt. Die meisten wurden später gehoben und repariert. Die „Arizona“ liegt bis heute auf dem Grund. Am Tag darauf erklärten die USA Japan den Krieg.

## Was für ein Vorwissen angeführt wird
Präsident Roosevelt wollte Großbritannien helfen, aber die meisten Amerikaner lehnten einen Kriegseintritt ab. Darauf stützt sich der Verdacht, er habe den Angriff kommen lassen. Genannt wird vor allem:

- **Das Papier von McCollum:** Der Marineoffizier Arthur McCollum listete im Oktober 1940 acht Schritte auf, um Japan unter Druck zu setzen. Er schrieb, wenn Japan dadurch zu einer offenen Kriegshandlung verleitet werde, umso besser. Das Papier ist echt. Ob Roosevelt es je las, ist nicht nachgewiesen.
- **Die entschlüsselten Nachrichten:** Die USA konnten den diplomatischen Code Japans lesen. Sie wussten Ende November, dass Krieg drohte.
- **Die fehlenden Flugzeugträger:** Zum Zeitpunkt des Angriffs lag keiner im Hafen.

## Was dagegen spricht
In den entschlüsselten Nachrichten stand kein Wort über Pearl Harbor. Man erwartete den Angriff in Südostasien oder auf den Philippinen. Den Code der japanischen Marine konnte man damals nur zu einem kleinen Teil lesen. Die Träger brachten gerade Flugzeuge zu den Inseln Wake und Midway, also Vorbereitung auf einen Krieg. Und für einen Grund zum Krieg hätte ein abgewehrter Angriff ebenso gereicht wie ein gelungener.

Am 27. November ging eine Kriegswarnung an die Befehlshaber auf Hawaii. Am Morgen des Angriffs sah eine Radarstation die Flugzeuge, doch der Offizier hielt sie für eigene. Ein Telegramm mit der letzten Warnung kam erst nach den Bomben an.

## Zwei Männer als Schuldige
Admiral Husband Kimmel und General Walter Short verloren ihre Posten. Kimmel kämpfte bis zu seinem Tod 1968 um seinen Ruf. Er war überzeugt, Washington habe ihm wichtige Nachrichten vorenthalten. 1999 empfahl der Senat, beide zu rehabilitieren. Ein Präsident ist dem bisher nicht gefolgt.

Wir haben diesen Artikel berichtigt. Früher standen hier ein Roosevelt-Zitat vom Vorabend und eine Aussage Kimmels, für die sich keine Quelle finden lässt.
''',
    category: 'Krieg und Politik',
    type: 'research',
    tags: [
      'Pearl Harbor',
      'Roosevelt',
      'Japan',
      'Zweiter Weltkrieg',
      'McCollum',
    ],
    createdAt: DateTime(2024, 2, 6),
  ),
  KnowledgeEntry(
    id: 'mat_024',
    world: 'materie',
    title: 'Fluorid im Trinkwasser',
    description:
        'In den USA wird es dem Wasser zugesetzt, in Deutschland nicht. Was es '
        'den Zähnen bringt, ab wann es schadet und was über Lager behauptet '
        'wird.',
    fullContent: '''
Fluorid ist ein Salz, das in kleinen Mengen in fast jedem Wasser vorkommt. Es macht den Zahnschmelz härter. 1945 begann die Stadt Grand Rapids in den USA, es dem Trinkwasser zuzusetzen. Heute trinkt dort die Mehrheit der Bevölkerung solches Wasser. In Deutschland wird es dem Leitungswasser nicht zugesetzt. Hier gibt es dafür Speisesalz mit Fluorid, das du kaufen kannst oder nicht.

## Was es bringt
Frühe Studien fanden eine starke Wirkung gegen Karies. Das Forschungsnetz Cochrane hat 2024 neu gerechnet. In neueren Studien seit 1975 ist der Nutzen viel kleiner, im Schnitt etwa ein Viertel eines Zahns pro Kind. Der wahrscheinliche Grund: Fast alle putzen inzwischen mit Zahnpasta, die Fluorid enthält.

## Ab wann es schadet
Zu viel Fluorid in der Kindheit macht weiße oder braune Flecken auf den Zähnen. Sehr hohe Mengen über viele Jahre schädigen die Knochen. Das kommt vor allem in Gegenden mit viel natürlichem Fluorid im Grundwasser vor, etwa in Teilen Indiens und Chinas.

Eine US-Behörde hat 2024 Studien zur Intelligenz ausgewertet. Ihr Ergebnis, mit mittlerer Sicherheit: Bei mehr als 1,5 Milligramm pro Liter geht eine höhere Belastung mit niedrigeren Werten in Intelligenztests bei Kindern einher. Für 0,7 Milligramm, die Menge im amerikanischen Trinkwasser, reichten die Daten für keine Aussage. Die Behörde schreibt auch, dass ein Zusammenhang noch keine Ursache beweist. Seitdem wird in den USA neu über die Regeln gestritten.

## Was über Lager erzählt wird
Oft liest man, die Nationalsozialisten hätten Häftlingen Fluorid ins Wasser gegeben, um sie gefügig zu machen. Dafür haben Historiker kein Dokument gefunden. Die Behauptung tauchte erst in den 1950er Jahren in Briefen amerikanischer Gegner der Fluoridierung auf. Auch eine beruhigende Wirkung von Fluorid ist nicht bekannt.

## Was du selbst tun kannst
Wie viel Fluorid in deinem Wasser ist, steht in der Analyse deines Wasserwerks, meist auf dessen Webseite. Auch auf Mineralwasser steht der Wert. Zahnpasta soll man ausspucken und nicht schlucken. Wenn du unsicher bist, besonders bei kleinen Kindern, frag in der Zahnarztpraxis oder beim Kinderarzt nach.
''',
    category: 'Medizin',
    type: 'research',
    tags: ['Fluorid', 'Trinkwasser', 'Zähne', 'Gesundheit'],
    createdAt: DateTime(2024, 2, 7),
  ),
  KnowledgeEntry(
    id: 'mat_025',
    world: 'materie',
    title: 'Streifen am Himmel: Kondensstreifen und Geoengineering',
    description:
        'Manche Streifen verschwinden sofort, andere werden zu Wolken. Warum '
        'das so ist, was Forscher am Himmel wirklich planen und was Militärs '
        'früher versprüht haben.',
    fullContent: '''
Seit Ende der 1990er Jahre fragen viele Menschen, warum manche Flugzeuge kurze Streifen ziehen und andere den Himmel überziehen. Daraus entstand der Verdacht, es würden heimlich Stoffe versprüht.

## Warum Streifen so verschieden sind
Beim Verbrennen von Kerosin entsteht Wasserdampf. In großer Höhe ist es oft kälter als minus 40 Grad, und der Dampf gefriert zu Eis. Ist die Luft trocken, lösen sich die Kristalle in Sekunden auf. Ist sie feucht, bleiben sie und wachsen. Dann kann ein Streifen mehrere Stunden halten und zu einer dünnen Wolkendecke werden. Das wurde schon in den 1940er Jahren an Bombern beobachtet und 1972 im Flug gemessen. Langes Bleiben ist also kein Zeichen für einen besonderen Stoff. Zwei Flugzeuge in verschiedener Höhe können gleichzeitig ganz verschiedene Streifen ziehen.

Klimaforscher nehmen diese Wolken ernst, weil sie die Erde zusätzlich erwärmen.

## Was Fachleute sagten
2016 fragte ein Team 77 Fachleute für Atmosphäre und Ablagerungen. 76 hatten keinen Hinweis auf ein geheimes Sprühprogramm gefunden. Eine Person berichtete von ungewöhnlich viel Barium in einer abgelegenen Gegend.

## Was es wirklich gibt
Forscher prüfen, ob Teilchen in der Stratosphäre die Erde kühlen könnten, so wie nach großen Vulkanausbrüchen. An der Harvard-Universität war dazu ein kleiner Versuch namens SCoPEx geplant. Er fand nie statt. Im März 2024 beendete die Universität das Vorhaben. Eine amerikanische Firma ließ trotzdem auf eigene Faust Ballons mit Schwefeldioxid steigen und löste damit Verbote aus. Ob solche Eingriffe klug wären, ist unter Forschern sehr umstritten.

Das Impfen von Wolken, damit es regnet oder weniger hagelt, gibt es in vielen Ländern, auch in Süddeutschland. Dabei fliegen kleine Maschinen unter oder in einzelne Gewitterwolken.

## Was früher heimlich geschah
1957 und 1958 versprühte die US-Armee über großen Teilen des Landes Zinkkadmiumsulfid, um die Ausbreitung von Kampfstoffen zu testen. Die Bevölkerung wurde nicht gefragt. Die Aktion hieß Operation LAC. Solche Vorgänge sind ein guter Grund, nachzufragen. Sie sagen aber nichts darüber aus, was der Streifen über deinem Haus enthält. Den Flug dazu kannst du mit einer App für Flugverkehr nachsehen und die Feuchte in der Höhe beim Wetterdienst.
''',
    category: 'Technik',
    type: 'research',
    tags: ['Chemtrails', 'Kondensstreifen', 'Geoengineering', 'Wetter'],
    createdAt: DateTime(2024, 2, 8),
  ),
  KnowledgeEntry(
    id: 'mat_026',
    world: 'materie',
    title: 'Die Bilderberg-Konferenz',
    description:
        'Einmal im Jahr reden etwa 130 Mächtige aus Europa und Nordamerika '
        'hinter verschlossenen Türen. Was bekannt ist und was man nicht '
        'erfährt.',
    fullContent: '''
Ende Mai 1954 trafen sich Politiker, Unternehmer und Professoren im Hotel de Bilderberg im niederländischen Oosterbeek. Eingeladen hatten Prinz Bernhard der Niederlande und der Pole Józef Retinger. Sie sorgten sich um das Verhältnis zwischen Westeuropa und den USA. Seitdem gibt es das Treffen fast jedes Jahr an einem anderen Ort.

## Wie es abläuft
Rund 130 Menschen kommen für drei Tage zusammen. Etwa zwei Drittel stammen aus Europa. Es sind Minister, Chefs von Konzernen und Banken, Militärs, Wissenschaftler und auch Journalisten. Es gilt die Chatham-House-Regel: Man darf benutzen, was man hört, aber nicht verraten, wer es gesagt hat. Nach eigenen Angaben werden keine Beschlüsse gefasst und keine Abstimmungen durchgeführt.

Inzwischen stehen Teilnehmerliste und Themen vor jedem Treffen auf der Webseite. Protokolle gibt es öffentlich nicht.

## Was daran kritisiert wird
Gewählte Politiker besprechen dort mit Vertretern großer Unternehmen wichtige Fragen, und die Wähler erfahren den Inhalt nicht. Viele Jahre schwiegen auch Medien, deren Chefs selbst eingeladen waren. Der frühere britische Minister Denis Healey, einer der Gründer, sagte später offen, man habe eine einzige Gemeinschaft in der Welt für eine gute Sache gehalten. Ein Beschluss zu einer Weltregierung ist das nicht. Es zeigt aber, dass dort Überzeugungen gepflegt werden.

Prinz Bernhard gab den Vorsitz 1976 ab, weil er vom Flugzeugbauer Lockheed Geld angenommen haben soll. Eine amtliche Untersuchung stützte den Vorwurf. Das Treffen fiel in jenem Jahr aus.

## Wird dort entschieden, wer regiert?
Bill Clinton war 1991 dort und wurde 1992 Präsident. Auch Angela Merkel und Emmanuel Macron waren vor ihrem Amt eingeladen. Man kann daraus schließen, dass Bilderberg Karrieren macht. Man kann auch sagen, dass die Veranstalter gezielt Menschen einladen, denen sie viel zutrauen. Beweisen lässt sich aus den Listen keines von beidem. Oft wird erzählt, Barack Obama und Hillary Clinton hätten sich 2008 heimlich auf der Konferenz geeinigt. Auf der Teilnehmerliste standen sie nicht, und einen Nachweis gibt es nicht.

Eine gute Prüffrage lautet: Welche Entscheidung ist nach einem Treffen gefallen, und wer hat sie wo getroffen? Damit kommst du weiter als mit der Suche nach einem geheimen Plan.
''',
    category: 'Netzwerke',
    type: 'research',
    tags: ['Bilderberg', 'Netzwerke', 'Politik', 'Wirtschaft', 'Transparenz'],
    createdAt: DateTime(2024, 2, 9),
  ),
  KnowledgeEntry(
    id: 'mat_027',
    world: 'materie',
    title: 'Der Council on Foreign Relations',
    description:
        'Ein privater Club in New York prägt seit 1921 die Außenpolitik der '
        'USA mit. Wie das geht, ohne dass er etwas zu beschließen hat.',
    fullContent: '''
Nach dem Ersten Weltkrieg lehnte der US-Senat den Beitritt zum Völkerbund ab. Einige Bankiers, Anwälte und Professoren, die bei den Friedensverhandlungen in Paris gewesen waren, fanden das falsch. Sie gründeten 1921 in New York den Council on Foreign Relations, auf Deutsch etwa „Rat für Außenbeziehungen“. Seit 1922 gibt er die Zeitschrift Foreign Affairs heraus.

## Was der Rat macht
Er hat mehrere Tausend Mitglieder. Man wird vorgeschlagen und gewählt. Es gibt Vorträge, Arbeitsgruppen und Berichte. Minister, Generäle, Firmenchefs, Professoren und Journalisten sitzen dort in einem Raum. Viele spätere Außenminister waren Mitglied, darunter Henry Kissinger und Madeleine Albright.

## Drei Beispiele für seinen Einfluss
- **1939 bis 1945:** Der Rat arbeitete für das Außenministerium vertrauliche Studien über die Ordnung nach dem Krieg aus. Bezahlt wurden sie von der Rockefeller-Stiftung. Auch viele Mitglieder wussten nichts davon.
- **1947:** In Foreign Affairs erschien ein Aufsatz, der nur mit „X“ unterzeichnet war. Der Diplomat George Kennan beschrieb darin, wie man die Sowjetunion eindämmen könne. Das wurde zur Leitlinie des Kalten Krieges.
- **1979:** David Rockefeller, langjähriger Vorsitzender des Rates, setzte sich dafür ein, den gestürzten Schah des Iran in die USA einreisen zu lassen. Kurz danach stürmten Studenten in Teheran die US-Botschaft.

## Wie man das einordnen kann
Manche nennen den Rat die heimliche Regierung der USA. Das passt nicht gut, denn Mitglieder streiten dort offen und stehen in verschiedenen Parteien. Der Historiker Laurence Shoup beschreibt es anders: Der Rat bestimme nicht, was beschlossen wird, aber er präge, welche Möglichkeiten überhaupt als vernünftig gelten. Wer außerhalb dieser Grenzen denkt, wird selten eingeladen.

Vieles kannst du selbst prüfen. Vorstand, Geldgeber und die meisten Berichte stehen auf der Webseite. Auch eine Mitgliederliste gibt es dort. Interessant wird es, wenn du beim Lesen einer Zeitung nachsiehst, welcher zitierte Fachmann dazugehört und ob das im Artikel erwähnt wird.
''',
    category: 'Netzwerke',
    type: 'research',
    tags: ['CFR', 'Außenpolitik', 'Rockefeller', 'Netzwerke', 'USA'],
    createdAt: DateTime(2024, 2, 10),
  ),
  KnowledgeEntry(
    id: 'mat_028',
    world: 'materie',
    title: 'Skull & Bones: Der Geheimbund von Yale',
    description:
        'Jedes Jahr nimmt ein Bund an der Universität Yale 15 Studenten auf. '
        'Drei US-Präsidenten gehörten dazu.',
    fullContent: '''
1832 gründete der Student William Huntington Russell an der Universität Yale einen Bund, dessen Zeichen Schädel und Knochen mit der Zahl 322 sind. Jedes Jahr kommen 15 neue Mitglieder dazu. Sie treffen sich in einem fensterlosen Steinbau auf dem Gelände, der „die Gruft“ genannt wird.

## Wer dabei war
Drei Präsidenten gehörten dem Bund an: William Howard Taft, George H. W. Bush und George W. Bush. 2004 standen sich bei der Wahl zwei Mitglieder gegenüber, George W. Bush und John Kerry. Beide wurden im Fernsehen gefragt. Bush antwortete, es sei so geheim, dass man nicht darüber sprechen könne.

Frauen durften erst nach einem langen Streit Anfang der 1990er Jahre beitreten. Ein Teil der alten Mitglieder hatte vor Gericht dagegen gekämpft.

## Schädel und Gerüchte
Dem Bund wird vorgeworfen, er habe den Schädel des Apachen Geronimo gestohlen. Nachfahren klagten 2009 auf Herausgabe. Das Gericht wies die Klage ab, ohne die Frage zu klären. Ein Brief von 1918, in dem ein Mitglied von dem Raub erzählt, ist erhalten. Ob der Schädel echt ist, weiß man nicht, denn Geronimo war an einer anderen Stelle begraben, als der Brief beschreibt.

## Was den Bund wirksam macht
Mitglieder erzählen einander bei der Aufnahme ihr Leben, auch Peinliches. Das schafft Nähe, die ein Berufsleben lang hält. Dazu kommen Empfehlungen und Geld. Einfluss entsteht so ganz ohne geheimen Plan. Ob 15 junge Leute im Jahr aus ohnehin reichen Familien durch den Bund mächtig werden oder weil sie es durch ihre Herkunft schon sind, lässt sich kaum trennen.

In der Akte im Bereich Vorhang findest du mehr zur Geschichte, zur Zahl 322 und zu den Bildern aus dem Inneren.
''',
    category: 'Netzwerke',
    type: 'research',
    tags: ['Skull and Bones', 'Yale', 'Bush', 'Kerry', 'Geheimbund'],
    createdAt: DateTime(2024, 2, 11),
  ),
  KnowledgeEntry(
    id: 'mat_029',
    world: 'materie',
    title: 'Der Golf von Tonkin: Ein Angriff, den es nicht gab',
    description:
        'Im August 1964 meldete die US-Marine einen zweiten Angriff vor '
        'Vietnam. Er diente als Grund für den Krieg und hat nach heutigem '
        'Wissen nicht stattgefunden.',
    fullContent: '''
Am 2. August 1964 griffen drei nordvietnamesische Schnellboote den amerikanischen Zerstörer „Maddox“ an. Dieses Gefecht ist unstrittig. Das Schiff sammelte vor der Küste Funksignale. Wenige Tage vorher hatten südvietnamesische Kommandos mit amerikanischer Hilfe Inseln in der Nähe beschossen. Das sagte die Regierung in Washington nicht dazu.

## Die Nacht des 4. August
Zwei Tage später meldeten die „Maddox“ und die „Turner Joy“ einen zweiten Angriff. Es war stockdunkel und stürmisch. Stundenlang feuerten die Schiffe auf Punkte in ihren Geräten. Schon kurz danach meldete Kapitän John Herrick Zweifel: Wetter und übereifrige Männer am Sonargerät könnten vieles erklären. Der Pilot James Stockdale, der darüber flog, schrieb später, er habe kein einziges feindliches Boot gesehen.

Präsident Lyndon Johnson wartete nicht. Noch am selben Abend sprach er im Fernsehen und ließ Nordvietnam bombardieren. Am 7. August gab ihm der Kongress mit nur zwei Gegenstimmen im Senat freie Hand für den Krieg.

## Was die NSA verschwieg
Robert Hanyok, ein Historiker des Geheimdienstes NSA, untersuchte die abgefangenen Funksprüche. Sein Ergebnis: Es gab keinen zweiten Angriff. Mitarbeiter hatten Meldungen falsch datiert und falsch übersetzt. Den größten Teil der widersprechenden Funksprüche legten sie den Verantwortlichen nicht vor. Hanyok vermutete weniger eine Anweisung von oben als den Versuch, eigene Fehler zu decken. Sein Aufsatz war geheim und wurde erst Ende 2005 freigegeben.

Verteidigungsminister Robert McNamara reiste 1995 nach Hanoi und fragte den damaligen General Giap. Giap antwortete, am 4. August sei nichts geschehen.

## Die Folgen
Am Ende des Krieges waren rund 58.000 Amerikaner und wohl mehr als zwei Millionen Vietnamesen tot. 1971 hob der Kongress den Beschluss auf. 1973 beschränkte er mit einem Gesetz, wie lange ein Präsident ohne Zustimmung Krieg führen darf.

Der Fall zeigt, wie ein Krieg auch ohne großen geheimen Plan auf einer falschen Meldung beruhen kann: Jemand irrt sich, andere wollen es glauben, und wer zweifelt, wird nicht gehört.
''',
    category: 'Krieg und Politik',
    type: 'research',
    tags: ['Vietnam', 'Tonkin', 'Johnson', 'NSA', 'Krieg'],
    createdAt: DateTime(2024, 2, 12),
  ),
  KnowledgeEntry(
    id: 'mat_030',
    world: 'materie',
    title: 'Der Angriff auf die USS Liberty',
    description:
        'Am 8. Juni 1967 griff Israel ein Schiff seines engsten Verbündeten '
        'an. 34 Amerikaner starben. Beide Staaten nennen es einen Irrtum, '
        'viele Überlebende nicht.',
    fullContent: '''
Während des Sechstagekriegs fuhr die „Liberty“ im Mittelmeer vor der Halbinsel Sinai. Sie war ein Schiff der US-Marine voller Antennen und hörte für den Geheimdienst NSA Funkverkehr ab. Am Nachmittag des 8. Juni 1967 griffen israelische Kampfflugzeuge sie an, danach Torpedoboote. 34 Männer starben, 171 wurden verletzt. Das Schiff schwamm nur noch mit Mühe.

## Die Erklärung Israels
Israel entschuldigte sich noch am selben Tag. Es habe Meldungen gegeben, die Küste werde von See beschossen. Das Schiff sei für schneller gehalten worden, als es war, und schließlich für den ägyptischen Frachter „El Quseir“. Mehrere israelische Untersuchungen sprachen von Fehlern ohne Absicht. Israel zahlte den Familien der Toten, den Verletzten und später für das Schiff zusammen rund 13 Millionen Dollar.

## Was die Überlebenden sagen
Viele Männer der Besatzung widersprechen bis heute. Es war klarer Tag, die Flagge wehte, und Aufklärungsflugzeuge hatten das Schiff vorher stundenlang umkreist. Sie berichten auch, ihnen sei verboten worden, über den Angriff zu reden. Der damalige US-Außenminister Dean Rusk schrieb in seinen Erinnerungen, er habe nie an einen Irrtum geglaubt.

Als Beweggrund wird manchmal genannt, Israel habe etwas verbergen wollen, zum Beispiel seinen Plan, die Golanhöhen anzugreifen. Dafür gibt es kein Dokument.

## Was die Funksprüche zeigen
2003 gab die NSA Aufnahmen frei, die ein amerikanisches Flugzeug nach dem Angriff gemacht hatte. Man hört israelische Hubschrauberpiloten, die Überlebende bergen sollen. Am Anfang ist von einem ägyptischen Schiff die Rede. Erst danach fällt auf, dass es amerikanisch sein könnte. Für die einen stützt das den Irrtum. Andere sagen, die entscheidenden Minuten des Angriffs selbst seien auf den Bändern nicht enthalten.

Mehrere amerikanische Untersuchungen fanden keinen Beweis für Absicht. Eine eigene große Untersuchung des Kongresses, wie sie viele Überlebende fordern, gab es nicht. Ihr Kapitän William McGonagle bekam die höchste Tapferkeitsmedaille der USA. Überreicht wurde sie ihm still auf einer Marinewerft und nicht, wie üblich, im Weißen Haus.
''',
    category: 'Krieg und Politik',
    type: 'research',
    tags: ['USS Liberty', 'Israel', 'USA', 'Sechstagekrieg', 'NSA'],
    createdAt: DateTime(2024, 2, 13),
  ),
  KnowledgeEntry(
    id: 'mat_031',
    world: 'materie',
    title: 'Der Anschlag von Oklahoma City',
    description:
        '1995 tötete eine Autobombe 168 Menschen. Zwei Täter wurden '
        'verurteilt. Ob sie weitere Helfer hatten, fragten sich auch Beamte '
        'und Abgeordnete.',
    fullContent: '''
Am 19. April 1995 um 9.02 Uhr explodierte vor einem Verwaltungsgebäude des Bundes in Oklahoma City ein gemieteter Lastwagen. 168 Menschen starben, darunter 19 Kinder. Im Haus gab es eine Kindertagesstätte. Es war bis zum 11. September 2001 der schwerste Anschlag auf dem Boden der USA.

## Die Täter
Neunzig Minuten später hielt ein Polizist einen Wagen ohne Nummernschild an. Am Steuer saß der frühere Soldat Timothy McVeigh. Er hasste die Regierung, vor allem wegen der Belagerung von Waco. Dort waren genau zwei Jahre vorher rund 80 Menschen ums Leben gekommen, als das FBI das Gelände einer religiösen Gruppe stürmte. McVeigh wurde 2001 hingerichtet. Sein Armeefreund Terry Nichols, der beim Bau der Bombe half, sitzt lebenslang in Haft. Ein dritter Mann, Michael Fortier, wusste davon und sagte gegen beide aus.

## Die offenen Fragen
- **Der zweite Mann:** Mitarbeiter der Autovermietung beschrieben einen Begleiter von McVeigh. Das FBI suchte ihn mit einer Zeichnung. Später erklärte es, der Zeuge habe ihn mit einem unbeteiligten Soldaten verwechselt, der am Tag danach dort war.
- **Elohim City:** McVeigh rief kurz vor der Tat in dieser Siedlung von Rechtsextremen an. Eine Informantin der Behörden hatte von dort über Anschlagspläne berichtet.
- **Zurückgehaltene Akten:** Wenige Tage vor der Hinrichtung räumte das FBI ein, dass es der Verteidigung Tausende Seiten nicht gegeben hatte.

Ein Abgeordneter des Repräsentantenhauses, Dana Rohrabacher, untersuchte diese Punkte. 2006 schrieb er, das FBI sei manchen Spuren nicht gründlich nachgegangen. Einen Beweis für weitere Täter fand auch er nicht.

## Was sich nicht halten ließ
Manche sagen, eine Düngerbombe könne so viel Schaden nicht anrichten, es müsse Sprengladungen im Haus gegeben haben. Die Meldungen über weitere Bomben an jenem Morgen erwiesen sich als Fehlalarm. Fachleute erklärten den Einsturz damit, dass die Explosion wenige tragende Säulen zerstörte und die Stockwerke darüber nachgaben.

Auf dem Gelände stehen heute 168 leere Stühle. Die kleinen stehen für die Kinder.
''',
    category: 'Geschichte',
    type: 'research',
    tags: ['Oklahoma City', 'McVeigh', 'FBI', 'Terror', 'USA'],
    createdAt: DateTime(2024, 2, 14),
  ),
  KnowledgeEntry(
    id: 'mat_032',
    world: 'materie',
    title: 'SV40: Das Affenvirus im Polio-Impfstoff',
    description:
        'Zwischen 1955 und 1963 enthielt ein Teil der Impfungen gegen '
        'Kinderlähmung ein unbekanntes Virus. Was man über die Folgen weiß.',
    fullContent: '''
In den 1950er Jahren lähmte und tötete Polio jedes Jahr Tausende Kinder. 1955 kam der erste Impfstoff. Die Viren dafür vermehrte man in Nierenzellen von Rhesusaffen. 1960 entdeckten die Forscher Ben Sweet und Maurice Hilleman in solchen Zellen ein bis dahin unbekanntes Virus. Es bekam den Namen SV40, weil es das vierzigste gefundene Affenvirus war.

## Was geschehen ist
Das Mittel, mit dem die Polioviren abgetötet wurden, machte SV40 nicht immer unschädlich. Von 1955 bis 1963 bekamen Millionen Menschen verunreinigten Impfstoff. Allein in den USA wurden etwa 98 Millionen geimpft. Wie viele davon tatsächlich das Virus abbekamen, weiß man nicht genau, Schätzungen reichen von 10 bis 30 Millionen. 1961 ordneten die Behörden Tests für neue Chargen an. Bereits ausgelieferte wurden nicht zurückgerufen. Die Öffentlichkeit erfuhr wenig.

## Macht SV40 krank?
Bei Hamstern löst das Virus Tumore aus. Das ist gut untersucht. In den 1990er Jahren meldeten Forscher, Spuren davon auch in menschlichen Tumoren gefunden zu haben, zum Beispiel im Brustfell. Andere Labore konnten das oft nicht bestätigen und vermuteten verunreinigte Proben.

Langzeitstudien verglichen Menschen, die den verunreinigten Impfstoff bekommen hatten, mit anderen. Eine Auswertung nach 35 Jahren fand bei ihnen insgesamt nicht mehr Todesfälle durch Krebs. Ihre Autoren rieten trotzdem, weiter hinzusehen. Die Nationalen Akademien der USA prüften 2002 alles zusammen. Ihr Ergebnis hat zwei Seiten: Im Labor spricht einiges dafür, dass SV40 unter bestimmten Umständen Krebs auslösen kann. Die Studien an Menschen reichen aber nicht aus, um einen Zusammenhang mit dem Impfstoff zu bejahen oder auszuschließen.

## Was danach anders wurde
Seit 1963 gilt der Impfstoff als frei von SV40. Heute benutzt man geprüfte Zelllinien. In Deutschland wird ein Impfstoff ohne lebende Viren gespritzt. Die Kinderlähmung ist in Europa fast verschwunden.

Der Fall zeigt zwei Dinge, die beide stimmen: Eine Impfung kann Millionen Menschen schützen, und bei ihrer Herstellung kann ein ernster Fehler passieren, über den man hätte offen sprechen müssen. Wenn du Fragen zu deinen eigenen Impfungen hast, sprich mit einer Ärztin oder einem Arzt. Dein Impfpass hilft dabei.
''',
    category: 'Medizin',
    type: 'research',
    tags: ['SV40', 'Impfung', 'Polio', 'Krebs', 'Medizingeschichte'],
    createdAt: DateTime(2024, 2, 15),
  ),
  KnowledgeEntry(
    id: 'mat_033',
    world: 'materie',
    title: 'Rockefeller, Flexner und die moderne Medizin',
    description:
        '1910 entschied ein Bericht, welche medizinischen Schulen in Amerika '
        'überleben. Er brachte bessere Ärzte hervor und verdrängte vieles '
        'andere.',
    fullContent: '''
Um 1900 konnte in den USA fast jeder eine Schule für Ärzte eröffnen. Viele waren reine Geschäfte. Studenten zahlten, hörten Vorträge und bekamen ein Diplom, oft ohne je einen Patienten untersucht zu haben.

## Der Bericht
Die Carnegie-Stiftung beauftragte den Pädagogen Abraham Flexner. Er war kein Arzt. Er besuchte alle 155 Schulen in den USA und Kanada und schrieb ohne Umschweife auf, was er sah: schmutzige Räume, leere Labore, keine Klinik. Er empfahl, die meisten zu schließen und die übrigen an Universitäten anzubinden. Als Vorbild diente ihm die Johns-Hopkins-Universität, die sich an deutschen Universitäten orientierte.

## Das Geld
Danach floss viel Geld in die Schulen, die den neuen Maßstab erfüllten. Der größte Teil kam aus einer Stiftung von John D. Rockefeller, für die Flexner später selbst arbeitete. Rockefeller war mit Erdöl reich geworden. Daraus wird manchmal abgeleitet, er habe die Naturheilkunde beseitigen wollen, um Arzneien aus Erdöl zu verkaufen. Ein Dokument dafür gibt es nicht. Rockefeller selbst vertraute bis ins hohe Alter der Homöopathie und ärgerte sich, dass seine Stiftung sie nicht förderte.

## Was verloren ging
Von den Schulen aus der Zeit vor dem Bericht war 1935 weniger als die Hälfte übrig. Schulen für Homöopathie, Pflanzenheilkunde und andere Richtungen verschwanden fast ganz oder änderten ihren Lehrplan. Fünf von sieben Schulen für schwarze Ärzte schlossen. Auch Frauen und Menschen ohne viel Geld hatten es danach schwerer. Flexners Bemerkungen über schwarze Ärzte waren herabsetzend. Einige Hochschulen haben sich davon inzwischen ausdrücklich distanziert.

## Beides gehört zum Bild
Patienten wurden danach von besser ausgebildeten Ärzten behandelt. Zugleich entstand eine Medizin, die lange nur gelten ließ, was ins Labor passte. Gespräch, Ernährung und Vorbeugung kamen zu kurz. Manches davon kehrt heute zurück, auch an Universitäten.

Der ganze Bericht ist im Netz lesbar. Schau dir das Kapitel über einen einzelnen Bundesstaat an. Dann siehst du, warum er damals so einschlug.
''',
    category: 'Medizin',
    type: 'research',
    tags: ['Flexner', 'Rockefeller', 'Carnegie', 'Medizin', 'Naturheilkunde'],
    createdAt: DateTime(2024, 2, 16),
  ),
  KnowledgeEntry(
    id: 'mat_034',
    world: 'materie',
    title: 'Royal Rife: Das Mikroskop und die Frequenzen',
    description:
        'Ein Erfinder aus San Diego glaubte, Krankheitserreger mit '
        'Schwingungen zerstören zu können. Was davon bleibt und warum '
        'Rife-Geräte gefährlich sein können.',
    fullContent: '''
Royal Raymond Rife lebte von 1888 bis 1971. In San Diego baute er in den 1920er und 1930er Jahren ungewöhnliche Lichtmikroskope. Er gab an, damit lebende Viren sehen zu können, bei 17.000-facher Vergrößerung und mehr. Zeitungen berichteten begeistert, und 1944 beschrieb auch ein Jahresbericht der Smithsonian Institution seine Geräte.

Ein Lichtmikroskop kann allerdings nichts scharf zeigen, was viel kleiner ist als die Wellenlänge des Lichts. Stärkere Vergrößerung macht das Bild dann nur größer und nicht genauer. Die meisten Viren liegen unter dieser Grenze. Einige Mikroskope von Rife sind erhalten. Seine Beobachtungen konnte damit niemand wiederholen.

## Der Strahlenapparat
Rife glaubte, jeder Krankheitserreger habe eine eigene Schwingung, bei der er zerbricht wie ein Glas bei einem bestimmten Ton. 1934 soll ein Versuch mit 16 schwer kranken Menschen stattgefunden haben, die alle geheilt worden seien. So steht es in Büchern über Rife. Eine Veröffentlichung mit Namen der Ärzte, Befunden und Verlauf gibt es nicht. Ohne sie lässt sich die Geschichte nicht prüfen.

Rife gab einer Verschwörung der Ärztekammer die Schuld, dass sein Gerät nicht anerkannt wurde. 1939 zerbrach seine Firma in einem Prozess unter den Partnern.

## Rife-Geräte heute
Seit den 1980er Jahren werden Frequenzgeräte unter seinem Namen verkauft, oft für viel Geld. Sie haben mit den Originalen meist nichts gemeinsam. Keine Gesundheitsbehörde hat sie zur Behandlung zugelassen. In den USA wurden mehrere Verkäufer wegen Betrugs verurteilt. Es gab Todesfälle, weil Kranke eine wirksame Behandlung abbrachen und auf das Gerät vertrauten.

Bitte nimm das ernst: Kein Frequenzgerät ersetzt eine ärztliche Behandlung, schon gar nicht bei Krebs oder Borreliose.

## Gibt es so etwas überhaupt?
Die Grundidee, mit Schwingungen zu heilen, ist nicht abwegig. Ultraschall zertrümmert Nierensteine. Bestimmte elektrische Wechselfelder sind bei einem Hirntumor als Zusatz zur Standardbehandlung zugelassen. Dahinter stehen Studien mit Hunderten Patienten. Genau das fehlt bei Rife.
''',
    category: 'Technik',
    type: 'research',
    tags: [
      'Royal Rife',
      'Frequenzen',
      'Mikroskop',
      'Krebs',
      'Medizingeschichte',
    ],
    createdAt: DateTime(2024, 2, 17),
  ),
  KnowledgeEntry(
    id: 'mat_035',
    world: 'materie',
    title: 'Stanley Meyer und das Auto, das mit Wasser fährt',
    description:
        'Ein Tüftler aus Ohio führte einen Buggy vor, der angeblich nur Wasser '
        'brauchte. Ein Gericht ließ die Anlage prüfen.',
    fullContent: '''
Stanley Meyer aus Grove City in Ohio zeigte in den 1980er Jahren einen Strandbuggy. Er sagte, damit könne man mit etwa 80 Litern Wasser quer durch die USA fahren. Seine „Wasserbrennstoffzelle“ spalte Wasser mit viel weniger Strom als üblich in Wasserstoff und Sauerstoff. Der Motor verbrenne das Gas, und heraus komme wieder Wasser.

## Das Problem mit der Energie
Wasser ist bereits verbrannter Wasserstoff. Um es zu trennen, musst du mindestens so viel Energie hineinstecken, wie beim Verbrennen wieder frei wird. In der Praxis brauchst du mehr, weil immer etwas als Wärme verloren geht. Ein Auto, das Wasser spaltet und aus demselben Gas fährt und lädt, müsste Energie aus dem Nichts schaffen. Bisher hat das kein Versuch gezeigt.

Wasserstoffautos gibt es wirklich. Bei ihnen kommt die Energie aber von außen. Der Wasserstoff wird vorher mit Strom oder aus Erdgas hergestellt und getankt.

## Das Urteil von 1996
Zwei Geldgeber verklagten Meyer. Das Gericht bestellte drei Fachleute, die seine Zelle untersuchten. Sie fanden eine gewöhnliche Elektrolyse ohne etwas Neues. Der Richter sprach von grobem und schwerem Betrug und verurteilte Meyer, 25.000 Dollar zurückzuzahlen. Das wird in vielen Videos über ihn weggelassen.

## Sein Tod
Am 20. März 1998 saß Meyer mit seinem Bruder und zwei Geschäftspartnern aus Belgien in einem Restaurant. Er griff sich an den Hals, lief hinaus und soll gesagt haben, man habe ihn vergiftet. Kurz darauf war er tot. Die Polizei untersuchte den Fall. Der Gerichtsmediziner stellte ein geplatztes Blutgefäß im Gehirn fest.

## Und die Patente?
Meyer besaß mehrere Patente, sie sind für jeden lesbar. Ein Patent bestätigt, dass etwas neu beschrieben wurde. Es bestätigt nicht, dass es so funktioniert. Seine Patente sind längst abgelaufen, jeder darf sie nachbauen. Viele haben es versucht. Ein Auto, das in einer unabhängigen Prüfung nur mit Wasser fährt, ist daraus nicht entstanden.
''',
    category: 'Technik',
    type: 'research',
    tags: ['Stanley Meyer', 'Wasserstoff', 'Wasserauto', 'Energie', 'Patente'],
    createdAt: DateTime(2024, 2, 18),
  ),
  KnowledgeEntry(
    id: 'mat_036',
    world: 'materie',
    title: 'Eugene Mallove und die kalte Fusion',
    description:
        'Er warf einer berühmten Universität geschönte Messwerte vor und '
        'stritt für eine verlachte Energiequelle. 2004 wurde er erschlagen. '
        'Der Fall ist aufgeklärt.',
    fullContent: '''
Am 23. März 1989 traten die Chemiker Martin Fleischmann und Stanley Pons in Utah vor die Presse. In einem Glas mit schwerem Wasser und einem Stück Palladium sei mehr Wärme entstanden, als man chemisch erklären könne. Sie sprachen von Kernfusion bei Raumtemperatur. Das wäre saubere Energie für die ganze Welt gewesen.

## Der Streit
In den folgenden Wochen versuchten Labore überall, das Ergebnis zu wiederholen. Die meisten fanden nichts. Vor allem fehlte die Strahlung, die bei einer Fusion entstehen müsste. Nach wenigen Monaten galt die Sache für die meisten Physiker als erledigt.

Eugene Mallove leitete damals die Pressestelle für Wissenschaft am MIT in Boston. Er verglich zwei Fassungen einer Messkurve aus dem eigenen Haus. In der früheren schien etwas Wärme zu entstehen, in der veröffentlichten nicht. Er sprach von Fälschung und kündigte 1991. Die Forscher erklärten die Änderung mit einer Korrektur der Messung. Eine Untersuchung im Haus sah keinen Betrug. Mallove schrieb das Buch „Fire from Ice“ und gründete die Zeitschrift Infinite Energy.

## Wie es um die Forschung steht
2004 ließ das US-Energieministerium die Arbeiten noch einmal prüfen. Die Gutachter waren sich bei der Frage nach der überschüssigen Wärme nicht einig. Die meisten hielten eine Kernreaktion nicht für nachgewiesen. Einzelne Gruppen forschen weiter, heute meist unter dem Namen LENR. Von 2015 bis 2019 bezahlte Google eine große Versuchsreihe. Sie fand keine kalte Fusion, lieferte aber nützliche Erkenntnisse über die Metalle.

## Der Tod von Mallove
Am 14. Mai 2004 wurde Mallove in Norwich in Connecticut vor seinem Elternhaus erschlagen. Weil der Fall lange ungelöst war, kam der Verdacht auf, man habe ihn wegen seiner Arbeit getötet.

Inzwischen ist er vor Gericht geklärt. Mallove hatte gerade die Mieter des Hauses hinausgesetzt und räumte auf. Deren Sohn Chad Schaffer kam dazu. Er bekannte sich 2012 schuldig und bekam 16 Jahre Haft. Sein Mittäter Mozelle Brown wurde 2014 wegen Mordes schuldig gesprochen und erhielt 58 Jahre. Mit der kalten Fusion hatte die Tat nach allem, was im Verfahren herauskam, nichts zu tun.
''',
    category: 'Technik',
    type: 'research',
    tags: ['Kalte Fusion', 'Mallove', 'MIT', 'Energie', 'Forschung'],
    createdAt: DateTime(2024, 2, 19),
  ),
  KnowledgeEntry(
    id: 'mat_037',
    world: 'materie',
    title: 'Das Federal Reserve System: Wem gehört die Notenbank?',
    description:
        'Ein geheimes Treffen auf einer Insel, private Banken als '
        'Anteilseigner und ein Zitat, das es nie gab. So funktioniert die '
        'Notenbank der USA.',
    fullContent: '''
1907 brachen in New York reihenweise Banken zusammen. Damals half kein Staat, sondern der Bankier J. P. Morgan. Danach wollte man eine Notenbank, die in einer Krise Geld bereitstellt.

## Das Treffen auf Jekyll Island
Im November 1910 fuhren der Senator Nelson Aldrich und einige Bankiers in einem privaten Eisenbahnwagen nach Süden. Sie gaben sich als Entenjäger aus und sprachen einander nur mit Vornamen an. Auf der Insel Jekyll Island vor Georgia schrieben sie einen Plan für eine Notenbank. Dabei waren unter anderen Paul Warburg und Frank Vanderlip. Erst in den 1930er Jahren wurde das Treffen von Beteiligten bestätigt. Heute schreibt die Notenbank selbst darüber.

Der Plan von Aldrich scheiterte im Kongress. Das Gesetz, das Präsident Wilson am 23. Dezember 1913 unterschrieb, übernahm viele technische Ideen, gab dem Staat aber mehr Einfluss.

## Wem sie gehört
Die Notenbank ist eine Mischung. In Washington sitzt ein Vorstand, eine Behörde des Staates. Seine Mitglieder schlägt der Präsident vor, und der Senat bestätigt sie. Daneben gibt es zwölf regionale Banken. Ihre Anteile halten private Banken, die dazu gesetzlich verpflichtet sind. Sie können die Anteile nicht verkaufen und bekommen eine begrenzte Ausschüttung von höchstens sechs Prozent. Den übrigen Gewinn erhält das Finanzministerium.

## Was an der Kritik dran ist
Banken wählen einen Teil der Leute, die über die regionalen Banken wachen. In der Krise von 2008 vergab die Notenbank riesige Kredite an große Banken, und erst ein Gesetz erzwang die Veröffentlichung der Empfänger. Der Kongress darf die Geldpolitik bis heute nur eingeschränkt prüfen. Das sind berechtigte Fragen an eine mächtige Einrichtung.

## Was nicht stimmt
Oft wird ein Satz verbreitet, in dem ein Rothschild sagt, es sei ihm egal, wer die Gesetze macht, solange er das Geld kontrolliert. Für dieses Zitat gibt es keine Quelle. Es taucht erst lange nach seinem Tod auf, meist in judenfeindlichen Schriften. Wir haben es hier entfernt. Auch die Aussage, die USA schuldeten der Notenbank 30 Billionen Dollar, ist falsch. Das war etwa die gesamte Staatsschuld. Der größte Teil davon liegt bei Anlegern, Rentenkassen und anderen Staaten, nur ein kleinerer bei der Notenbank.
''',
    category: 'Geld',
    type: 'research',
    tags: ['Federal Reserve', 'Geld', 'Jekyll Island', 'Banken', 'USA'],
    createdAt: DateTime(2024, 2, 20),
  ),
  KnowledgeEntry(
    id: 'mat_038',
    world: 'materie',
    title: 'Einheit 731: Japans geheime Menschenversuche',
    description:
        'In der besetzten Mandschurei tötete die japanische Armee Tausende für '
        'die Forschung an Seuchen. Die Täter bekamen Straffreiheit im Tausch '
        'gegen Daten.',
    fullContent: '''
In Pingfang bei der chinesischen Stadt Harbin stand ab Mitte der 1930er Jahre ein großer Gebäudekomplex. Nach außen hieß er Abteilung für Seuchenschutz und Wasserreinigung. Geleitet wurde er von dem Militärarzt Shiro Ishii. Mehrere Tausend Menschen arbeiteten dort.

## Was dort geschah
Gefangene wurden absichtlich mit Pest, Milzbrand, Cholera und anderen Krankheiten angesteckt. Man untersuchte Erfrierungen und die Wirkung von Waffen. Viele wurden bei lebendigem Leib aufgeschnitten. Die Täter nannten ihre Opfer „Maruta“, das bedeutet Holzstämme. Die meisten waren Chinesen, dazu kamen Russen, Koreaner und Mongolen, auch Frauen und Kinder. Allein in Pingfang starben mindestens 3.000 Menschen. Niemand hat das Lager überlebt.

Außerdem warf die Armee mit Pest verseuchte Flöhe über chinesischen Städten ab und vergiftete Brunnen. Schätzungen der Toten reichen von Zehntausenden bis zu mehreren Hunderttausend.

## Straffreiheit gegen Wissen
Als die Sowjetunion im August 1945 einmarschierte, ließ Ishii die letzten Gefangenen töten und die Gebäude sprengen. Die USA bekamen die Ergebnisse der Versuche und sicherten Ishii und anderen dafür zu, sie nicht anzuklagen. General MacArthur befürwortete das. Beim großen Prozess in Tokio kam das Thema so gut wie nicht zur Sprache.

Vor ein Gericht kamen nur zwölf Männer, die den Sowjets in die Hände gefallen waren. Im Dezember 1949 wurden sie in Chabarowsk zu Strafen zwischen zwei und 25 Jahren Arbeitslager verurteilt. Der Westen tat das Verfahren als Propaganda ab. Vieles davon hat sich später durch Akten und Geständnisse bestätigt. Andere Beteiligte machten in Japan Karriere als Professoren, Ärzte und Unternehmer.

## Wie es ans Licht kam
1981 machte der Schriftsteller Seiichi Morimura das Thema in Japan bekannt. 2002 bestätigte ein Gericht in Tokio, dass die Armee Biowaffen eingesetzt hatte. Eine Entschädigung lehnte es ab. 2018 gab das japanische Nationalarchiv eine Liste mit den Namen von mehr als 3.600 Angehörigen der Einheit heraus.

In Harbin steht heute ein Museum. Die Ruinen der Heizanlage sind erhalten. Wer Operation Paperclip kennt, erkennt das Muster: Wissen wurde höher bewertet als Gerechtigkeit.
''',
    category: 'Krieg und Politik',
    type: 'research',
    tags: [
      'Einheit 731',
      'Japan',
      'Biowaffen',
      'Menschenversuche',
      'Zweiter Weltkrieg',
    ],
    createdAt: DateTime(2024, 2, 22),
  ),
  KnowledgeEntry(
    id: 'mat_039',
    world: 'materie',
    title: 'Die Titanic, J. P. Morgan und die Versicherung',
    description:
        'Wurde das Schiff vertauscht? Sollten drei reiche Gegner der Notenbank '
        'sterben? Was sich an den bekanntesten Geschichten prüfen lässt.',
    fullContent: '''
In der Nacht zum 15. April 1912 sank die „Titanic“ auf ihrer ersten Fahrt nach einem Zusammenstoß mit einem Eisberg. Rund 1.500 Menschen starben. In den Rettungsbooten war nur für etwa die Hälfte der Menschen an Bord Platz, und viele Boote legten halb leer ab. Seitdem wird gefragt, ob es wirklich ein Unglück war.

## Die Geschichte von den drei Bankiers
Sie geht so: Der Bankier J. P. Morgan, dem die Reederei gehörte, habe das Schiff versenken lassen, um John Jacob Astor, Benjamin Guggenheim und Isidor Straus loszuwerden. Sie seien gegen die neue Notenbank gewesen.

Die drei waren an Bord und starben. Morgan hatte seine Reise kurzfristig abgesagt. Soweit stimmt es. Für den wichtigsten Teil fehlt aber der Nachweis: Von keinem der drei ist eine Aussage gegen die Notenbank bekannt. Straus soll sie nach manchen Berichten sogar unterstützt haben. Guggenheim hatte seine Karte erst gekauft, als Morgan schon abgesagt hatte. Die Geschichte taucht um das Jahr 2000 zum ersten Mal auf, fast 90 Jahre nach dem Untergang. Und ein Eisberg ist ein denkbar unzuverlässiges Werkzeug, um drei Menschen zu töten. Alle drei hätten auch in ein Boot steigen können.

## Wurde das Schiff vertauscht?
Der Autor Robin Gardiner behauptete 1998, in Wahrheit sei das Schwesterschiff „Olympic“ gesunken. Die war 1911 mit einem Kriegsschiff zusammengestoßen und beschädigt. Man habe sie als „Titanic“ ausgegeben, um die Versicherung zu kassieren.

Gegen den Tausch spricht viel. Die Schiffe unterschieden sich sichtbar: Auf der „Titanic“ war der vordere Teil des Promenadendecks verglast, auf der „Olympic“ blieb es offen. Als sich beide auf der Werft trafen, waren sie ganz verschieden weit gebaut. Und das Schiff war unter seinem Wert versichert. Die Reederei machte einen großen Verlust.

## Was wirklich ein Skandal war
Es gab mehrere Eiswarnungen, und das Schiff fuhr trotzdem fast mit voller Kraft. Die Regeln erlaubten zu wenige Boote. Von den Frauen und Kindern der ersten Klasse überlebten fast alle, in der dritten Klasse weniger als die Hälfte. Danach wurden Regeln eingeführt, die bis heute gelten: ein Bootsplatz für jeden Menschen an Bord, ein Funkraum, der Tag und Nacht besetzt ist, und eine Eiswache im Nordatlantik.
''',
    category: 'Geschichte',
    type: 'research',
    tags: ['Titanic', 'Morgan', 'Olympic', 'Federal Reserve', 'Schifffahrt'],
    createdAt: DateTime(2024, 2, 21),
  ),
  KnowledgeEntry(
    id: 'mat_040',
    world: 'materie',
    title: 'Project Sunshine: Die Suche nach Strahlung in Kinderknochen',
    description:
        'Um die Folgen der Atomtests zu messen, sammelten Forscher in den '
        '1950er Jahren Gewebe von Verstorbenen, oft ohne die Eltern zu fragen.',
    fullContent: '''
Anfang der 1950er Jahre zündeten die USA, die Sowjetunion und Großbritannien immer mehr Atombomben im Freien. Dabei entsteht Strontium 90. Der Körper hält diesen Stoff für Kalzium und baut ihn in die Knochen ein, vor allem bei Kindern, die wachsen.

1953 begann die amerikanische Atomenergiekommission Project Sunshine. Sie wollte wissen, wie viel davon schon in den Menschen steckte. Dafür brauchte man Knochen.

## Der Satz über den Leichenraub
Im Januar 1955 trafen sich die Verantwortlichen zu einer geheimen Besprechung. Der Chemiker Willard Libby, später Träger des Nobelpreises, klagte über den Mangel an Proben von jungen Menschen. Er sagte, wer sich auf Leichenraub verstehe, würde seinem Land einen wirklichen Dienst erweisen. Das Protokoll ist erhalten.

Am Ende kamen mehr als 1.500 Proben aus vielen Ländern zusammen, von Australien bis Europa. Etwa 500 wurden untersucht. Viele stammten von tot geborenen Kindern und Säuglingen. Krankenhäuser entnahmen die Knochen, ohne die Eltern zu fragen. Nach außen wurde eine harmlose Erklärung genannt, etwa Untersuchungen über natürliche Strahlung.

## Wie es herauskam
Präsident Clinton setzte 1994 einen Ausschuss ein, der geheime Strahlenversuche an Menschen untersuchte. Er fand auch das Protokoll von 1955. Er hielt fest, dass den Beteiligten die rechtliche Schwierigkeit bewusst war und sie trotzdem kaum darüber sprachen, ob man die Familien fragen müsse. 2001 berichteten britische Zeitungen über eine Mutter, deren tot geborener Tochter man die Beine abgenommen hatte. Ihr war damals verboten worden, das Kind noch einmal anzuziehen. Danach entschuldigten sich auch australische Behörden.

## Was die Messungen bewirkten
Die Ergebnisse waren wichtig. Sie zeigten, dass der radioaktive Niederschlag überall auf der Welt in die Knochen gelangte. Zusammen mit einer offenen Sammlung von Milchzähnen in St. Louis, bei der Familien freiwillig mitmachten, trug dieses Wissen dazu bei, dass 1963 Atomtests in der Luft verboten wurden.

Gerade der Vergleich ist aufschlussreich. In St. Louis gaben Zehntausende Kinder ihre Zähne gern her, weil man ihnen erklärte, wofür. Es wäre also auch anders gegangen.
''',
    category: 'Medizin',
    type: 'research',
    tags: ['Project Sunshine', 'Atomtests', 'Strontium', 'Medizinethik', 'USA'],
    createdAt: DateTime(2024, 2, 23),
  ),
  KnowledgeEntry(
    id: 'mat_041',
    world: 'materie',
    title: 'Operation Midnight Climax',
    description:
        'Die CIA richtete in San Francisco Wohnungen ein, in denen ahnungslose '
        'Männer LSD bekamen und durch einen Spiegel beobachtet wurden.',
    fullContent: '''
Mitte der 1950er Jahre mietete die CIA unter falschem Namen Wohnungen, zuerst in New York, dann in San Francisco. Das Vorhaben gehörte zum Programm MK-Ultra. Man wollte sehen, wie LSD auf Menschen wirkt, die nichts davon wissen.

## Wie es ablief
Die Leitung hatte George Hunter White, ein Beamter der Drogenpolizei, der für die CIA arbeitete. Er nannte sich Morgan Hall. Prostituierte brachten Männer in die Wohnung an der Chestnut Street. Im Getränk war LSD. White saß hinter einem Spiegel, der von einer Seite durchsichtig war, und sah zu. In den Wänden steckten Mikrofone. Die Frauen bekamen Geld und das Versprechen, dass die Polizei sie in Ruhe lässt.

Die Männer wurden nicht gefragt und nicht ärztlich betreut. Niemand prüfte später, wie es ihnen ging. Wer plötzlich glaubte, den Verstand zu verlieren, konnte nicht wissen, warum.

## Wie es endete
1963 stieß ein Mitarbeiter der internen Aufsicht der CIA auf das Projekt. Der Generalinspekteur John Earman schrieb einen deutlichen Bericht und empfahl das Ende der Versuche an ahnungslosen Menschen. Trotzdem wurden die Wohnungen erst Mitte der 1960er Jahre ganz geschlossen.

Öffentlich wurde die Sache in den 1970er Jahren durch Zeitungen und die Anhörungen im Senat. Da waren die Versuchsberichte schon vernichtet. Vieles weiß man nur aus Whites Tagebüchern, über die 1977 die Washington Post berichtete, und aus Abrechnungen.

## Was man daraus mitnehmen kann
Der Fall klingt wie ein billiger Roman und ist dennoch durch Unterlagen und Aussagen im Senat gesichert. Aufgehalten hat ihn kein Skandal von außen, sondern ein Prüfer im eigenen Haus, der nicht wegsah.
''',
    category: 'Geheimdienste',
    type: 'research',
    tags: ['CIA', 'LSD', 'MK-Ultra', 'San Francisco', 'George White'],
    createdAt: DateTime(2024, 2, 24),
  ),
  KnowledgeEntry(
    id: 'mat_042',
    world: 'materie',
    title: 'Wer zerstörte die amerikanischen Straßenbahnen?',
    description:
        'General Motors und andere Firmen kauften Verkehrsbetriebe auf und '
        'ersetzten Bahnen durch Busse. Es gab ein Urteil, aber die Geschichte '
        'ist verwickelter.',
    fullContent: '''
Um 1920 fuhren in fast jeder Stadt der USA Straßenbahnen. Dreißig Jahre später waren die meisten verschwunden. Oft wird dafür ein einziger Schuldiger genannt: die Autoindustrie.

## Was nachgewiesen ist
Die Firma National City Lines kaufte seit den 1930er Jahren Verkehrsbetriebe in Dutzenden Städten auf, darunter Los Angeles, St. Louis und Baltimore. Das Geld kam von General Motors, Firestone, Standard Oil of California, Phillips Petroleum und Mack Trucks. Also von Firmen, die Busse, Reifen und Treibstoff verkaufen. Viele der Betriebe stellten danach von Bahnen auf Busse um.

1949 wurden die Firmen in Chicago verurteilt. Der Schuldspruch lautete, sie hätten sich abgesprochen, den Verkehrsbetrieben den Markt für Busse, Treibstoff und Reifen zu verschließen. Vom zweiten Vorwurf, sie wollten den gesamten Nahverkehr an sich reißen, sprach man sie frei. General Motors musste 5.000 Dollar zahlen. Ein verurteilter Manager zahlte einen einzigen Dollar.

## Was dagegen spricht, dass sie allein schuld waren
Viele Bahnbetriebe waren schon vorher pleite. Oft durften sie den Fahrpreis von fünf Cent jahrzehntelang nicht erhöhen. Sie mussten die Straße zwischen ihren Gleisen pflegen, auf der immer mehr Autos fuhren und die Bahnen blockierten. Auch in Städten ohne National City Lines verschwanden die Bahnen, und ebenso in vielen Städten Europas, dort aber langsamer.

1974 griff der Jurist Bradford Snell das Thema vor dem Senat auf und machte General Motors schwere Vorwürfe. Der Verkehrshistoriker George Hilton widersprach ihm in derselben Anhörung. Beide Seiten stützen sich bis heute auf dieselben Zahlen.

## Was man daraus lernen kann
Es gab eine Absprache, und es gab ein Urteil. Zugleich hätte es die Bahnen wohl auch ohne sie schwer gehabt, weil Politik und Geld auf das Auto setzten. Eine Verschwörung und eine allgemeine Entwicklung können gleichzeitig wahr sein.

In Los Angeles werden seit 1990 wieder Bahnen gebaut, zum Teil auf denselben Strecken. Vielleicht gab es auch in deiner Stadt einmal mehr Linien als heute. Alte Stadtpläne zeigen es dir.
''',
    category: 'Wirtschaft',
    type: 'research',
    tags: ['General Motors', 'Straßenbahn', 'Verkehr', 'Kartell', 'USA'],
    createdAt: DateTime(2024, 2, 25),
  ),
  KnowledgeEntry(
    id: 'mat_043',
    world: 'materie',
    title: 'Woher kommt das Erdöl?',
    description:
        'Die meisten Geologen sagen: aus uralten Algen. Einige Forscher '
        'glaubten, es steige aus der Tiefe der Erde auf. Warum das keine dumme '
        'Frage ist.',
    fullContent: '''
In der Schule lernt man, dass Erdöl aus winzigen Meerestieren und Algen entstand. Sie sanken auf den Grund, wurden von Schlamm bedeckt und in einigen Kilometern Tiefe langsam gekocht. Es gibt auch eine andere Idee: Öl bilde sich ohne Leben tief im Erdmantel und steige nach oben. Dann wäre es vielleicht fast unerschöpflich.

## Die Forscher der anderen Seite
Schon der Chemiker Mendelejew dachte so. In der Sowjetunion vertrat seit den 1950er Jahren der Geologe Nikolai Kudrjawzew diese Lehre. Im Westen wurde der Astronom Thomas Gold bekannt. Er wies darauf hin, dass es Kohlenwasserstoffe auch im All gibt. Auf dem Saturnmond Titan liegen ganze Seen aus flüssigem Methan und Ethan, und dort gab es nie Wälder oder Meere voller Algen.

## Der Versuch in Schweden
Gold wollte es wissen. In den 1980er Jahren bohrte man im Siljan-Ring, einem alten Einschlagkrater in Schweden, mehr als sechs Kilometer tief in Granit. Dort dürfte nach der üblichen Lehre kein Öl sein. Man fand eine kleine Menge schwarzer Masse. Gold sah sich bestätigt. Andere Forscher erklärten sie mit Öl aus der eigenen Bohrflüssigkeit. Für eine Förderung reichte es nicht.

## Was für die Algen spricht
In fast jedem Erdöl finden sich Moleküle, die aus Zellwänden und Blattgrün stammen. An ihnen erkennt man sogar, welche Lebewesen es waren. Auch der Anteil der schweren Kohlenstoffatome passt zu Pflanzen. Und Firmen finden Öl, indem sie nach alten Meeresböden suchen. Kleine Mengen Methan ohne Leben gibt es auf der Erde tatsächlich, zum Beispiel an heißen Quellen im Meer.

## Geht es nun zu Ende?
Das ist eine eigene Frage. 1956 sagte der Geologe King Hubbert voraus, die Förderung in den USA werde um 1970 ihren Höhepunkt erreichen. Das traf ein. Später stieg sie durch neue Verfahren wie Fracking wieder über den alten Wert. Wie lange Öl reicht, hängt also auch von Technik und Preis ab. Dass ein Feld sich manchmal langsam wieder füllt, liegt meist an Öl, das aus benachbarten Schichten nachfließt.

Auch wenn Öl ohne Ende käme, bliebe ein Problem bestehen: Beim Verbrennen entsteht Kohlendioxid, und das erwärmt die Erde.
''',
    category: 'Wissenschaft',
    type: 'research',
    tags: ['Erdöl', 'Thomas Gold', 'Peak Oil', 'Geologie', 'Titan'],
    createdAt: DateTime(2024, 2, 26),
  ),
  KnowledgeEntry(
    id: 'mat_044',
    world: 'materie',
    title: 'Raum 641A: Der Abhörraum im Telefonamt',
    description:
        'Ein Techniker entdeckte in San Francisco einen verschlossenen Raum, '
        'der den Internetverkehr kopierte. Er ging damit an die Öffentlichkeit.',
    fullContent: '''
In der Folsom Street 611 in San Francisco steht ein Gebäude der Telefongesellschaft AT&T. Im sechsten Stock gab es eine Tür ohne Klinke mit der Nummer 641A. Der Techniker Mark Klein arbeitete ab 2003 in diesem Haus und wunderte sich.

## Was er fand
Aus Schaltplänen las er ab, dass ein Lichtteiler in die Glasfaserleitungen eingebaut war. Ein solches Bauteil funktioniert wie ein halb durchlässiger Spiegel. Die Daten laufen weiter wie immer, und eine vollständige Kopie geht in den verschlossenen Raum. Dort stand ein Gerät der Firma Narus, das große Datenströme in Echtzeit durchsuchen kann. Hinein durfte nur ein Kollege, den der Geheimdienst NSA überprüft hatte.

Betroffen waren die Leitungen, über die AT&T mit anderen großen Anbietern Daten austauschte. Also auch die Mails und Seitenaufrufe von Menschen, die gar keine Kunden waren.

## Der Streit vor Gericht
Ende 2005 berichtete die New York Times, dass Präsident Bush die NSA ohne Gerichtsbeschluss abhören ließ. Klein ging im Januar 2006 mit seinen Unterlagen zur Electronic Frontier Foundation, einer Organisation für Bürgerrechte im Netz. Sie verklagte AT&T.

2008 änderte der Kongress das Gesetz und gab den Telefongesellschaften rückwirkend Straffreiheit. Damit war die Klage am Ende. Eine zweite richtete sich direkt gegen die NSA. Sie zog sich bis 2022 hin, dann lehnte das Oberste Gericht es ab, sie zu behandeln. Die Regierung hatte sich auf Staatsgeheimnisse berufen. Ob die Überwachung rechtmäßig war, hat deshalb nie ein Gericht in der Sache entschieden.

## Was Snowden hinzufügte
Die Unterlagen von Edward Snowden zeigten 2013, dass es an vielen Stellen solche Anschlüsse gab. Mark Klein hatte sieben Jahre vorher recht gehabt, aber damals hörten nur wenige zu. Er starb 2025.

## Was es für dich bedeutet
Kopiert wird, was durch die Leitung geht. Lesbar ist davon nur, was nicht verschlüsselt ist. Seit damals hat sich viel geändert: Fast alle Webseiten benutzen https, und einige Messenger verschlüsseln von Gerät zu Gerät. Wer wann mit wem Kontakt hat, bleibt allerdings oft weiter sichtbar.
''',
    category: 'Überwachung',
    type: 'research',
    tags: ['NSA', 'AT&T', 'Überwachung', 'Mark Klein', 'Internet'],
    createdAt: DateTime(2024, 2, 27),
  ),
  KnowledgeEntry(
    id: 'mat_045',
    world: 'materie',
    title: 'Prism: Was Edward Snowden ans Licht brachte',
    description:
        'Im Juni 2013 erfuhr die Welt, wie US-Geheimdienste an Daten von '
        'Google, Facebook und anderen kommen. Was auf den Folien stand und was '
        'sich seither änderte.',
    fullContent: '''
Edward Snowden arbeitete als Techniker für eine Firma, die der Geheimdienst NSA beauftragte. Im Mai 2013 flog er mit Tausenden geheimen Dokumenten nach Hongkong und übergab sie Journalisten. Am 6. Juni berichteten der Guardian und die Washington Post über ein Programm namens Prism.

## Was auf den Folien stand
Eine interne Präsentation vom April 2013 listete Firmen und das Jahr ihres Beginns auf: Microsoft 2007, dann Yahoo, Google, Facebook, PalTalk, YouTube, Skype, AOL und 2012 Apple. Gesammelt wurden E-Mails, Chats, Fotos, Dateien und Anmeldedaten. Auf einer Folie stand, die Daten kämen „direkt von den Servern“ dieser Firmen.

Die Unternehmen widersprachen sofort, sie gäben keinen freien Zugang. Heute versteht man es meist so: Die Firmen bekamen geheime Anordnungen nach einem Gesetz mit dem Namen Section 702 und lieferten die verlangten Konten. Ein unbegrenztes Absaugen war Prism wohl nicht. Das besorgten andere Programme, die Glasfaserkabel anzapften. Auch davon berichteten Snowdens Papiere.

## Wer überwacht die Überwacher?
Zuständig ist ein geheimes Gericht. Es hört in der Regel nur die Regierung an und lehnt sehr selten etwas ab. Ziel dürfen nur Ausländer außerhalb der USA sein. Für dich als Mensch in Europa bietet das also keinen Schutz. Kommunikation von Amerikanern wird nebenbei miterfasst.

## Was danach geschah
- 2015 beendete der Kongress das massenhafte Sammeln von Telefonverbindungen. Ein Bundesgericht nannte es 2020 rechtswidrig.
- Der Europäische Gerichtshof kippte 2015 und 2020 Abkommen über die Weitergabe von Daten in die USA, beide Male mit Verweis auf diese Überwachung.
- In Deutschland wurde bekannt, dass auch ein Handy von Angela Merkel auf einer Liste stand. Ein Ausschuss des Bundestags zeigte, dass der Bundesnachrichtendienst mit der NSA zusammengearbeitet hatte.
- Viele Dienste führten Verschlüsselung ein.

Snowden strandete in Moskau und hat heute die russische Staatsbürgerschaft. In den USA ist er wegen Spionage angeklagt. Für die einen ist er ein Verräter, für andere einer der wichtigsten Hinweisgeber seiner Zeit.
''',
    category: 'Überwachung',
    type: 'research',
    tags: ['Prism', 'Snowden', 'NSA', 'Überwachung', 'Datenschutz'],
    createdAt: DateTime(2024, 2, 28),
  ),
  KnowledgeEntry(
    id: 'mat_046',
    world: 'materie',
    title: 'Tartaria: Das Reich auf den alten Karten',
    description:
        'Auf Karten des 17. Jahrhunderts steht groß „Tartaria“. Im Netz wurde '
        'daraus ein untergegangenes Weltreich mit freier Energie. Was es mit '
        'dem Namen auf sich hat.',
    fullContent: '''
Wenn du alte Landkarten ansiehst, findest du zwischen dem Kaspischen Meer und dem Pazifik oft ein Wort: Tartaria. Warum lernt man darüber nichts in der Schule?

## Was der Name bedeutete
Europäer nannten so das Innere Asiens, das sie kaum kannten. Das Wort kommt von den Tataren und Mongolen, die im 13. Jahrhundert bis nach Europa ritten. Auf Lateinisch klang es nach Tartarus, der Unterwelt, und das passte zur Angst vor ihnen. Es war ein Sammelname wie „der Orient“. Auf vielen Karten stehen Unterteilungen wie Chinesische, Russische und Freie Tartarei. Als Reisende und Landvermesser genauere Kenntnisse brachten, verschwand der Name. Die Gegenden heißen heute Sibirien, Mongolei, Xinjiang oder Kasachstan.

## Was im Netz daraus wurde
In Russland verbreiteten Autoren wie Anatoli Fomenko und Nikolai Lewaschow seit den 1980er und 1990er Jahren die Idee einer gefälschten Weltgeschichte. Um 2016 wuchs daraus auf englischen Seiten eine neue Erzählung: Tartaria sei ein Weltreich mit freier Energie gewesen, eine Schlammflut habe es begraben, und man habe alle Spuren beseitigt. Als Beweise dienen prächtige Bauten, Fenster unterhalb der Straße und die Weltausstellungen.

## Wie man das prüfen kann
- **Halb versunkene Fenster:** Viele Häuser bekamen mit Absicht Kellerfenster für Licht und Kohlen. In Städten wie Chicago und Seattle hob man im 19. Jahrhundert ganze Straßen an, um Abwasser abzuleiten. Davon gibt es Baupläne, Zeitungen und Fotos.
- **Weltausstellung in Chicago 1893:** Die weißen Paläste waren meist Gerüste aus Holz und Stahl mit einer Schicht aus Gips und Fasern. Sie sollten nur einen Sommer halten. Fotos zeigen den Bau.
- **Kuppeln und Spitzen als Energieanlagen:** In den Bauakten erhaltener Häuser stehen Architekten, Rechnungen und Handwerker.

## Warum es so anziehend ist
Wer vor einem alten Bahnhof steht und dann vor einem Parkhaus, spürt einen Verlust. Viele schöne Gebäude wurden tatsächlich abgerissen, aus Geldgründen und für neue Straßen. Um das zu bedauern, braucht es kein verschwundenes Reich. Such nach alten Fotos deiner eigenen Stadt. Dort findest du ein untergegangenes Stück Welt, das sich nachweisen lässt.
''',
    category: 'Geschichte',
    type: 'research',
    tags: [
      'Tartaria',
      'Karten',
      'Schlammflut',
      'Architektur',
      'Weltausstellung',
    ],
    createdAt: DateTime(2024, 3, 1),
  ),
  KnowledgeEntry(
    id: 'mat_047',
    world: 'materie',
    title: 'Die Bibliothek von Alexandria',
    description:
        'Sie war die berühmteste Sammlung der Antike. Dass sie an einem '
        'einzigen Tag verbrannte, ist wahrscheinlich nicht richtig.',
    fullContent: '''
Im 3. Jahrhundert vor Christus gründeten die Könige Ägyptens aus dem Haus der Ptolemäer in Alexandria ein Haus der Musen, das Museion. Dort lebten Gelehrte auf Kosten des Königs. Dazu gehörte eine Bibliothek, die alle Schriften der Welt sammeln wollte. Antike Autoren erzählen, dass jedes Schiff im Hafen nach Büchern durchsucht wurde. Man schrieb sie ab und gab oft nur die Abschrift zurück.

## Was dort geleistet wurde
Eratosthenes berechnete den Umfang der Erde mit Hilfe von Schatten erstaunlich genau. Kallimachos legte ein Verzeichnis der Schriften an, das selbst 120 Rollen füllte. Wie viele Rollen es insgesamt waren, weiß niemand. Antike Angaben reichen von 40.000 bis 700.000.

## Wer hat sie zerstört?
Vier Antworten werden genannt:

- **Caesar, 48 vor Christus:** Im Kampf um den Hafen griff ein Feuer über. Antike Quellen sprechen von verbrannten Büchern, möglicherweise in Lagerhäusern. Gelehrte arbeiteten in Alexandria aber danach weiter.
- **Kaiser Aurelian, um 272:** Bei Kämpfen wurde das Stadtviertel der Paläste verwüstet. Was von der Bibliothek noch übrig war, ging dabei wohl unter.
- **Christen, 391:** Der Bischof Theophilus ließ den Tempel des Serapis zerstören, in dem früher eine Zweigstelle der Bibliothek stand. Ob dort noch Bücher lagen, berichtet kein Augenzeuge.
- **Der Kalif Omar, 642:** Er soll gesagt haben, was mit dem Koran übereinstimme, sei überflüssig, und was ihm widerspreche, schädlich. Die Geschichte ist erst Jahrhunderte später aufgeschrieben worden. Die meisten Historiker halten sie für erfunden.

## Der leise Niedergang
Vermutlich war der größte Feind kein Feuer. Schon 145 vor Christus vertrieb König Ptolemaios VIII. viele Gelehrte. Danach wurde der Posten des Leiters an Günstlinge vergeben. Unter den Römern floss weniger Geld. Papyrus zerfällt, und wenn niemand abschreibt, verschwindet ein Buch nach einigen Generationen von selbst.

Wurde damit geheimes Wissen vernichtet, das uns bis heute fehlt? Verloren ist sehr viel, etwa die meisten Stücke des Sophokles. Das liegt aber eher daran, dass sie auch in anderen Bibliotheken nicht mehr abgeschrieben wurden. Wissen überlebt dort, wo Menschen es für wert halten, es weiterzugeben. Das gilt auch für die Dateien auf deinem Handy.
''',
    category: 'Geschichte',
    type: 'research',
    tags: ['Alexandria', 'Bibliothek', 'Antike', 'Caesar', 'Wissen'],
    createdAt: DateTime(2024, 3, 2),
  ),
  KnowledgeEntry(
    id: 'mat_048',
    world: 'materie',
    title: 'Chinas Sozialkreditsystem',
    description:
        'Hat jeder Mensch in China einen Punktestand, der über sein Leben '
        'entscheidet? Was es gibt, was es nicht gibt und was trotzdem '
        'beunruhigt.',
    fullContent: '''
2014 veröffentlichte die chinesische Regierung einen Plan für ein „System des gesellschaftlichen Vertrauens“. In westlichen Medien wurde daraus ein einziger Punktestand für 1,4 Milliarden Menschen, der bei jeder roten Ampel sinkt. So einen landesweiten Punktestand gibt es bisher nicht.

## Was es gibt
- **Schwarze Listen:** Wer ein Gerichtsurteil nicht befolgt, zum Beispiel Schulden nicht zahlt, obwohl er könnte, kommt auf eine öffentliche Liste. Dann darf man keine Flüge und keine schnellen Züge buchen. Das hat Millionen Menschen getroffen. Es gab Fälle, in denen Namen zu Unrecht darauf standen.
- **Register für Firmen:** Der größte Teil des Systems betrifft Unternehmen. Es sammelt Verstöße bei Steuern, Umwelt und Lebensmitteln.
- **Versuche in einzelnen Städten:** Die Stadt Rongcheng vergab Punkte an Einwohner. Ehrenamt brachte Pluspunkte, Vergehen brachten Abzüge. Solche Versuche wurden später freiwillig gemacht oder eingestellt, auch weil staatliche Zeitungen sie kritisierten.
- **Sesame Credit:** Das ist das Angebot einer privaten Firma, ähnlich wie ein Bonusprogramm mit Bonitätsprüfung. Oft wird es mit dem staatlichen System verwechselt.

Das Berliner Institut MERICS, das sich mit China beschäftigt, beschreibt das Ganze als zersplittert. Viele Behörden führen eigene Listen, oft von Hand und mit wenig künstlicher Intelligenz.

## Was trotzdem beunruhigt
Dass es den einen Punktestand nicht gibt, heißt nicht, dass es keine Überwachung gibt. In der Region Xinjiang erfasst ein eigenes System Angehörige der Uiguren mit Kameras, Kontrollen und Handydaten. Viele wurden in Lager gebracht. Im ganzen Land können Kritiker der Regierung verschwinden, ganz ohne Punkte. Eine unabhängige Justiz, bei der man sich beschweren könnte, fehlt.

## Und bei uns?
Auch hier entscheiden Punkte mit. Die Schufa bewertet in Deutschland, wie kreditwürdig du bist. Der Europäische Gerichtshof hat 2023 entschieden, dass ein solcher Wert nicht allein über einen Vertrag entscheiden darf, wenn er maßgeblich ist. Du hast das Recht, einmal im Jahr kostenlos zu erfahren, was über dich gespeichert ist. Es lohnt sich, das zu nutzen und Fehler berichtigen zu lassen. In der Europäischen Union verbietet das Gesetz über künstliche Intelligenz seit Februar 2025, Menschen mit solchen Systemen nach ihrem Verhalten in der Gesellschaft zu bewerten und daraus Nachteile abzuleiten.
''',
    category: 'Überwachung',
    type: 'research',
    tags: ['China', 'Sozialkredit', 'Überwachung', 'Daten'],
    createdAt: DateTime(2024, 3, 3),
  ),
  KnowledgeEntry(
    id: 'mat_049',
    world: 'materie',
    title: 'The Great Reset: Was wirklich im Plan steht',
    description:
        '2020 rief das Weltwirtschaftsforum zum großen Neustart auf. Woher der '
        'Satz „Du wirst nichts besitzen“ stammt und was an der Kritik bleibt.',
    fullContent: '''
Anfang Juni 2020, mitten in der Corona-Zeit, stellten der Gründer des Weltwirtschaftsforums Klaus Schwab und der heutige britische König Charles eine Initiative vor: „The Great Reset“, der große Neustart. Im Juli erschien dazu ein Buch von Schwab und dem Ökonomen Thierry Malleret. Es ist frei verkäuflich.

## Was sie vorschlugen
Nach der Krise solle die Wirtschaft gerechter und umweltfreundlicher werden. Unternehmen sollten nicht nur an Aktionäre denken, sondern auch an Mitarbeiter und Umwelt. Neue Technik solle dem Gemeinwohl dienen. Das Buch ist allgemein gehalten. Es beschreibt auch Gefahren, zum Beispiel mehr Überwachung nach der Pandemie. Ein Plan mit Zeitpunkten und Befehlen steht nicht darin.

## Der Satz über den Besitz
„Du wirst nichts besitzen und glücklich sein“ wird oft Klaus Schwab zugeschrieben. Er stammt nicht von ihm. 2016 schrieb die dänische Politikerin Ida Auken einen kurzen Text über eine Stadt im Jahr 2030, in der man alles mietet. Das Forum veröffentlichte ihn und machte daraus ein Video mit diesem Satz. Auken schrieb später dazu, das sei nicht ihr Traum, sie habe eine Diskussion anstoßen wollen. Auch im Text selbst klagt die Erzählerin, dass sie keine Privatsphäre mehr hat.

## Was an der Kritik bleibt
Das Forum ist ein Verein in der Schweiz, den große Unternehmen bezahlen. Dort sprechen Konzernchefs mit Regierungen über die Zukunft aller. Gewählt hat sie dafür niemand. Die Autorin Naomi Klein nannte den Neustart ein neues Etikett auf alten Ideen, mit dem Reiche ihr Ansehen pflegen. Auch die Entwicklung vom Kaufen zum Mieten gibt es wirklich, bei Software, Musik, Filmen und Autos. Sie kommt vor allem daher, dass Firmen mit Abos mehr verdienen.

## Was daraus gemacht wurde
Im Netz wurde der Neustart zu einem geheimen Plan, die Pandemie sei dafür erfunden worden und alle würden enteignet. Dafür gibt es kein Dokument. Manche Fassungen greifen alte judenfeindliche Erzählungen auf. Spätestens dort geht es nicht mehr um Kritik an Macht.

Wenn du das Forum prüfen willst, sieh dir drei Dinge an: wer es bezahlt, welche Minister deines Landes nach Davos fahren und welche Gesetze danach vorgeschlagen werden. Das ist mühsamer als ein Video, aber es lässt sich nachlesen.
''',
    category: 'Netzwerke',
    type: 'research',
    tags: ['Great Reset', 'Weltwirtschaftsforum', 'Klaus Schwab', 'Davos'],
    createdAt: DateTime(2024, 3, 4),
  ),
  KnowledgeEntry(
    id: 'mat_050',
    world: 'materie',
    title: 'Wie prüfe ich eine Behauptung?',
    description:
        'Sieben einfache Schritte, mit denen du Videos, Zitate und Dokumente '
        'selbst untersuchen kannst. Für alles, was du in dieser App und '
        'anderswo liest.',
    fullContent: '''
Viele Geschichten in dieser App klangen einmal unglaublich und waren trotzdem wahr. Die Versuche der CIA mit LSD zum Beispiel. Andere klingen einleuchtend und lösen sich auf, sobald man nach der Quelle sucht. Den Unterschied findest du mit ein paar ruhigen Schritten.

## 1. Schreib die Behauptung in einem Satz auf
„Die da oben lügen“ kann man nicht prüfen. „Im Jahr 1962 schlug das Militär der USA vor, Anschläge vorzutäuschen“ schon.

## 2. Suche den Ursprung
Wer hat es zuerst gesagt, wo und wann? Klicke dich durch, bis du nicht mehr bei „Berichten zufolge“ landest, sondern bei einem Dokument, einer Studie oder einem Menschen mit Namen.

## 3. Schau dir das Original an
Lies das Dokument selbst, wenigstens die Seite davor und danach. Archive wie das Nationalarchiv der USA, das National Security Archive oder das Bundesarchiv stellen vieles ins Netz. Oft steht dort etwas anderes als im Video.

## 4. Prüfe Bilder und Zitate
Mit der umgekehrten Bildersuche siehst du, wo ein Foto früher auftauchte. Bei Zitaten gilt: Ohne Buch, Seite, Rede oder Datum ist Vorsicht richtig. Einige der berühmtesten Sätze über Geld und Macht hat nie jemand gesagt.

## 5. Suche nach dem Gegenteil
Gib die Behauptung zusammen mit Wörtern wie „Kritik“ oder „falsch“ ein. Das fällt schwer, wenn man sie gern glauben möchte. Gerade dann ist es wichtig.

## 6. Trenne die Teile
Viele Geschichten bestehen aus einem wahren Kern und einer Deutung. Die Titanic sank, und reiche Männer waren an Bord. Daraus folgt noch kein Mord. Frag bei jedem Teil einzeln nach seinem Beleg.

## 7. Frag, was dich umstimmen würde
Wenn es nichts gibt, das deine Meinung ändern könnte, prüfst du nicht mehr, sondern glaubst. Das ist erlaubt. Es hilft aber, es zu wissen.

## Ein Wort zu Vertrauen
Auch Faktenprüfer, Behörden und Zeitungen machen Fehler. Nimm ihr Ergebnis nicht als Urteil, sondern als Hinweis auf Quellen, die du selbst ansehen kannst. Und wenn eine Geschichte eine ganze Gruppe von Menschen zum Feind erklärt, ist das fast immer ein Zeichen, genauer hinzusehen.
''',
    category: 'Werkzeuge',
    type: 'research',
    tags: [
      'Quellenkritik',
      'Faktencheck',
      'Bildersuche',
      'Archive',
      'Recherche',
    ],
    createdAt: DateTime(2024, 3, 5),
  ),
];
