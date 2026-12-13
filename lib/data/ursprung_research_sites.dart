// Places of the Ursprung map: research on consciousness, UFO cases, old
// sites and living traditions.

import 'karten_modell.dart';

const allUrsprungSites = <KartenOrt>[
  KartenOrt(
    name: 'Monroe-Institut',
    badge: 'Monroe',
    founded: '1970er-Jahre, Robert Monroe, Faber in Virginia',
    influence: 'Außerkörperliche Erfahrungen und Klang',
    description:
        'Robert Monroe leitete Radiosender, als er 1958 das Gefühl hatte, seinen Körper zu verlassen. Sein Buch darüber machte den Begriff „außerkörperliche Erfahrung“ in aller Welt bekannt. Mit Technikern entwickelte er Hemi-Sync: Jedes Ohr hört einen etwas anderen Ton, und im Kopf entsteht daraus ein langsames Schwingen.\n\n1983 ließ die US-Armee das Programm prüfen. Oberstleutnant Wayne McDonnell schrieb einen langen Bericht über das „Gateway“-Verfahren, der heute im Lesesaal der CIA liegt. Er hielt die Übungen für nützlich. Seine Erklärungen aus der Physik sind seine eigenen Gedanken, gemessen wurde das nicht. Das Institut bietet bis heute Kurse an.',
    category: 'consciousness',
    land: 'USA',
    lat: 37.875,
    lng: -78.668,
    leute: [
      'Robert Monroe (Gründer)',
      'Wayne McDonnell (schrieb den Bericht von 1983)',
    ],
    quellen: [
      'Wikipedia (englisch): Robert Monroe | https://en.wikipedia.org/wiki/Robert_Monroe',
      'CIA-Lesesaal, der Bericht über das Gateway-Verfahren | https://www.cia.gov/readingroom/document/cia-rdp96-00788r001700210016-5',
      'Monroe Institute, eigene Seite | https://www.monroeinstitute.org/',
    ],
    akten: [
      'bewusstsein_tonband',
    ],
    alteNamen: [
      'Monroe Institute',
    ],
  ),
  KartenOrt(
    name: 'Institut für Noetische Wissenschaften',
    badge: 'IONS',
    founded: '1973, Edgar Mitchell und Paul Temple',
    influence: 'Bewusstsein, Telepathie, Absicht',
    description:
        'Auf dem Rückflug vom Mond überkam den Astronauten Edgar Mitchell 1971 das Gefühl, mit allem verbunden zu sein. Zwei Jahre später gründete er dieses Institut in Kalifornien. Es untersucht, ob Gedanken und Absichten über den Körper hinaus wirken können.\n\nBekannt wurden die Versuche von Dean Radin. Er prüfte zum Beispiel, ob Menschen durch Konzentration ein Lichtexperiment verändern. Radin berichtet von kleinen Wirkungen. Forscher außerhalb des Instituts konnten solche Ergebnisse bisher nicht verlässlich wiederholen.',
    category: 'consciousness',
    land: 'USA',
    lat: 38.227,
    lng: -122.524,
    leute: [
      'Edgar Mitchell (Gründer, sechster Mensch auf dem Mond)',
      'Dean Radin (leitender Forscher)',
    ],
    quellen: [
      'Wikipedia: Institute of Noetic Sciences | https://de.wikipedia.org/wiki/Institute_of_Noetic_Sciences',
      'Institute of Noetic Sciences, eigene Seite | https://noetic.org/',
    ],
    alteNamen: [
      'IONS — Institute of Noetic Sciences',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/59/Edgar_Mitchell_cropped.jpg/960px-Edgar_Mitchell_cropped.jpg',
  ),
  KartenOrt(
    name: 'PEAR-Labor in Princeton',
    badge: 'PEAR',
    founded: '1979 bis 2007, Robert Jahn',
    influence: 'Wirkt der Geist auf Maschinen?',
    description:
        'Robert Jahn war Dekan der Ingenieurschule in Princeton. 28 Jahre lang ließ er Menschen vor Zufallsgeräten sitzen und sich wünschen, dass mehr Einsen oder mehr Nullen kommen. Er und Brenda Dunne berichteten von winzigen, aber dauerhaften Abweichungen.\n\nAndere Labore in Deutschland und den USA wiederholten den Versuch im Jahr 2000 gemeinsam mit PEAR. Die erwartete Wirkung zeigte sich dabei nicht. Kritiker bemängeln die Statistik. Jahn blieb bis zu seinem Tod überzeugt, dass seine Daten etwas Echtes zeigen.',
    category: 'consciousness',
    land: 'USA',
    lat: 40.350,
    lng: -74.659,
    leute: [
      'Robert Jahn (Gründer)',
      'Brenda Dunne (Laborleiterin)',
    ],
    quellen: [
      'Wikipedia: Princeton Engineering Anomalies Research | https://de.wikipedia.org/wiki/Princeton_Engineering_Anomalies_Research',
      'Wikipedia (englisch): Princeton Engineering Anomalies Research | https://en.wikipedia.org/wiki/Princeton_Engineering_Anomalies_Research_Lab',
    ],
    alteNamen: [
      'Princeton Engineering Anomalies Research (PEAR)',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/71/Princeton_Engineering_%2855143710117%29.jpg/960px-Princeton_Engineering_%2855143710117%29.jpg',
  ),
  KartenOrt(
    name: 'Globales Bewusstseinsprojekt',
    badge: 'GCP',
    founded: '1998, Roger Nelson',
    influence: 'Zufallsgeneratoren rund um die Welt',
    description:
        'Rund um die Welt stehen kleine Geräte, die ununterbrochen Zufallszahlen erzeugen. Roger Nelson aus Princeton wollte wissen, ob diese Zahlen weniger zufällig werden, wenn Millionen Menschen dasselbe fühlen, etwa bei einer Katastrophe oder an Silvester.\n\nNach seinen Auswertungen gab es auffällige Ausschläge, am bekanntesten ist der 11. September 2001. Andere Forscher rechneten mit denselben Daten nach und fanden, dass es stark darauf ankommt, welchen Zeitraum man auswählt. Die Daten sind öffentlich, du kannst sie dir selbst ansehen.',
    category: 'consciousness',
    land: 'USA',
    lat: 40.349,
    lng: -74.659,
    leute: [
      'Roger Nelson (Leiter)',
    ],
    quellen: [
      'Wikipedia: Global Consciousness Project | https://de.wikipedia.org/wiki/Global_Consciousness_Project',
      'Global Consciousness Project, Daten und Auswertungen | https://global-mind.org/',
      'Wikipedia (englisch): Global Consciousness Project | https://en.wikipedia.org/wiki/Global_Consciousness_Project',
    ],
    alteNamen: [
      'Global Consciousness Project',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e7/Nassau-hall-princeton.JPG/960px-Nassau-hall-princeton.JPG',
  ),
  KartenOrt(
    name: 'Abteilung für Wahrnehmungsstudien, Universität von Virginia',
    badge: 'DOPS',
    founded: '1967, Ian Stevenson',
    influence: 'Erinnerungen an frühere Leben, Nahtod',
    description:
        'Der Psychiater Ian Stevenson reiste vier Jahrzehnte lang zu Kindern, die von einem früheren Leben erzählten. Er verglich ihre Angaben mit Verstorbenen und sammelte Fälle aus vielen Ländern. Sein Nachfolger Jim Tucker führt die Arbeit fort.\n\nIm selben Haus erforschte Bruce Greyson Nahtoderfahrungen. Seine Skala mit 16 Fragen benutzen Ärzte in aller Welt. Stevenson schrieb selbst, seine Fälle legten Wiedergeburt nahe, reichten als Nachweis aber nicht aus. Kritiker verweisen auf Erinnerungsfehler und darauf, dass die meisten Fälle aus Ländern stammen, in denen man an Wiedergeburt glaubt.',
    category: 'consciousness',
    land: 'USA',
    lat: 38.034,
    lng: -78.508,
    leute: [
      'Ian Stevenson (Gründer)',
      'Bruce Greyson (Nahtodforscher)',
      'Jim Tucker (führt die Kinderfälle weiter)',
    ],
    quellen: [
      'Wikipedia: Ian Stevenson | https://de.wikipedia.org/wiki/Ian_Stevenson',
      'Wikipedia: Bruce Greyson | https://de.wikipedia.org/wiki/Bruce_Greyson',
      'Division of Perceptual Studies, eigene Seite | https://med.virginia.edu/perceptual-studies/',
    ],
    alteNamen: [
      'University of Virginia DOPS',
      'University of Virginia Medical Center NDE Studies',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c7/Ian_Stevenson_%28Postgraduate_Medicine%2C_1952%29.jpg/960px-Ian_Stevenson_%28Postgraduate_Medicine%2C_1952%29.jpg',
  ),
  KartenOrt(
    name: 'Project Stargate',
    badge: 'Stargate',
    founded: 'Einheit ab 1978 in Fort Meade, beendet 1995',
    influence: 'Fernwahrnehmung für den Geheimdienst',
    description:
        'Fast zwei Jahrzehnte lang versuchten US-Dienste, mit Hellsehern zu spionieren. Erste Versuche bezahlte die CIA ab 1972 am Forschungsinstitut SRI. Die eigentliche Einheit gehörte zur US-Armee und saß ab 1978 in einer Holzbaracke in Fort Meade. Rund 20 Personen arbeiteten dort, gekostet hat alles etwa 20 Millionen Dollar.\n\n1995 ließ die CIA das Programm prüfen. Die Statistikerin Jessica Utts sah in den Laborversuchen einen echten Effekt, der Psychologe Ray Hyman nicht. Einig waren sich die Prüfer, dass die Aussagen den Geheimdiensten nie wirklich geholfen hatten. Danach wurde das Programm beendet, und die Akten kamen an die Öffentlichkeit.',
    category: 'rv',
    land: 'USA',
    lat: 39.1087,
    lng: -76.7430,
    leute: [
      'Joseph McMoneagle (Fernseher der ersten Stunde)',
      'Ingo Swann (entwickelte das Verfahren mit)',
      'Albert Stubblebine (General, förderte die Einheit)',
    ],
    quellen: [
      'Wikipedia: Stargate Project | https://de.wikipedia.org/wiki/Project_Stargate',
      'CIA-Lesesaal, Sammlung Stargate | https://www.cia.gov/readingroom/collection/stargate',
    ],
    alteNamen: [
      'CIA Stargate Project',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/16/Albert_Stubblebine_%28US_Army_major_general%29.jpg/960px-Albert_Stubblebine_%28US_Army_major_general%29.jpg',
  ),
  KartenOrt(
    name: 'SRI, Labor für Fernwahrnehmung',
    badge: 'SRI',
    founded: '1972, Russell Targ und Harold Puthoff',
    influence: 'Erste Versuche mit Fernsehern',
    description:
        'Am Stanford Research Institute wurden die Computermaus und ein Vorläufer des Internets entwickelt. Im selben Haus prüften zwei Physiker ab 1972, ob Menschen entfernte Orte beschreiben können. Der Künstler Ingo Swann schlug vor, dafür nur Koordinaten zu nennen.\n\n1974 erschien darüber ein Aufsatz in der Zeitschrift „Nature“, mit einem ungewöhnlichen Hinweis der Redaktion auf Schwächen. Zwei Psychologen aus Neuseeland zeigten später, dass in den Mitschriften Hinweise auf die Reihenfolge der Ziele standen. Das konnte den Auswertern geholfen haben. Targ und Puthoff blieben bei ihrem Ergebnis.',
    category: 'rv',
    land: 'USA',
    lat: 37.460,
    lng: -122.183,
    leute: [
      'Russell Targ',
      'Harold Puthoff',
      'Ingo Swann',
      'Uri Geller (wurde hier getestet)',
    ],
    quellen: [
      'Wikipedia: SRI International | https://de.wikipedia.org/wiki/SRI_International',
      'Wikipedia: Remote Viewing | https://de.wikipedia.org/wiki/Fernwahrnehmung',
    ],
    alteNamen: [
      'SRI Remote Viewing Lab',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1d/SRI_International_HQ.jpg/960px-SRI_International_HQ.jpg',
  ),
  KartenOrt(
    name: 'Maharishi International University',
    badge: 'MIU',
    founded: '1971, Maharishi Mahesh Yogi, seit 1974 in Fairfield, Iowa',
    influence: 'Transzendentale Meditation',
    description:
        'An dieser Universität meditieren Studenten und Lehrer gemeinsam in zwei großen goldenen Kuppeln. Ihr Gründer war der Lehrer, bei dem die Beatles 1968 in Indien lernten. Man kann hier ganz normale Abschlüsse machen, etwa in Informatik oder Landwirtschaft.\n\nBekannt ist der „Maharishi-Effekt“. Danach soll es weniger Gewalt geben, wenn genug Menschen gemeinsam meditieren. Für Washington im Sommer 1993 meldete das Team einen Rückgang. Die Studien stammen fast alle aus der eigenen Bewegung, und unabhängige Forscher sehen andere Erklärungen für die Zahlen.',
    category: 'consciousness',
    land: 'USA',
    lat: 41.020,
    lng: -91.965,
    leute: [
      'Maharishi Mahesh Yogi (Gründer)',
      'David Orme-Johnson (Forscher)',
    ],
    quellen: [
      'Wikipedia (englisch): Maharishi International University | https://en.wikipedia.org/wiki/Maharishi_International_University',
      'Wikipedia (englisch): Transcendental Meditation technique | https://en.wikipedia.org/wiki/Transcendental_Meditation_technique',
    ],
    videos: [
      'fEjVVRZQ-TY',
    ],
    alteNamen: [
      'Maharishi University of Management',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/94/MaharishiUniversityofManagement%2C_Argiro_Hall.JPG/960px-MaharishiUniversityofManagement%2C_Argiro_Hall.JPG',
  ),
  KartenOrt(
    name: 'HeartMath-Institut',
    badge: 'HeartMath',
    founded: '1991 in Boulder Creek, Doc Childre',
    influence: 'Herzschlag, Atem und Gefühl',
    description:
        'Dein Herz schlägt nicht wie ein Uhrwerk, die Abstände schwanken leicht. Mit ruhigem, gleichmäßigem Atem werden diese Schwankungen regelmäßiger. Das Institut nennt diesen Zustand „Herzkohärenz“ und verkauft Geräte, mit denen du ihn üben kannst. Dass langsames Atmen beruhigt, haben auch andere Forscher gezeigt.\n\nWeiter geht eine zweite Idee: Ein weltweites Netz von Messstationen soll zeigen, dass Menschen und das Magnetfeld der Erde miteinander verbunden sind. Diese Arbeiten kommen vom Institut selbst. Andere Labore haben das bisher nicht überprüft.',
    category: 'consciousness',
    land: 'USA',
    lat: 37.118,
    lng: -122.040,
    punkte: [
      'Bei Herzbeschwerden geh bitte immer zu Ärztin oder Arzt.',
    ],
    leute: [
      'Doc Childre (Gründer)',
      'Rollin McCraty (Forschungsleiter)',
    ],
    quellen: [
      'Wikipedia (englisch): HeartMath Institute | https://en.wikipedia.org/wiki/Lew_Childre',
      'HeartMath Institute, eigene Forschung | https://www.heartmath.org/research/',
    ],
    alteNamen: [
      'HeartMath Institute',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/17/Boulder_Creek%2C_California.jpg/960px-Boulder_Creek%2C_California.jpg',
  ),
  KartenOrt(
    name: 'Rhine-Forschungszentrum',
    badge: 'Rhine',
    founded: 'Labor an der Duke-Universität in den 1930er-Jahren',
    influence: 'Karten raten, Gedanken lesen',
    description:
        'J. B. Rhine machte aus Geisterjagd ein Laborfach. Er ließ Studenten Karten mit fünf einfachen Zeichen raten: Kreis, Kreuz, Wellen, Quadrat, Stern. Durch Zufall trifft man eine von fünf. Hubert Pearce, ein Theologiestudent, lag über Hunderte Versuche deutlich darüber.\n\nDas machte Rhine in den 1930er-Jahren berühmt. Andere Universitäten bekamen mit strengerer Kontrolle meist nur Zufallstreffer. Rhine selbst musste in den 1970er-Jahren einen Mitarbeiter entlassen, der Daten gefälscht hatte. Das Zentrum arbeitet heute unabhängig von der Universität in Durham.',
    category: 'consciousness',
    land: 'USA',
    lat: 35.971,
    lng: -78.901,
    leute: [
      'J. B. Rhine (Gründer)',
      'Louisa Rhine (sammelte Berichte aus dem Alltag)',
    ],
    quellen: [
      'Wikipedia: Joseph Banks Rhine | https://de.wikipedia.org/wiki/Joseph_Banks_Rhine',
      'Rhine Research Center, eigene Seite | https://www.rhineonline.org/',
    ],
    alteNamen: [
      'Rhine Research Center',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7c/Hubert_Pearce_with_J._B._Rhine.png/960px-Hubert_Pearce_with_J._B._Rhine.png',
  ),
  KartenOrt(
    name: 'Koestler-Institut in Edinburgh',
    badge: 'KPU',
    founded: '1985, Nachlass von Arthur Koestler',
    influence: 'Warum Menschen Übersinnliches erleben',
    description:
        'Der Schriftsteller Arthur Koestler hinterließ sein Vermögen für einen Lehrstuhl, der ungewöhnliche Erlebnisse ernsthaft untersucht. Seit 1985 gibt es ihn an der Universität Edinburgh. Hier fragt man zweierlei: Gibt es etwas Übersinnliches? Und warum fühlt es sich für so viele Menschen so an?\n\nBekannt sind Versuche, in denen jemand entspannt liegt und Bilder empfangen soll, die ein anderer sieht. Caroline Watt führt ein öffentliches Register. Forscher müssen dort vor einem Versuch eintragen, was sie messen wollen. So kann später niemand nur die Treffer melden.',
    category: 'consciousness',
    land: 'Großbritannien',
    lat: 55.944,
    lng: -3.187,
    leute: [
      'Arthur Koestler (Stifter)',
      'Robert Morris (erster Lehrstuhlinhaber)',
      'Caroline Watt (heutige Lehrstuhlinhaberin)',
    ],
    quellen: [
      'Wikipedia (englisch): Koestler Parapsychology Unit | https://en.wikipedia.org/wiki/Koestler_Parapsychology_Unit',
      'Koestler Parapsychology Unit, eigene Seite | https://koestlerunit.wordpress.com/',
    ],
    alteNamen: [
      'University of Edinburgh Koestler PRU',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4a/George_Square_Edinburgh_buildings.jpg/960px-George_Square_Edinburgh_buildings.jpg',
  ),
  KartenOrt(
    name: 'Parapsychologische Gesellschaft',
    badge: 'PA',
    founded: '19. Juni 1957 in Durham, North Carolina',
    influence: 'Fachverband der Parapsychologen',
    description:
        'J. B. Rhine regte an, dass sich alle Forscher zusammentun, die Telepathie und Ähnliches mit Versuchen prüfen. 1969 nahm der große US-Wissenschaftsverband AAAS die Gesellschaft als Mitglied auf. Die Ethnologin Margaret Mead hatte sich dafür starkgemacht.\n\nDer Physiker John Wheeler forderte 1979 öffentlich, sie wieder auszuschließen. Dazu kam es nicht. Die Aufnahme heißt nicht, dass Telepathie erwiesen wäre. Sie heißt, dass das Fach mit wissenschaftlichen Mitteln arbeitet und sich der Kritik stellt.',
    category: 'consciousness',
    land: 'USA',
    lat: 35.998,
    lng: -78.901,
    leute: [
      'J. B. Rhine (gab den Anstoß)',
    ],
    quellen: [
      'Wikipedia (englisch): Parapsychological Association | https://en.wikipedia.org/wiki/Parapsychological_Association',
      'Parapsychological Association, eigene Seite | https://parapsych.org/',
    ],
    alteNamen: [
      'PA — Parapsychological Association',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6e/Mr._Zirkle_and_Miss_Ownbey_ESP_experiment.png/960px-Mr._Zirkle_and_Miss_Ownbey_ESP_experiment.png',
  ),
  KartenOrt(
    name: 'Farsight-Institut',
    badge: 'Farsight',
    founded: '1995 in Atlanta, Courtney Brown',
    influence: 'Fernwahrnehmung als Videoserie',
    description:
        'Courtney Brown lehrt Politik an der Emory-Universität. In seiner Freizeit gründete er ein Institut, in dem Menschen Orte, vergangene Ereignisse und andere Welten beschreiben, ohne das Ziel vorher zu kennen. Die Sitzungen laufen als bezahlte Filmreihe.\n\n1996 erzählte Brown im Radio, hinter dem Kometen Hale-Bopp fliege ein großes Objekt. Das Foto, auf das sich solche Meldungen stützten, erwies sich als Fälschung. Sein Kollege Scott Lilienfeld warf ihm vor, seine Fähigkeiten keiner unabhängigen Prüfung auszusetzen. Überprüfen lassen sich viele der Aussagen nicht.',
    category: 'rv',
    land: 'USA',
    lat: 33.749,
    lng: -84.388,
    leute: [
      'Courtney Brown (Gründer)',
    ],
    quellen: [
      'Wikipedia (englisch): Courtney Brown (researcher) | https://en.wikipedia.org/wiki/Courtney_Brown_(social_scientist)',
      'Wikipedia (englisch): Courtney Brown (researcher) | https://en.wikipedia.org/wiki/Courtney_Brown_(social_scientist)',
      'Time Magazine 1997, der Mann hinter der Hale-Bopp-Geschichte | https://time.com/archive/6730620/the-man-who-spread-the-myth',
      'Europäische Südsternwarte, Vergleich der gefälschten Aufnahme (Archiv) | https://web.archive.org/web/20201113084139/http://www.eso.org/~ohainaut/Hale_Bopp/hb_ufo_tholen.html',
      'Farsight, eigene Seite | https://farsight.org/',
    ],
    alteNamen: [
      'Farsight Institute',
    ],
  ),
  KartenOrt(
    name: 'Internationaler Verband für Fernwahrnehmung',
    badge: 'IRVA',
    founded: '1999, frühere Mitarbeiter von Stargate',
    influence: 'Ausbildung und Regeln für Fernseher',
    description:
        'Als das Programm Stargate beendet war, gründeten frühere Mitarbeiter und Forscher diesen Verband. Er will Fernwahrnehmung lehren, Versuche fördern und Regeln für den Umgang mit zahlenden Kunden setzen. Zu den Gründern gehörten Russell Targ und Harold Puthoff vom SRI.\n\nAuf den Tagungen berichten auch Leute, die nach vermissten Dingen suchen oder Kurse vorhersagen wollen. Wer einen Kurs bucht, sollte wissen: Die staatliche Prüfung von 1995 fand keinen Fall, in dem das Verfahren allein eine brauchbare Antwort geliefert hatte.',
    category: 'rv',
    land: 'USA',
    lat: 30.267,
    lng: -97.743,
    leute: [
      'Russell Targ (Mitgründer)',
      'Harold Puthoff (Mitgründer)',
      'Paul H. Smith (früher Armee-Einheit)',
    ],
    quellen: [
      'Wikipedia: Remote Viewing | https://de.wikipedia.org/wiki/Fernwahrnehmung',
      'IRVA, eigene Seite | https://www.irva.org/',
    ],
    alteNamen: [
      'IRVA — International Remote Viewing Association',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7d/Russell_Targ%2C_physicist.jpg/960px-Russell_Targ%2C_physicist.jpg',
  ),
  KartenOrt(
    name: 'Roswell',
    badge: 'Roswell',
    founded: 'Sommer 1947, New Mexico',
    influence: 'Der bekannteste UFO-Fall',
    description:
        'Der Farmer Mac Brazel fand Folie, Stäbe und Klebeband auf seinem Land. Am 8. Juli 1947 meldete der Luftwaffenstützpunkt Roswell, man habe eine „fliegende Scheibe“ geborgen. Noch am selben Tag hieß es, es sei ein Wetterballon gewesen. Danach war 30 Jahre Ruhe.\n\n1978 sagte Major Jesse Marcel, das Material sei nicht von dieser Welt gewesen. 1994 erklärte die Luftwaffe, es habe sich um das geheime Projekt Mogul gehandelt. Das waren Ballonketten, die sowjetische Atomtests abhören sollten. Es gab also tatsächlich eine Vertuschung. Ob sie einen Spionageballon oder etwas anderes verbarg, darüber wird bis heute gestritten.',
    category: 'ufo',
    land: 'USA',
    lat: 33.396,
    lng: -104.524,
    leute: [
      'Mac Brazel (Finder)',
      'Jesse Marcel (Offizier in Roswell)',
      'Stanton Friedman (Forscher)',
    ],
    quellen: [
      'Wikipedia: Roswell-Zwischenfall | https://de.wikipedia.org/wiki/Roswell-Zwischenfall',
      'FBI-Archiv, Fernschreiben vom 8. Juli 1947 | https://vault.fbi.gov/Roswell%20UFO',
    ],
    videos: [
      'XxcaSXp_sQQ',
      'OYmUsgbR3WQ',
    ],
    alteNamen: [
      'Roswell Incident Site',
    ],
    auch: [
      'materie|Roswell UFO Crash - New Mexico',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9e/Ramey-dubose-debris.jpg/960px-Ramey-dubose-debris.jpg',
  ),
  KartenOrt(
    name: 'Area 51',
    badge: 'Groom Lake',
    founded: '1955 als Testplatz für das Spionageflugzeug U-2',
    influence: 'Geheime Flugzeuge und viele Erzählungen',
    description:
        'In der Wüste von Nevada testete die CIA ab 1955 die U-2, später flogen hier Tarnkappenflugzeuge. Piloten sahen Lichter in Höhen, in denen es nach damaligem Wissen keine Flugzeuge gab. Die CIA schrieb später, dass ein Teil der UFO-Meldungen jener Jahre darauf zurückging.\n\n1989 erzählte Bob Lazar im Fernsehen, er habe in der Nähe an außerirdischen Antrieben gearbeitet. Für seine Angaben über sein Studium fanden sich keine Belege. Erst 2013 gab die CIA zu, dass es die Anlage überhaupt gibt. Besucher kommen nur bis zu den Warnschildern.',
    category: 'ufo',
    land: 'USA',
    lat: 37.235,
    lng: -115.811,
    leute: [
      'Bob Lazar',
    ],
    quellen: [
      'Wikipedia: Area 51 | https://de.wikipedia.org/wiki/Area_51',
      'National Security Archive, die freigegebenen CIA-Seiten | https://nsarchive2.gwu.edu/NSAEBB/NSAEBB434/',
    ],
    videos: [
      'XxcaSXp_sQQ',
    ],
    alteNamen: [
      'Area 51 / Groom Lake',
    ],
    auch: [
      'materie|Area 51 Gründung - Nevada',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/28/Area51_Tikaboo_Peak_07.2008.jpg/960px-Area51_Tikaboo_Peak_07.2008.jpg',
  ),
  KartenOrt(
    name: 'AATIP, das UFO-Programm des Pentagons',
    badge: 'AATIP',
    founded: '2007 bis 2012, 22 Millionen Dollar',
    influence: 'Unbekannte Objekte am Himmel',
    description:
        'Senator Harry Reid setzte 2007 durch, dass das Verteidigungsministerium Geld für die Untersuchung unbekannter Flugobjekte bekam. Der Auftrag ging an die Firma des Unternehmers Robert Bigelow. Öffentlich wurde das erst im Dezember 2017 durch die New York Times.\n\nDazu erschienen Aufnahmen von Kampfpiloten, darunter das „Tic Tac“ von 2004. 2020 gab das Pentagon drei dieser Videos amtlich frei. Luis Elizondo sagt, er habe das Programm geleitet. Das Ministerium widersprach dem zeitweise. Was auf den Videos zu sehen ist, gilt amtlich bis heute als nicht eindeutig geklärt.',
    category: 'ufo',
    land: 'USA',
    lat: 38.871,
    lng: -77.056,
    leute: [
      'Harry Reid (Senator)',
      'Luis Elizondo',
      'David Fravor (Pilot, sah das „Tic Tac“)',
    ],
    quellen: [
      'Wikipedia (englisch): Advanced Aerospace Threat Identification Program | https://en.wikipedia.org/wiki/Advanced_Aerospace_Threat_Identification_Program',
      'US-Verteidigungsministerium zur Freigabe der Videos | https://www.defense.gov/News/Releases/Release/Article/2165713/statement-by-the-department-of-defense-on-the-release-of-historical-navy-videos/',
    ],
    videos: [
      'MbSsuCIlEHY',
      'aUWBKT4lWck',
    ],
    alteNamen: [
      'AATIP / AAWSAP — Pentagon UAP-Programme',
    ],
    auch: [
      'materie|Pentagon UFO Videos veröffentlicht',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2a/The_Pentagon%2C_Headquarters_of_the_US_Department_of_Defense_%28cropped2%29.jpg/960px-The_Pentagon%2C_Headquarters_of_the_US_Department_of_Defense_%28cropped2%29.jpg',
  ),
  KartenOrt(
    name: 'AARO, heutige UFO-Stelle der USA',
    badge: 'AARO',
    founded: 'Juli 2022 im Pentagon',
    influence: 'Meldungen aus Militär und Luftfahrt',
    description:
        'Seit 2022 sammelt dieses Büro Meldungen über unbekannte Objekte in der Luft, im Wasser und im All. Die meisten lassen sich erklären: Ballons, Drohnen, Vögel, Satelliten. Ein kleiner Teil bleibt offen, meist weil die Daten nicht reichen.\n\nIm März 2024 erschien ein Bericht über alle US-Untersuchungen seit 1945. Darin heißt es, man habe keinen Beleg für außerirdische Technik gefunden. Der frühere Geheimdienstmann David Grusch hatte 2023 vor dem Kongress unter Eid das Gegenteil gesagt. Er berief sich auf Kollegen und durfte Einzelheiten nur hinter verschlossenen Türen nennen.',
    category: 'ufo',
    land: 'USA',
    lat: 38.8735,
    lng: -77.0530,
    leute: [
      'Sean Kirkpatrick (erster Leiter)',
      'Jon Kosloski (heutiger Leiter)',
    ],
    quellen: [
      'Wikipedia (englisch): All-domain Anomaly Resolution Office | https://en.wikipedia.org/wiki/All-domain_Anomaly_Resolution_Office',
      'AARO, eigene Seite mit Fällen | https://www.aaro.mil/',
    ],
    alteNamen: [
      'AARO — All-Domain Anomaly Resolution Office',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1c/Jon_T._Kosloski.jpg/960px-Jon_T._Kosloski.jpg',
  ),
  KartenOrt(
    name: 'MUFON',
    badge: 'MUFON',
    founded: '30. Mai 1969 in Quincy, Illinois',
    influence: 'Freiwillige untersuchen UFO-Meldungen',
    description:
        'Wer in den USA etwas Seltsames am Himmel sieht, kann es hier melden. Freiwillige mit eigener Ausbildung besuchen Zeugen, messen nach und legen den Fall in einer Datenbank ab. Rund 4000 Menschen machen mit, es gibt auch Gruppen in anderen Ländern.\n\nViele Meldungen klären die Helfer selbst auf, etwa als Flugzeug oder Planet. Andere bleiben liegen. Kritiker wünschen sich strengere Prüfung, Anhänger schätzen, dass überhaupt jemand zuhört. In Deutschland arbeitet ein eigener Verein mit Wissenschaftlern, der früher MUFON-CES hieß.',
    category: 'ufo',
    land: 'USA',
    lat: 39.110,
    lng: -84.515,
    quellen: [
      'Wikipedia: Mutual UFO Network | https://de.wikipedia.org/wiki/Mutual_UFO_Network',
      'MUFON, eigene Seite | https://mufon.com/',
    ],
    alteNamen: [
      'MUFON HQ',
    ],
  ),
  KartenOrt(
    name: 'Zentrum für UFO-Studien',
    badge: 'CUFOS',
    founded: '1973 bei Chicago, J. Allen Hynek',
    influence: 'Der Astronom, der seine Meinung änderte',
    description:
        'J. Allen Hynek beriet zwanzig Jahre lang die US-Luftwaffe. Er sollte UFO-Meldungen erklären und tat das oft: Venus, Wetterballon, Sumpfgas. Mit der Zeit störte ihn, dass einige gut beobachtete Fälle einfach abgelegt wurden.\n\n1973 gründete er ein eigenes Zentrum. Von ihm stammt die Einteilung der „nahen Begegnungen“: gesehen, Spuren hinterlassen, Wesen gesehen. Steven Spielberg machte daraus 1977 einen Filmtitel, Hynek ist darin kurz zu sehen. Das Archiv mit vielen Tausend Fällen gibt es noch.',
    category: 'ufo',
    land: 'USA',
    lat: 41.901,
    lng: -87.628,
    leute: [
      'J. Allen Hynek (Gründer)',
      'Jacques Vallée (Weggefährte)',
    ],
    quellen: [
      'Wikipedia (englisch): Center for UFO Studies | https://en.wikipedia.org/wiki/Center_for_UFO_Studies',
      'CUFOS, eigene Seite | https://cufos.org/',
    ],
    alteNamen: [
      'CUFOS — J. Allen Hynek Center',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c3/Allen_Hynek_Jacques_Vallee_1.jpg/960px-Allen_Hynek_Jacques_Vallee_1.jpg',
  ),
  KartenOrt(
    name: 'Skinwalker-Ranch',
    badge: 'Skinwalker',
    founded: 'Berichte ab 1994, Untersuchungen ab 1996',
    influence: 'Lichter, Tiere, Messgeräte',
    description:
        'Die Familie Sherman kaufte 1994 eine Ranch in Utah und erzählte zwei Jahre später von Lichtern, riesigen Wölfen und verstümmelten Rindern. Der Unternehmer Robert Bigelow übernahm das Land und ließ Wissenschaftler jahrelang wachen. Ein eindeutiger Beweis gelang ihnen nicht.\n\nÜber Bigelow kam die Ranch in das UFO-Programm des Pentagons. Seit 2016 gehört sie Brandon Fugal, seit 2020 läuft eine Fernsehserie mit Raketen und Messgeräten. Der Name kommt aus Erzählungen der Navajo über Hexer in Tiergestalt. Das Gelände selbst ist gesperrt.',
    category: 'ufo',
    land: 'USA',
    lat: 40.252,
    lng: -109.879,
    leute: [
      'Robert Bigelow (Besitzer 1996 bis 2016)',
      'Brandon Fugal (heutiger Besitzer)',
      'Colm Kelleher (leitete die ersten Untersuchungen)',
    ],
    quellen: [
      'Wikipedia: Skinwalker Ranch | https://de.wikipedia.org/wiki/Skinwalker_Ranch',
    ],
    videos: [
      '8C75UOxq0Hg',
    ],
    alteNamen: [
      'Skinwalker Ranch',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4f/Skinwalker_Ranch_%2810393732103%29.jpg/960px-Skinwalker_Ranch_%2810393732103%29.jpg',
  ),
  KartenOrt(
    name: 'Wald von Rendlesham',
    badge: 'Rendlesham',
    founded: '26. und 28. Dezember 1980',
    influence: 'Englands bekanntester UFO-Fall',
    description:
        'Nach Weihnachten 1980 sahen US-Soldaten Lichter in einem Wald an der englischen Ostküste. Zwei Nächte später ging Oberstleutnant Charles Halt selbst hinein. Er nahm seine Suche auf Tonband auf und schrieb danach einen kurzen Bericht an das Ministerium. Beides kannst du heute anhören und nachlesen.\n\nJames Penniston sagte später, er habe ein dreieckiges Fluggerät berührt. Der Astronom Ian Ridpath zeigte, dass in derselben Blickrichtung ein Leuchtturm blinkt und in jener Nacht ein heller Meteor fiel. Halt hält dagegen, er habe den Leuchtturm gekannt.',
    category: 'ufo',
    land: 'Großbritannien',
    lat: 52.090,
    lng: 1.460,
    leute: [
      'Charles Halt (Offizier)',
      'James Penniston (Zeuge)',
      'Ian Ridpath (Astronom)',
    ],
    quellen: [
      'Wikipedia: Rendlesham-Forest-Zwischenfall | https://de.wikipedia.org/wiki/Rendlesham-Forest-Zwischenfall',
      'Ian Ridpath, alle Unterlagen zum Fall | https://web.archive.org/web/2024/http://www.ianridpath.com/ufo/rendlesham.html',
    ],
    videos: [
      'wHaWVkXOET4',
    ],
    alteNamen: [
      'Rendlesham Forest',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c6/RAF_Woodbridge_East_Gate.jpg/960px-RAF_Woodbridge_East_Gate.jpg',
  ),
  KartenOrt(
    name: 'Göbekli Tepe',
    badge: 'Göbekli Tepe',
    founded: 'um 9500 v. Chr., Grabung ab 1995',
    influence: 'Bauten vor dem Ackerbau',
    description:
        'Klaus Schmidt erkannte 1994, dass die Steine auf diesem Hügel bearbeitete Pfeiler sind. Sie sind bis zu fünfeinhalb Meter hoch, tragen Reliefs von Füchsen, Schlangen und Geiern und wurden von Menschen aufgestellt, die noch jagten und sammelten. Schmidt sah darin ein Heiligtum.\n\nInzwischen fanden Forscher Wohnbauten und Zisternen. Vielleicht lebten hier also doch Menschen dauerhaft. Freigelegt ist nur ein kleiner Teil. Die ausführliche Geschichte mit allen Deutungen findest du auf der Karte der Materie.',
    category: 'archaeology',
    land: 'Türkei',
    lat: 37.223,
    lng: 38.922,
    leute: [
      'Klaus Schmidt (Ausgräber)',
    ],
    quellen: [
      'Wikipedia: Göbekli Tepe | https://de.wikipedia.org/wiki/G%C3%B6bekli_Tepe',
      'Deutsches Archäologisches Institut zum Projekt | https://tepetelegrams.wordpress.com/',
    ],
    videos: [
      'z2k5A7W0gAQ',
    ],
    auch: [
      'energie|Göbekli Tepe',
      'materie|Göbekli Tepe - Ältester Tempel',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d5/G%C3%B6bekli_Tepe%2C_Urfa.jpg/960px-G%C3%B6bekli_Tepe%2C_Urfa.jpg',
  ),
  KartenOrt(
    name: 'Karahan Tepe',
    badge: 'Karahan Tepe',
    founded: 'entdeckt 1997, Grabung ab 2019',
    influence: 'Schwesterort von Göbekli Tepe',
    description:
        'Gut eine Autostunde von Göbekli Tepe entfernt liegt ein zweiter Hügel voller T-Pfeiler, über 250 hat man schon gezählt. Hier haben die Erbauer ganze Räume in den Fels gehauen. In einem stehen mehrere Pfeiler dicht beieinander, und aus der Wand schaut ein Kopf mit Schlangenhals auf sie herab.\n\n2023 kam eine über zwei Meter große sitzende Männerfigur ans Licht. Der Ausgräber Necmi Karul sieht ein Netz von Siedlungen, in denen Menschen vor über 11.000 Jahren sesshaft wurden. Nur ein kleiner Teil ist ausgegraben, es kommt also noch viel.',
    category: 'archaeology',
    land: 'Türkei',
    lat: 37.115,
    lng: 39.297,
    leute: [
      'Necmi Karul (Grabungsleiter)',
    ],
    quellen: [
      'Wikipedia: Karahan Tepe | https://de.wikipedia.org/wiki/Karahan_Tepe',
      'Wikipedia (englisch): Karahan Tepe | https://en.wikipedia.org/wiki/Karahan_Tepe',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2f/Karahantepe1.jpg/960px-Karahantepe1.jpg',
  ),
  KartenOrt(
    name: 'Gunung Padang',
    badge: 'Gunung Padang',
    founded: 'Terrassen wohl aus den letzten gut 2000 Jahren',
    influence: 'Steinterrassen auf einem Vulkanhügel',
    description:
        'Fünf Terrassen aus Basaltsäulen liegen auf einem Hügel in Westjava. Für die Menschen der Gegend ist der Ort heilig. Der Geologe Danny Hilman Natawidjaja untersuchte den Boden mit Radar und Bohrungen. 2023 schrieb er, unter den Terrassen stecke eine Pyramide, deren älteste Teile bis zu 27.000 Jahre alt seien.\n\nDie Fachzeitschrift zog den Aufsatz im März 2024 zurück. Begründung: Die Bodenproben seien alt, aber nichts zeige, dass Menschen dort gebaut hätten. Das Team widersprach. Bekannt wurde der Streit durch Graham Hancocks Fernsehserie.',
    category: 'archaeology',
    land: 'Indonesien',
    lat: -6.994,
    lng: 107.057,
    leute: [
      'Danny Hilman Natawidjaja (Geologe)',
      'Graham Hancock (Autor)',
    ],
    quellen: [
      'Wikipedia: Gunung Padang | https://de.wikipedia.org/wiki/Gunung_Padang',
      'Archaeological Prospection, Rücknahme des Aufsatzes | https://onlinelibrary.wiley.com/doi/10.1002/arp.1932',
      'Wikipedia (englisch): Gunung Padang | https://en.wikipedia.org/wiki/Gunung_Padang',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c8/Situs_Megalitikum_Gunung_Padang_Cianjur.jpg/960px-Situs_Megalitikum_Gunung_Padang_Cianjur.jpg',
  ),
  KartenOrt(
    name: 'Yonaguni',
    badge: 'Yonaguni',
    founded: '1980er-Jahre, entdeckt vom Taucher Kihachiro Aratake',
    influence: 'Stufen unter dem Meer',
    description:
        'Vor Japans westlichster Insel liegt ein Felsblock unter Wasser, so lang wie zwei Fußballfelder. Er hat breite Stufen, gerade Kanten und rechte Winkel. Der Meeresgeologe Masaaki Kimura sieht darin ein Bauwerk, das beim Anstieg des Meeres unterging.\n\nRobert Schoch tauchte ebenfalls dort. Er hält den Fels für Natur, weil dieser Sandstein von selbst in geraden Platten bricht, und vermutet höchstens kleine Bearbeitungen. Werkzeuge oder Inschriften, denen alle zustimmen, gibt es nicht. Taucher können sich den Ort selbst ansehen, die Strömung ist stark.',
    category: 'archaeology',
    land: 'Japan',
    lat: 24.435,
    lng: 122.940,
    leute: [
      'Kihachiro Aratake (Entdecker)',
      'Masaaki Kimura (Geologe)',
      'Robert Schoch (Geologe)',
    ],
    quellen: [
      'Wikipedia: Yonaguni-Monument | https://de.wikipedia.org/wiki/Yonaguni-Monument',
    ],
    videos: [
      'iXTBrwax4bY',
    ],
    alteNamen: [
      'Yonaguni Monument',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e6/Yonaguni_Monument_Terraces_midpart_NWW.jpg/960px-Yonaguni_Monument_Terraces_midpart_NWW.jpg',
  ),
  KartenOrt(
    name: 'Große Sphinx',
    badge: 'Sphinx',
    founded: 'meist König Chephren zugeschrieben, um 2500 v. Chr.',
    influence: 'Wie alt ist sie wirklich?',
    description:
        'Die Sphinx wurde aus dem Fels gehauen, der stehen blieb, als man rundherum Steine brach. Eine Inschrift mit dem Namen des Bauherrn fehlt. Archäologen schreiben sie Chephren zu, weil sein Tempel direkt daneben liegt und aus denselben Steinschichten besteht.\n\nDer Geologe Robert Schoch sieht an den Wänden der Grube Spuren von starkem Regen. So viel regnete es dort zuletzt lange vor den Pharaonen, also müsse die Sphinx Jahrtausende älter sein. Andere Geologen erklären die Spuren mit Salz, Feuchtigkeit und weichem Gestein. Es fehlen auch Funde einer Kultur, die so früh gebaut haben könnte.',
    category: 'archaeology',
    land: 'Ägypten',
    lat: 29.975,
    lng: 31.138,
    leute: [
      'Robert Schoch (Geologe)',
      'John Anthony West (Autor)',
      'Mark Lehner (Archäologe)',
    ],
    quellen: [
      'Wikipedia: Große Sphinx von Gizeh | https://de.wikipedia.org/wiki/Gro%C3%9Fe_Sphinx_von_Gizeh',
    ],
    videos: [
      'h2ZlNl1xWNk',
      'J4uGfvGe5zk',
    ],
    alteNamen: [
      'Sphinx von Gizeh',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/42/Sphinx_with_the_third_pyramid.jpg/960px-Sphinx_with_the_third_pyramid.jpg',
  ),
  KartenOrt(
    name: 'Gizeh und seine offenen Fragen',
    badge: 'Gizeh',
    founded: 'um 2600 v. Chr., Durchleuchtung seit 2015',
    influence: 'Verborgene Räume in der Cheops-Pyramide',
    description:
        'Die Cheops-Pyramide bestand aus über zwei Millionen Blöcken. 2017 fanden Forscher mithilfe von Teilchen aus dem Weltall einen Hohlraum über der Großen Galerie, mindestens 30 Meter lang. Wozu er da ist, weiß niemand. 2023 filmten sie mit einer dünnen Kamera einen neun Meter langen Gang hinter dem Eingang.\n\nWie gebaut wurde, ist zum Teil bekannt: In Wadi al-Dscharf lag das Tagebuch des Aufsehers Merer, der Kalksteine per Schiff nach Gizeh brachte. Offen bleibt, wie die Rampen aussahen. Im März 2025 meldete ein italienisches Team riesige Säulen unter der Chephren-Pyramide. Fachleute bezweifeln, dass ihr Radar so tief schauen kann.',
    category: 'archaeology',
    land: 'Ägypten',
    lat: 29.979,
    lng: 31.134,
    punkte: [
      'Daten und Deutungen zum Bau findest du auch auf der Karte der Materie.',
    ],
    leute: [
      'Kunihiro Morishima (Myonen-Messung)',
      'Mehdi Tayoubi (ScanPyramids)',
      'Zahi Hawass (Archäologe)',
    ],
    quellen: [
      'Wikipedia: Cheops-Pyramide | https://de.wikipedia.org/wiki/Cheops-Pyramide',
      'Nature, der große Hohlraum (2017) | https://www.nature.com/articles/nature24647',
      'Nature Communications, der Gang hinter dem Eingang (2023) | https://www.nature.com/articles/s41467-023-36351-0',
      'Wikipedia (englisch): Great Pyramid of Giza | https://en.wikipedia.org/wiki/Great_Pyramid_of_Giza',
    ],
    videos: [
      'kxqRiEYARRU',
    ],
    alteNamen: [
      'Cheops-Pyramide Innenkammern',
    ],
    auch: [
      'energie|Pyramiden von Gizeh',
      'materie|Große Pyramide von Gizeh',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/59/Grande-galerie.jpg/960px-Grande-galerie.jpg',
  ),
  KartenOrt(
    name: 'Stonehenge',
    badge: 'Stonehenge',
    founded: 'etwa 3000 bis 1500 v. Chr.',
    influence: 'Steinkreis und Sonnenlauf',
    description:
        'Am längsten Tag des Jahres geht die Sonne über der Achse des Steinkreises auf, am kürzesten geht sie auf der Gegenseite unter. Die kleineren Blausteine holten die Erbauer aus Wales, über 200 Kilometer weit. 2024 zeigte eine Untersuchung, dass der sechs Tonnen schwere Altarstein sogar aus dem Nordosten Schottlands kommt.\n\nVerbrannte Knochen im Kreis sprechen für einen Ort der Toten, der Sonnenlauf für ein Fest im Jahreskreis. Ausführlich mit allen Deutungen steht Stonehenge auf der Karte der Materie.',
    category: 'archaeology',
    land: 'Großbritannien',
    lat: 51.179,
    lng: -1.826,
    leute: [
      'Michael Parker Pearson (Archäologe)',
    ],
    quellen: [
      'Wikipedia: Stonehenge | https://de.wikipedia.org/wiki/Stonehenge',
      'Nature, Herkunft des Altarsteins (2024) | https://www.nature.com/articles/s41586-024-07652-1',
    ],
    videos: [
      'V0rXi0hMDyU',
      '-R6R3L6nGWQ',
    ],
    auch: [
      'energie|Stonehenge',
      'materie|Stonehenge Megalithen',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3c/Stonehenge2007_07_30.jpg/960px-Stonehenge2007_07_30.jpg',
  ),
  KartenOrt(
    name: 'Machu Picchu',
    badge: 'Machu Picchu',
    founded: 'um 1450, Inka-Herrscher Pachacútec',
    influence: 'Stadt in den Wolken',
    description:
        'Auf einem Bergrücken über dem Urubamba passen Steine ohne Mörtel so genau zusammen, dass sie Erdbeben überstehen. Rund hundert Jahre nach dem Bau war der Ort verlassen. Bauern aus der Gegend kannten ihn weiter. Hiram Bingham machte ihn 1911 in aller Welt bekannt, gefunden hat er ihn nicht als Erster.\n\nWozu Machu Picchu diente, steht in keiner alten Quelle eindeutig. Viele Forscher halten es für einen Landsitz des Herrschers. Was Menschen dort heute spirituell suchen, liest du auf der Karte der Energie.',
    category: 'archaeology',
    land: 'Peru',
    lat: -13.163,
    lng: -72.545,
    leute: [
      'Pachacútec (Inka-Herrscher)',
      'Hiram Bingham (Entdecker für die Außenwelt)',
    ],
    quellen: [
      'Wikipedia: Machu Picchu | https://de.wikipedia.org/wiki/Machu_Picchu',
    ],
    videos: [
      'yZOkPbVtEs4',
      'nXYyj5Katak',
    ],
    auch: [
      'energie|Machu Picchu',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bb/Machu_Picchu%2C_2023_%28012%29.jpg/960px-Machu_Picchu%2C_2023_%28012%29.jpg',
  ),
  KartenOrt(
    name: 'Puma Punku',
    badge: 'Puma Punku',
    founded: 'nach 536 n. Chr., Kultur von Tiwanaku',
    influence: 'Steinblöcke mit scharfen Kanten',
    description:
        'Auf fast 4000 Metern Höhe liegen Blöcke aus Andesit und Sandstein, die wie Bauteile aus einer Serie wirken. Der größte wiegt rund 130 Tonnen. Holzkohle aus der untersten Erdschicht ergab ein Alter von etwa 1500 Jahren.\n\nErich von Däniken sah hier fremde Besucher am Werk. Forscher haben Steine aus dem 3D-Drucker zusammengesetzt und gezeigt, dass die Teile nach festen Maßen gearbeitet wurden. Den ausführlichen Eintrag findest du auf der Karte der Materie.',
    category: 'archaeology',
    land: 'Bolivien',
    lat: -16.561,
    lng: -68.679,
    quellen: [
      'Wikipedia: Pumapunku | https://de.wikipedia.org/wiki/Pumapunku',
      'Wikipedia (englisch): Pumapunku | https://en.wikipedia.org/wiki/Pumapunku',
    ],
    auch: [
      'materie|Puma Punku - Bolivien',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e3/Puma_Punku_H_profile_wall.JPG/960px-Puma_Punku_H_profile_wall.JPG',
  ),
  KartenOrt(
    name: 'Nazca-Linien',
    badge: 'Nazca',
    founded: 'etwa 500 v. Chr. bis 500 n. Chr.',
    influence: 'Riesenbilder in der Wüste',
    description:
        'In der Wüste an der Südküste Perus haben Menschen dunkle Steine zur Seite geräumt, bis heller Boden sichtbar wurde. So entstanden kilometerlange Linien, ein Kolibri, ein Affe, eine Spinne. Maria Reiche, eine Lehrerin aus Dresden, vermaß sie jahrzehntelang und rettete sie vor der Zerstörung.\n\n2024 fanden japanische Forscher mit künstlicher Intelligenz 303 weitere Figuren. Viele davon liegen an Fußwegen und lassen sich vom Boden aus erkennen. Das spricht für Wege, auf denen man ging und betete. Mehr dazu auf der Karte der Materie.',
    category: 'archaeology',
    land: 'Peru',
    lat: -14.692,
    lng: -75.130,
    leute: [
      'Maria Reiche (Forscherin aus Dresden)',
    ],
    quellen: [
      'Wikipedia: Nazca-Linien | https://de.wikipedia.org/wiki/Nazca-Linien',
      'PNAS, die neuen Figuren (2024) | https://www.pnas.org/doi/10.1073/pnas.2407652121',
    ],
    videos: [
      'p8LnkEf_Fq8',
    ],
    auch: [
      'energie|Nazca-Linien',
      'materie|Nazca-Linien - Peru',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f7/L%C3%ADneas_de_Nazca%2C_Nazca%2C_Per%C3%BA%2C_2015-07-29%2C_DD_49.JPG/960px-L%C3%ADneas_de_Nazca%2C_Nazca%2C_Per%C3%BA%2C_2015-07-29%2C_DD_49.JPG',
  ),
  KartenOrt(
    name: 'Osterinsel',
    badge: 'Rapa Nui',
    founded: 'Besiedlung etwa um 1200 n. Chr.',
    influence: 'Fast 900 Steinfiguren',
    description:
        'Auf der abgelegenen Insel im Pazifik stehen fast 900 Moai. Die Rapanui erzählen, die Figuren seien zu ihren Plätzen gegangen. Versuche zeigen, wie das gemeint sein kann: Mit Seilen lässt sich eine aufrechte Figur Schritt für Schritt vorwärts wackeln.\n\nLange hieß es, die Bewohner hätten ihre Insel selbst zugrunde gerichtet. Untersuchungen alten Erbguts von 2024 fanden keinen Zusammenbruch vor der Ankunft der Europäer. Den größten Schaden brachten Sklavenjäger und Krankheiten im 19. Jahrhundert. Mehr auf der Karte der Materie.',
    category: 'archaeology',
    land: 'Chile',
    lat: -27.117,
    lng: -109.367,
    leute: [
      'Terry Hunt und Carl Lipo (Versuche mit „gehenden“ Figuren)',
    ],
    quellen: [
      'Wikipedia: Osterinsel | https://de.wikipedia.org/wiki/Osterinsel',
      'Nature, Erbgut der Rapanui (2024) | https://www.nature.com/articles/s41586-024-07881-4',
    ],
    videos: [
      'BzkkFM97K-s',
    ],
    alteNamen: [
      'Easter Island / Rapa Nui',
    ],
    auch: [
      'materie|Osterinsel Moai - Rapa Nui',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/50/AhuTongariki.JPG/960px-AhuTongariki.JPG',
  ),
  KartenOrt(
    name: 'Newgrange',
    badge: 'Newgrange',
    founded: 'um 3150 v. Chr.',
    influence: 'Licht zur Wintersonnenwende',
    description:
        'Über dem Eingang dieses Grabhügels am Fluss Boyne gibt es eine kleine Öffnung. Nur an den Tagen um die Wintersonnenwende fällt dort das Licht der aufgehenden Sonne hindurch, wandert den 19 Meter langen Gang entlang und erhellt für etwa 17 Minuten die Kammer im Inneren.\n\nDer Hügel ist älter als Stonehenge und die Pyramiden. Auf den Steinen sind Spiralen eingeritzt, deren Bedeutung niemand mehr kennt. Wer im Dezember dabei sein will, nimmt an einer Verlosung teil. Den Lichteinfall entdeckte der Ausgräber Michael O’Kelly 1967 wieder.',
    category: 'archaeology',
    land: 'Irland',
    lat: 53.694,
    lng: -6.475,
    leute: [
      'Michael O’Kelly (Ausgräber)',
    ],
    quellen: [
      'Wikipedia: Newgrange | https://de.wikipedia.org/wiki/Newgrange',
      'Newgrange, Seite mit der Verlosung | https://www.newgrange.com/',
    ],
    auch: [
      'energie|Newgrange',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/Irelands_history.jpg/960px-Irelands_history.jpg',
  ),
  KartenOrt(
    name: 'Khirigsuur-Gräber der Mongolei',
    badge: 'Khirigsuur',
    founded: 'Bronzezeit, etwa 1500 bis 700 v. Chr.',
    influence: 'Steinkreise für Tote und Pferde',
    description:
        'In den Steppen der Mongolei liegen Tausende Steinhügel, umgeben von runden oder eckigen Steinringen. Im Hügel liegt ein Mensch. In kleineren Steinhaufen ringsum fand man Köpfe von Pferden, bei großen Anlagen Hunderte. Oft stehen Hirschsteine in der Nähe, das sind Stelen mit fliegenden Hirschen.\n\nForscher schließen daraus auf große Feste, zu denen viele Familien kamen. Die Anlagen richten sich häufig nach Osten oder Südosten, also zum Sonnenaufgang. Der Punkt auf der Karte steht für die vielen Fundorte in der Mitte des Landes.',
    category: 'archaeology',
    land: 'Mongolei',
    lat: 47.0,
    lng: 102.0,
    quellen: [
      'Wikipedia (englisch): Khirigsuur | https://en.wikipedia.org/wiki/Khirigsuur',
      'UNESCO, Hirschsteine und Stätten der Bronzezeit | https://whc.unesco.org/en/list/1621/',
    ],
    alteNamen: [
      'Gobi-Khirgisuur Komplex',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4c/Bronze_Age_burial_mound_in_northern_Mongolia_near_Jargalant.jpg/960px-Bronze_Age_burial_mound_in_northern_Mongolia_near_Jargalant.jpg',
  ),
  KartenOrt(
    name: 'Steinkreise von Mpumalanga',
    badge: 'Mpumalanga',
    founded: 'Siedlungen der Bokoni ab etwa dem 16. Jahrhundert',
    influence: 'Tausende Mauerringe',
    description:
        'An den Hängen im Osten Südafrikas ziehen sich Steinringe, Wege und Terrassen über viele Kilometer. Archäologen erkennen darin Höfe, Viehgehege und Felder der Bokoni, die hier bis ins 19. Jahrhundert lebten.\n\nMichael Tellinger erzählt eine andere Geschichte. Einen einzelnen Steinkreis nennt er „Adams Kalender“ und hält ihn für mindestens 75.000 Jahre alt, gebaut von Arbeitern der Anunnaki. Er stützt sich auf den Stand der Sterne. Eine Untersuchung des Bodens, die dieses Alter zeigt, gibt es nicht. Das Bild zeigt die geschützten Ruinen von Blaauboschkraal.',
    category: 'archaeology',
    land: 'Südafrika',
    lat: -25.683,
    lng: 30.500,
    leute: [
      'Michael Tellinger (Autor)',
    ],
    quellen: [
      'Wikipedia (englisch): Blaauboschkraal stone ruins | https://en.wikipedia.org/wiki/Blaauboschkraal_stone_ruins',
    ],
    akten: [
      'verborgene_religion_anunnaki',
    ],
    alteNamen: [
      'Adam\'s Calendar Südafrika',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cf/Bauwboschkraal_Stone_Ruins_30-April_2023.jpg/960px-Bauwboschkraal_Stone_Ruins_30-April_2023.jpg',
  ),
  KartenOrt(
    name: 'Q’ero in den Anden',
    badge: 'Q’ero',
    founded: 'bekannt seit einer Forschungsreise von 1955',
    influence: 'Ein Volk, das sich auf die Inka beruft',
    description:
        'Hoch in den Bergen östlich von Cusco leben die Q’ero von Kartoffeln, Lamas und Alpakas. Bis 1963 gehörte ihr Land einem Großgrundbesitzer. 1955 schrieb ein Forscher ihre Erzählung von Inkarrí auf, dem König, der eines Tages zurückkehrt.\n\nIhre Weisen, die Paqo, danken der Erde mit kleinen Gaben aus Kokablättern, Süßem und Wolle. Viele Suchende aus Europa und den USA reisen deshalb zu ihnen. Das bringt Geld in arme Dörfer, verändert aber auch die Bräuche. Ihre Webmuster tragen die Geschichte des Volkes weiter.',
    category: 'tradition',
    land: 'Peru',
    lat: -13.5,
    lng: -71.5,
    quellen: [
      'Wikipedia (englisch): Q\'ero | https://en.wikipedia.org/wiki/Q%27ero',
    ],
    alteNamen: [
      'Heart of the Andes — Q\'ero',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dd/Ausangate.jpg/960px-Ausangate.jpg',
  ),
  KartenOrt(
    name: 'Hopi',
    badge: 'Hopi',
    founded: 'Dörfer auf den Mesas seit etwa 900 Jahren',
    influence: 'Vier Welten und ein Auftrag',
    description:
        'Die Hopi leben auf drei Felsplateaus in Arizona. Das Dorf Oraibi gilt als einer der ältesten durchgehend bewohnten Orte der USA. Nach ihrer Überlieferung gab es schon drei Welten, die untergingen, weil die Menschen das rechte Maß verloren. Wir leben in der vierten.\n\nBekannt wurden die „Prophezeiungen der Hopi“ durch Bücher und Reden ab den 1960er-Jahren. Sie handeln von einer Zeit der Reinigung und der Wahl zwischen zwei Wegen. Viele Hopi möchten nicht, dass Fremde ihre Zeremonien deuten oder fotografieren. Frag bei einem Besuch vorher nach.',
    category: 'tradition',
    land: 'USA',
    lat: 35.890,
    lng: -110.500,
    punkte: [
      'Auf dem Prophezeiungsfelsen bei Oraibi sind zwei Lebenswege eingeritzt.',
    ],
    quellen: [
      'Wikipedia: Hopi | https://de.wikipedia.org/wiki/Hopi',
      'Hopi-Kulturbüro, Hinweise für Besucher | https://www.hopi-nsn.gov/',
      'Wikipedia (englisch): Hopi mythology | https://en.wikipedia.org/wiki/Hopi_mythology',
    ],
    alteNamen: [
      'Hopi Reservation Arizona',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2d/Walpi_%28Hopi%29%2C_ca._1873-1881.jpg/960px-Walpi_%28Hopi%29%2C_ca._1873-1881.jpg',
  ),
  KartenOrt(
    name: 'Lakota in Pine Ridge',
    badge: 'Lakota',
    founded: 'Reservat seit 1889',
    influence: 'Heilige Berge und ein langer Streit',
    description:
        'Die Schwarzen Berge, auf Lakota Paha Sapa, sind für dieses Volk der Mittelpunkt der Welt. 1868 sicherte ein Vertrag ihnen das Land zu. Dann fand man Gold, und der Staat nahm es ihnen. 1980 sprach das Oberste Gericht eine Entschädigung zu. Die Lakota haben sie bis heute nicht angenommen, sie wollen das Land.\n\nIn Pine Ridge liegt auch Wounded Knee, wo die US-Armee 1890 Hunderte Menschen tötete, darunter viele Frauen und Kinder. Sonnentanz, Schwitzhütte und Visionssuche waren lange verboten und werden heute wieder gelebt.',
    category: 'tradition',
    land: 'USA',
    lat: 43.027,
    lng: -102.553,
    punkte: [
      'Das Bild zeigt Häuptling Little Wound mit seiner Familie.',
    ],
    quellen: [
      'Wikipedia: Pine Ridge Reservation | https://de.wikipedia.org/wiki/Pine_Ridge_Reservation',
    ],
    videos: [
      'X5ehGX9Pl64',
      'vRAXU5JYmcE',
    ],
    alteNamen: [
      'Lakota Pine Ridge',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/18/Chief_Little_Wound_and_Family.jpg/960px-Chief_Little_Wound_and_Family.jpg',
  ),
  KartenOrt(
    name: 'Schamanen am Chöwsgöl-See',
    badge: 'Tengrismus',
    founded: 'älter als der Buddhismus im Land',
    influence: 'Himmel, Ahnen, Trommel',
    description:
        'Tengri, der ewige blaue Himmel, steht im alten Glauben der Mongolen über allem. Schamanen rufen mit Trommel und Gesang die Geister der Ahnen. Sie tragen dabei einen Mantel mit vielen Bändern und Fransen vor dem Gesicht.\n\nIn den 1930er-Jahren ließ die kommunistische Führung Schamanen und Zehntausende buddhistische Mönche verfolgen und töten. Manche Familien gaben das Wissen heimlich weiter. Seit 1990 ist es wieder erlaubt. Am See Chöwsgöl nahe der Grenze zu Sibirien leben auch die Tsaatan, die mit Rentieren wandern.',
    category: 'tradition',
    land: 'Mongolei',
    lat: 51.0,
    lng: 100.5,
    quellen: [
      'Wikipedia: Tengrismus | https://de.wikipedia.org/wiki/Tengrismus',
    ],
    alteNamen: [
      'Mongolian Shamans (Khövsgöl)',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8f/Mongol_Shaman_just_before_rituals..jpg/960px-Mongol_Shaman_just_before_rituals..jpg',
  ),
  KartenOrt(
    name: 'Traumpfade der Aborigines',
    badge: 'Traumpfade',
    founded: 'Menschen leben seit mindestens 50.000 Jahren dort',
    influence: 'Lieder als Landkarte',
    description:
        'In der Traumzeit zogen Wesen über das Land und formten Berge, Wasserlöcher und Tiere. Ihre Wege leben in Liedern weiter. Wer das Lied kennt, findet Wasser und Weg über Hunderte Kilometer, denn jede Strophe beschreibt einen Ort.\n\nEin großer Teil dieses Wissens gehört bestimmten Familien und wird nicht Fremden erzählt. Das gilt auch für Plätze am Uluru, dessen Besteigung seit 2019 verboten ist. Das Bild zeigt Felsmalereien von Ubirr im Norden. Über den Uluru selbst liest du mehr auf der Karte der Energie.',
    category: 'tradition',
    land: 'Australien',
    lat: -25.345,
    lng: 131.036,
    quellen: [
      'Wikipedia: Songlines | https://de.wikipedia.org/wiki/Songline',
      'Wikipedia: Uluṟu | https://de.wikipedia.org/wiki/Uluru',
    ],
    videos: [
      'VJk4b2bSOqc',
    ],
    alteNamen: [
      'Australian Aboriginal Songlines',
    ],
    auch: [
      'energie|Uluru',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c9/Ubirr_rock_art.JPG/960px-Ubirr_rock_art.JPG',
  ),
  KartenOrt(
    name: 'Māori in Aotearoa',
    badge: 'Māori',
    founded: 'Ankunft im 13. Jahrhundert',
    influence: 'Ahnen, Haus, Sprache',
    description:
        'In großen Booten kamen die Vorfahren der Māori aus Ostpolynesien und fanden ein Land ohne Menschen. Wer du bist, erklärt sich bei ihnen aus der Abstammung, der Whakapapa: Berg, Fluss, Boot, Ahnen. Das Versammlungshaus ist wie ein Körper gebaut, mit Firstbalken als Rückgrat.\n\n1840 schlossen Häuptlinge und die britische Krone den Vertrag von Waitangi. Beide Fassungen weichen voneinander ab, darüber wird noch verhandelt. 2017 erhielt der Fluss Whanganui eigene Rechte, fast wie eine Person. So hatten die Māori ihn immer gesehen.',
    category: 'tradition',
    land: 'Neuseeland',
    lat: -38.696,
    lng: 176.070,
    quellen: [
      'Wikipedia: Māori | https://de.wikipedia.org/wiki/Maori',
    ],
    videos: [
      'M3XfSTwmJ1k',
      '1kJtE5RsQzw',
    ],
    alteNamen: [
      'Maori (Aotearoa)',
    ],
    auch: [
      'energie|Aoraki',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7c/Modern_wharenui_in_Te_Papa_Tongarewa.jpg/960px-Modern_wharenui_in_Te_Papa_Tongarewa.jpg',
  ),
  KartenOrt(
    name: 'San in der Kalahari',
    badge: 'San',
    founded: 'eine der ältesten Linien der Menschheit',
    influence: 'Heilung im Tanz',
    description:
        'Das Erbgut der San zeigt: Ihre Vorfahren trennten sich sehr früh vom Rest der heutigen Menschheit. Nachts sitzen die Frauen am Feuer, singen und klatschen, die Männer tanzen im Kreis. Manche fallen in Trance, legen den Kranken die Hände auf und ziehen nach ihrem Glauben die Krankheit heraus.\n\nFelsbilder in den Drakensbergen zeigen wohl solche Tänze. Viele San wurden aus ihrem Land vertrieben. 2006 gewannen sie in Botswana einen Prozess um das Recht, in das Wildschutzgebiet der Zentralkalahari zurückzukehren. Dieses Recht muss bis heute verteidigt werden.',
    category: 'tradition',
    land: 'Botswana',
    lat: -23.0,
    lng: 22.0,
    quellen: [
      'Wikipedia: San (Volk) | https://de.wikipedia.org/wiki/San_(Volk)',
    ],
    videos: [
      'PMEazfYp95M',
    ],
    alteNamen: [
      'San Bushmen Kalahari',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/32/San_tribesman.jpg/960px-San_tribesman.jpg',
  ),
  KartenOrt(
    name: 'Shipibo-Conibo am Ucayali',
    badge: 'Shipibo',
    founded: 'seit Jahrhunderten am Fluss Ucayali',
    influence: 'Muster, Lieder, Pflanzen',
    description:
        'Ein dichtes Netz aus Linien bedeckt Stoffe, Krüge und Gesichter der Shipibo. Es heißt Kené. Heiler erzählen, dass sie diese Muster in ihren Liedern hören und in Visionen sehen. Das Lied heißt Ikaro, der Pflanzentrank Ayahuasca.\n\nUm ihn ist ein eigener Tourismus entstanden. Für manche Dörfer ist er eine gute Einnahme, aber es kam auch zu Todesfällen und Übergriffen. Ayahuasca enthält DMT, das in Deutschland verboten ist. Zusammen mit manchen Medikamenten, besonders gegen Depressionen, kann der Trank lebensgefährlich sein.',
    category: 'tradition',
    land: 'Peru',
    lat: -8.378,
    lng: -74.541,
    quellen: [
      'Wikipedia: Shipibo-Conibo | https://de.wikipedia.org/wiki/Shipibo-Conibo',
    ],
    videos: [
      'S5jyZBAKllQ',
    ],
    alteNamen: [
      'Shipibo-Conibo Amazonien',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/31/Shipibo_ladies.jpg/960px-Shipibo_ladies.jpg',
  ),
  KartenOrt(
    name: 'Lhasa und der Jokhang',
    badge: 'Jokhang',
    founded: '7. Jahrhundert, König Songtsen Gampo',
    influence: 'Herz des tibetischen Buddhismus',
    description:
        'Pilger werfen sich auf dem Weg nach Lhasa der Länge nach nieder, Schritt für Schritt, manchmal über Monate. Ihr Ziel ist der Jokhang mit einer Buddhafigur, die eine chinesische Prinzessin mitgebracht haben soll. Im Tibetischen Totenbuch steht, was der Geist zwischen Tod und Wiedergeburt erlebt.\n\n1959 floh der 14. Dalai Lama nach einem Aufstand nach Indien. Im Juli 2025 erklärte er, dass es nach ihm weitere Wiedergeburten geben wird und nur seine Stiftung sie anerkennen darf. China beansprucht dieses Recht für sich. Über den Potala liest du mehr auf der Karte der Energie.',
    category: 'tradition',
    land: 'China (Tibet)',
    lat: 29.658,
    lng: 91.117,
    leute: [
      'Songtsen Gampo (Gründerkönig)',
      'Tenzin Gyatso, 14. Dalai Lama',
    ],
    quellen: [
      'Wikipedia: Lhasa | https://de.wikipedia.org/wiki/Lhasa',
    ],
    alteNamen: [
      'Tibetan Buddhism Lhasa',
    ],
    auch: [
      'energie|Potala in Lhasa',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ab/Jokhang_Temple_in_Tibet.jpg/960px-Jokhang_Temple_in_Tibet.jpg',
  ),
  KartenOrt(
    name: 'Berg Athos',
    badge: 'Athos',
    founded: 'erstes großes Kloster 963',
    influence: 'Mönchsrepublik und Jesusgebet',
    description:
        'Auf einer Halbinsel in Nordgriechenland leben rund 1800 Mönche in zwanzig großen Klöstern. Sie verwalten sich selbst. Viele Uhren gehen dort nach dem Sonnenuntergang, und gebetet wird auch mitten in der Nacht.\n\nDie Mönche pflegen das Jesusgebet: ein kurzer Satz, im Takt des Atems wiederholt, bis das Herz still wird. Frauen dürfen die Halbinsel seit über tausend Jahren nicht betreten. Männer brauchen eine Erlaubnis, für Andersgläubige gibt es nur wenige Plätze am Tag. Wer keinen bekommt, sieht die Klöster vom Schiff aus.',
    category: 'tradition',
    land: 'Griechenland',
    lat: 40.250,
    lng: 24.250,
    quellen: [
      'Wikipedia: Athos | https://de.wikipedia.org/wiki/Athos',
    ],
    videos: [
      '51NKmbYySgg',
    ],
    alteNamen: [
      'Mount Athos',
    ],
    auch: [
      'energie|Berg Athos',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/58/Simonopetra_Aug2006.jpg/960px-Simonopetra_Aug2006.jpg',
  ),
  KartenOrt(
    name: 'Varanasi',
    badge: 'Kashi',
    founded: 'seit dem 1. Jahrtausend v. Chr. bewohnt',
    influence: 'Sterben am Ganges',
    description:
        'Wer in Varanasi stirbt, so glauben viele Hindus, kommt nicht mehr zurück, sondern ist vom Kreislauf der Wiedergeburten erlöst. Deshalb brennen am Manikarnika-Ghat Tag und Nacht die Scheiterhaufen. Die Stufen am Fluss sind zugleich Waschplatz, Bühne und Ort des Gebets.\n\nGanz in der Nähe, in Sarnath, hielt Buddha seine erste Predigt. Varanasi gehört zu den ältesten bewohnten Städten der Welt. Bitte fotografiere keine Verbrennungen, für die Familien ist es ein Abschied. Das Wasser des Ganges ist stark verschmutzt, trink es nicht.',
    category: 'tradition',
    land: 'Indien',
    lat: 25.319,
    lng: 83.012,
    quellen: [
      'Wikipedia: Varanasi | https://de.wikipedia.org/wiki/Varanasi',
    ],
    videos: [
      '3BiMBjzMQy4',
    ],
    alteNamen: [
      'Varanasi Ghats',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/04/Ahilya_Ghat_by_the_Ganges%2C_Varanasi.jpg/960px-Ahilya_Ghat_by_the_Ganges%2C_Varanasi.jpg',
  ),
  KartenOrt(
    name: 'Kymatik, sichtbarer Klang',
    badge: 'Kymatik',
    founded: 'Chladni 1787, Hans Jenny 1967, CymaScope heute',
    influence: 'Klang ordnet Sand und Wasser',
    description:
        'Streich mit einem Geigenbogen über den Rand einer Metallplatte voller Sand, und der Sand springt zu Mustern zusammen. Ernst Florens Friedrich Chladni zeigte das schon 1787. Der Schweizer Arzt Hans Jenny filmte später Flüssigkeiten auf schwingenden Platten und nannte das Kymatik.\n\nDer Tontechniker John Stuart Reid baute dafür ein Gerät mit einer Wasserfläche, das CymaScope. Das Muster hängt von Tonhöhe, Gefäß und Flüssigkeit ab. Dass jeder Laut eine feste heilige Form hat oder dass solche Bilder heilen, folgt daraus nicht. Schön anzusehen ist es trotzdem, und du kannst es zu Hause nachmachen.',
    category: 'consciousness',
    land: 'Großbritannien',
    lat: 51.5,
    lng: -0.1,
    leute: [
      'Ernst Florens Friedrich Chladni (Physiker aus Wittenberg)',
      'Hans Jenny (prägte das Wort)',
      'John Stuart Reid (CymaScope)',
    ],
    quellen: [
      'Wikipedia: Kymatik | https://de.wikipedia.org/wiki/Kymatik',
      'CymaScope, eigene Seite | https://cymascope.com/',
    ],
    videos: [
      'ZC4LHs87vKU',
    ],
    alteNamen: [
      'CymaScope Lab',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/03/Bowing_chladni_plate.png/960px-Bowing_chladni_plate.png',
  ),
  KartenOrt(
    name: 'Vatikanisches Apostolisches Archiv',
    badge: 'Vatikan-Archiv',
    founded: 'um 1612, Papst Paul V.',
    influence: '85 Kilometer Akten',
    description:
        'Das „Geheimarchiv“ heißt seit 2019 Apostolisches Archiv, denn „secretum“ bedeutete immer nur: das private Archiv des Papstes. Die Regale sind zusammen rund 85 Kilometer lang. Seit 1881 dürfen Forscher hinein. Sie müssen genau sagen, welche Akte sie sehen wollen.\n\nHier liegen Unterlagen aus dem Prozess gegen Galileo, das Pergament von Chinon zu den Templern und der Brief, mit dem englische Adlige um die Scheidung Heinrichs VIII. baten. Seit März 2020 sind auch die Akten aus der Zeit von Pius XII. offen. Was noch gesperrt ist, betrifft die Jahre danach.',
    category: 'tradition',
    land: 'Vatikanstadt',
    lat: 41.905,
    lng: 12.453,
    leute: [
      'Papst Paul V. (Gründer)',
    ],
    quellen: [
      'Wikipedia: Vatikanisches Apostolisches Archiv | https://de.wikipedia.org/wiki/Vatikanisches_Apostolisches_Archiv',
      'Vatikanisches Apostolisches Archiv, eigene Seite | https://www.archivioapostolicovaticano.va/',
    ],
    videos: [
      'TIEpk97dJrE',
    ],
    akten: [
      'akten_schrank_vatikanarchiv',
    ],
    alteNamen: [
      'Vatikanische Geheimarchive',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7e/Interiors_of_Vatican_Secret_Archives_B.png/960px-Interiors_of_Vatican_Secret_Archives_B.png',
  ),
  KartenOrt(
    name: 'Edgar Cayce und die Akasha-Chronik',
    badge: 'Akasha',
    founded: '1931 in Virginia Beach, Edgar Cayce',
    influence: 'Das Gedächtnis der Welt',
    description:
        'Edgar Cayce legte sich hin, schlief ein und beantwortete Fragen von Fremden, oft zu Krankheiten. Über 14.000 dieser Sitzungen schrieb seine Sekretärin Gladys Davis mit. Sie liegen in der Bibliothek der Vereinigung, die er 1931 gründete. Als Quelle nannte er die Akasha-Chronik.\n\nDamit meinen Theosophen und später Rudolf Steiner ein unsichtbares Buch, in dem alles steht, was je geschah. Das indische Wort Akasha heißt Himmel oder Raum. Die Vorstellung vom lesbaren Weltgedächtnis ist in dieser Form erst im 19. Jahrhundert entstanden. Cayces Jahreszahlen trafen oft nicht ein. Seine Heilmittel ersetzen keinen Arzt.',
    category: 'consciousness',
    land: 'USA',
    lat: 36.8945,
    lng: -75.9905,
    leute: [
      'Edgar Cayce (der „schlafende Prophet“)',
      'Gladys Davis (schrieb die Sitzungen mit)',
    ],
    quellen: [
      'Wikipedia: Akasha-Chronik | https://de.wikipedia.org/wiki/Akasha-Chronik',
      'A.R.E., das Haus von Edgar Cayce | https://edgarcayce.org/',
      'Wikipedia (englisch): Edgar Cayce | https://en.wikipedia.org/wiki/Edgar_Cayce',
    ],
    alteNamen: [
      'Akashic Records Conference',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8d/Cayce_1910.jpg/960px-Cayce_1910.jpg',
  ),
  KartenOrt(
    name: 'Stiftung für Nahtodforschung',
    badge: 'NDERF',
    founded: '1998 in Louisiana, Jeffrey Long',
    influence: 'Berichte vom Rand des Todes',
    description:
        'Der Krebsarzt Jeffrey Long und seine Frau Jody bitten Menschen, ihre Nahtoderfahrung aufzuschreiben. Über 5000 Berichte in vielen Sprachen stehen frei im Netz, auch auf Deutsch. Immer wieder tauchen dieselben Bilder auf: Frieden, Licht, ein Blick von oben auf den eigenen Körper.\n\nLong hält das für einen Hinweis auf ein Leben nach dem Tod. Hirnforscher denken an Sauerstoffmangel und Botenstoffe. Der Kardiologe Pim van Lommel befragte 2001 Patienten nach einem Herzstillstand: 18 Prozent erinnerten sich an so ein Erlebnis. Warum nur sie, konnte er nicht erklären.',
    category: 'consciousness',
    land: 'USA',
    lat: 30.4,
    lng: -91.1,
    punkte: [
      'Das Bild zeigt den „Aufstieg der Seligen“ von Hieronymus Bosch, gemalt um 1500.',
    ],
    leute: [
      'Jeffrey Long (Gründer)',
    ],
    quellen: [
      'Wikipedia: Nahtoderfahrung | https://de.wikipedia.org/wiki/Nahtoderfahrung',
      'NDERF, Berichte auf Deutsch | https://www.nderf.org/German/',
    ],
    videos: [
      'LryHUeo9_ZY',
    ],
    alteNamen: [
      'NDE Research Foundation',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/16/Hieronymus_Bosch_013.jpg/960px-Hieronymus_Bosch_013.jpg',
  ),
  KartenOrt(
    name: 'Esalen-Institut',
    badge: 'Esalen',
    founded: '1962 in Big Sur, Michael Murphy und Dick Price',
    influence: 'Heiße Quellen und neue Ideen',
    description:
        'An einer Steilküste in Kalifornien sprudeln heiße Quellen, an denen schon die Esselen badeten. 1962 machten zwei junge Männer daraus ein Haus für Kurse. Fritz Perls lehrte hier seine Gestalttherapie, Abraham Maslow sprach über die Entfaltung des Menschen, Joan Baez sang.\n\nVieles, was heute selbstverständlich klingt, vom Achtsamkeitskurs bis zur Selbsterfahrungsgruppe, kam über Esalen in die Welt. In den 1980er-Jahren brachte das Haus auch Amerikaner und Sowjets ins Gespräch. Kritiker sahen darin eine Spielwiese für Wohlhabende. Kurse laufen bis heute.',
    category: 'consciousness',
    land: 'USA',
    lat: 36.121,
    lng: -121.640,
    leute: [
      'Michael Murphy (Gründer)',
      'Dick Price (Gründer)',
      'Fritz Perls (Gestalttherapie)',
      'Stanislav Grof (Atemarbeit)',
    ],
    quellen: [
      'Wikipedia: Esalen-Institut | https://de.wikipedia.org/wiki/Esalen-Institut',
      'Esalen, eigene Seite | https://www.esalen.org/',
    ],
    alteNamen: [
      'Esalen Institute',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7a/Esalen_Institute.jpg/960px-Esalen_Institute.jpg',
  ),
  KartenOrt(
    name: 'Findhorn',
    badge: 'Findhorn',
    founded: '1962, Eileen und Peter Caddy, Dorothy Maclean',
    influence: 'Garten, Stille, Ökodorf',
    description:
        'Drei Arbeitslose stellten 1962 ihren Wohnwagen auf einen Platz an der schottischen Küste. Dorothy Maclean erzählte, die Naturgeister der Pflanzen hätten ihr gesagt, was der Garten braucht. Bald sprach man von Kohlköpfen mit 18 Kilo, gewachsen auf sandigem Boden. Andere erklärten es mit viel Kompost und Pferdemist.\n\nAus dem Wohnwagen wurde ein Ökodorf mit mehreren Hundert Bewohnern. 2021 brannten das Gemeinschaftshaus und ein Meditationsraum ab. 2023 stellte die Stiftung ihre Kurse ein. Die Gemeinschaft lebt weiter und nimmt Besucher auf.',
    category: 'consciousness',
    land: 'Großbritannien',
    lat: 57.654,
    lng: -3.610,
    leute: [
      'Eileen Caddy',
      'Peter Caddy',
      'Dorothy Maclean',
    ],
    quellen: [
      'Wikipedia: Findhorn Foundation | https://de.wikipedia.org/wiki/Findhorn_Foundation',
      'Wikipedia (englisch): Findhorn Foundation | https://en.wikipedia.org/wiki/Findhorn_Foundation',
      'Findhorn, eigene Geschichte | https://www.findhorn.org/history',
    ],
    alteNamen: [
      'Findhorn Foundation',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/ff/Findhorn-Foundation-and-Community.jpg/960px-Findhorn-Foundation-and-Community.jpg',
  ),
  KartenOrt(
    name: 'Tempel von Malta',
    badge: 'Malta',
    founded: 'etwa 3800 bis 2500 v. Chr.',
    influence: 'Steintempel vor den Pyramiden',
    description:
        'Auf zwei kleinen Inseln bauten Menschen ohne Metall und ohne Rad Tempel aus Steinen, die bis zu zwanzig Tonnen wiegen. Die Grundrisse erinnern an rundliche Körper. In Ħaġar Qim und Mnajdra fällt zu Beginn der Jahreszeiten Sonnenlicht auf bestimmte Stellen. Dann brach die Kultur um 2500 v. Chr. ab. Warum, weiß niemand sicher.\n\nUnter der Stadt Paola liegt das Hypogäum, ein Tempel in drei Etagen, aus dem Fels geschlagen. Dort ruhten Tausende Tote. In einer Kammer klingen tiefe Männerstimmen stark nach. Ein kleiner Teil der gefundenen Schädel war ungewöhnlich lang geformt. Manche Autoren sehen darin Spuren eines fremden Volkes, die Forschung erklärt sie mit natürlichen Unterschieden.',
    category: 'archaeology',
    land: 'Malta',
    lat: 35.8277,
    lng: 14.4422,
    punkte: [
      'In das Hypogäum dürfen am Tag nur wenige Besucher, buche Monate vorher.',
    ],
    quellen: [
      'Wikipedia: Megalithische Tempel von Malta | https://de.wikipedia.org/wiki/Megalithische_Tempel_von_Malta',
      'Wikipedia: Hypogäum von Ħal-Saflieni | https://de.wikipedia.org/wiki/Hypog%C3%A4um_von_%C4%A6al-Saflieni',
      'UNESCO, Megalithtempel von Malta | https://whc.unesco.org/en/list/132/',
      'Wikipedia (englisch): Ħal Saflieni Hypogeum | https://en.wikipedia.org/wiki/%C4%A6al_Saflieni_Hypogeum',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b2/Complejo_de_%C4%A6a%C4%A1ar_Qim%2C_isla_de_Malta%2C_Malta%2C_2021-08-25%2C_DD_69.jpg/960px-Complejo_de_%C4%A6a%C4%A1ar_Qim%2C_isla_de_Malta%2C_Malta%2C_2021-08-25%2C_DD_69.jpg',
  ),
  KartenOrt(
    name: 'Wandjina-Felsbilder',
    badge: 'Wandjina',
    founded: 'Malereien seit etwa 4000 Jahren, ältere Bilder daneben',
    influence: 'Regenwesen mit großen Augen',
    description:
        'An Felswänden im Nordwesten Australiens schauen dich weiße Gesichter mit großen dunklen Augen an. Sie haben keinen Mund. Die Wandjina sind Geister der Wolken und des Regens. Ihre Hüter sagen: Hätten sie einen Mund, würde der Regen nie aufhören. Die Bilder werden von berechtigten Familien bis heute aufgefrischt.\n\nErich von Däniken und andere sahen in den Strahlenkränzen Helme von Besuchern aus dem All. Die Besitzer der Bilder widersprechen, für sie sind es Wolken und Blitze. In derselben Gegend gibt es noch ältere, feine Figuren mit Kopfschmuck, die Gwion Gwion.',
    category: 'tradition',
    land: 'Australien',
    lat: -15.80,
    lng: 125.70,
    quellen: [
      'Wikipedia (englisch): Wandjina | https://en.wikipedia.org/wiki/Wandjina',
    ],
    videos: [
      'gU2_5wcXt10',
      '-Zy2kDfPumQ',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9c/Wandjina_rock_art.jpg/960px-Wandjina_rock_art.jpg',
  ),
  KartenOrt(
    name: 'Berge der Krim und ihre „Pyramiden“',
    badge: 'Krim',
    founded: 'Behauptung seit 1999, Vitali Goch',
    influence: 'Sind die Hügel gebaut?',
    description:
        'Der Ingenieur Vitali Goch suchte 1999 mit einem selbst gebauten Messgerät nach Wasser. Er sagte danach, unter der Erde zwischen Sewastopol und der Südküste lägen Pyramiden, 45 Meter hoch und viele Tausend Jahre alt. Das Video aus dem Kanal erzählt seine Geschichte ausführlich.\n\nNachprüfen lässt sich davon wenig. Gochs Gruppe legte kein Bauwerk frei, das andere Forscher untersuchen konnten. Die Krimberge bestehen aus Kalkstein, der von allein steile Kuppen bildet. Echte alte Orte gibt es dort trotzdem: Höhlenstädte wie Tschufut-Kale und die griechische Stadt Chersones.',
    category: 'archaeology',
    land: 'Ukraine (von Russland besetzt)',
    lat: 44.4500,
    lng: 34.0600,
    leute: [
      'Vitali Goch (Ingenieur)',
    ],
    quellen: [
      'Atlantipedia, Eintrag zu den Pyramiden der Krim | https://atlantipedia.ie/samples/?p=40390',
      'Das Video im Kanal | https://t.me/ArchivWeltenBibliothek/1182',
      'Wikipedia: Krimgebirge | https://de.wikipedia.org/wiki/Krimgebirge',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8d/Ai-Petri_-_view2.jpg/960px-Ai-Petri_-_view2.jpg',
  ),
];
