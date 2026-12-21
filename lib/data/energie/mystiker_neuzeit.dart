// Blavatsky, Steiner, Gurdjieff and Crowley.
// Facts from the linked pages, quotes from the scanned editions.

import '../akten/akten_modell.dart';
import '../verborgene_lehren/modell.dart';
import 'mystiker_bilder.dart';
import 'mystiker_modell.dart';

const _key = 'H. P. Blavatsky, The Key to Theosophy, London 1889';
const _stw = 'Rudolf Steiner, Wie erlangt man Erkenntnisse der höheren '
    'Welten?, Ausgabe von 1918';
const _her = 'G. Gurdjieff, The Herald of Coming Good, 1933';
const _equ = 'The Equinox, Band 1, Nummer 1, London 1909';
const _mag = 'Aleister Crowley, Magick in Theory and Practice';

const mystikerNeuzeit = <Mystiker>[
  Mystiker(
    id: 'blavatsky',
    name: 'Helena Blavatsky',
    wann: '1831 bis 1891, Russland, New York, Indien und London',
    geboren: 1831,
    kurz: 'Sie brachte das Wissen des Ostens in die Salons des Westens und '
        'stritt sich mit fast allen.',
    stimme: 'Du willst wissen, was hinter allen Religionen steckt, und '
        'fürchtest dich nicht vor schrägen Blicken. Blavatsky hat für genau '
        'diese Frage ihr Leben eingesetzt.',
    bild: mystikBildBlavatsky,
    kapitel: [
      MystikKapitel(
          'Eine Braut läuft weg',
          'Helena Petrowna von Hahn wird am 12. August 1831 in '
              'Jekaterinoslaw geboren, dem heutigen Dnipro in der Ukraine. '
              'Die Mutter, eine Schriftstellerin, stirbt 1842. Mit siebzehn '
              'heiratet sie den viel älteren Nikifor Blavatsky und läuft '
              'bald davon. Danach will sie die halbe Welt bereist haben, '
              'auch Tibet. Zeugen für diese Jahre fehlen fast ganz.'),
      MystikKapitel(
          'New York',
          'Am 8. Juli 1873 kommt sie in New York an, fast ohne Geld. Ein '
              'Jahr später trifft sie den Anwalt Henry Steel Olcott auf '
              'einer Farm, auf der Geister erscheinen sollen. Im Herbst '
              '1875 gründen sie mit anderen die Theosophische Gesellschaft. '
              '1877 erscheint „Isis entschleiert“. Die ersten tausend '
              'Bücher sind in rund einer Woche verkauft.'),
      MystikKapitel(
          'Indien und der Skandal',
          '1879 ziehen beide nach Indien. In Ceylon nehmen sie 1880 öffentlich '
              'die buddhistischen Gelübde für Laien ab, für Menschen aus dem '
              'Westen eine Seltenheit. Dann beschuldigen die früheren '
              'Mitarbeiter Coulomb sie, Wunder und Briefe der geheimen '
              'Meister gefälscht zu haben. 1885 verlässt sie krank das '
              'Land.'),
      MystikKapitel(
          'Die Geheimlehre',
          'In London schreibt sie 1888 ihr Hauptwerk, „Die Geheimlehre“. Sie '
              'sammelt einen Kreis von Schülern um sich. Auch der junge '
              'Gandhi begegnet ihr dort. Sie stirbt am 8. Mai 1891. Vieles, '
              'was heute Esoterik heißt, von Karma bis zu den Meistern, ist '
              'über sie in den Westen gekommen.'),
    ],
    stationen: [
      AktenStation('1831', 'Geburt in Jekaterinoslaw'),
      AktenStation('1849', 'Heirat und Flucht'),
      AktenStation('1875', 'Theosophische Gesellschaft in New York'),
      AktenStation('1877', 'Isis entschleiert'),
      AktenStation('1885', 'Betrugsvorwürfe, Abschied von Indien'),
      AktenStation('1888', 'Die Geheimlehre'),
      AktenStation('1891', 'Tod in London'),
    ],
    worte: [
      MystikWort(
          'To form the nucleus of a Universal Brotherhood of Humanity without '
              'distinction of race, colour, or creed.',
          Fund('thekeytotheosoph00blavuoft', 56, _key),
          deutsch: 'Den Kern einer weltweiten Bruderschaft der Menschheit '
              'bilden, ohne Unterschied von Rasse, Hautfarbe oder Glauben.',
          wo: 'Erstes Ziel der Theosophischen Gesellschaft'),
      MystikWort('To honour every truth by use.',
          Fund('thekeytotheosoph00blavuoft', 35, _key),
          deutsch: 'Jede Wahrheit dadurch ehren, dass man sie anwendet.',
          wo: 'Über das Ritual der Theosophen'),
    ],
    uebung: MystikUebung(
      titel: 'Eine Wahrheit prüfen und anwenden',
      herkunft: 'Der Satz, jede Wahrheit durch Anwendung zu ehren, steht in '
          'ihrem Buch. Die Übung dazu haben wir gebaut.',
      vorher: 'Du brauchst einen Satz, an den du glaubst. Zum Beispiel: Alles '
          'hängt zusammen. Oder: Was ich gebe, kommt zurück.',
      schritte: [
        MystikSchritt(
            'Den Satz finden',
            'Welcher Satz trägt dich im Moment? Nimm den ersten, der dir '
                'einfällt, und sag ihn leise.',
            60),
        MystikSchritt(
            'Woher kommt er?',
            'Hast du ihn gelesen, geerbt oder selbst erlebt? Urteile nicht. '
                'Schau nur nach.',
            90),
        MystikSchritt(
            'Nach innen fragen',
            'Werd still und halt den Satz in dir wie eine Kerze in der Hand. '
                'Wird es heller oder dunkler?',
            150),
        MystikSchritt(
            'Mit anderen Augen',
            'Stell dir einen Menschen mit einem anderen Glauben vor. Was davon '
                'würde er auch unterschreiben?',
            90),
        MystikSchritt(
            'Anwenden',
            'Was würdest du heute anders machen, wenn der Satz wirklich '
                'stimmt? Such dir eine kleine Tat.',
            90),
      ],
      heisst: 'Blavatsky würde sagen: Eine Wahrheit, die du nicht benutzt, '
          'gehört dir noch nicht.',
      heute: 'Mach heute die kleine Tat, die zu deinem Satz passt.',
      frage: 'Welchen Satz hast du geprüft, und was folgt daraus?',
    ),
    strittig: 'Über ihre Reisen sagt die Religionsforscherin Marion Meade, '
        'dass davon kaum etwas zu stimmen scheint. Ihre Anhänger sehen das '
        'anders. Ihre Lehre von den „Wurzelrassen“ ist heute schwer '
        'zu lesen, auch wenn ihre Gesellschaft Menschen aller Herkunft '
        'aufnahm.',
    wege: [
      MystikWeg('Die Akasha-Chronik in der App', 'seite:akasha'),
    ],
    quellen: [
      AktenQuelle('Wikipedia, Helena Blavatsky (englisch)',
          'https://en.wikipedia.org/wiki/Helena_Blavatsky'),
      AktenQuelle(
          _key, 'https://archive.org/details/thekeytotheosoph00blavuoft'),
    ],
  ),
  Mystiker(
    id: 'steiner',
    name: 'Rudolf Steiner',
    wann: '1861 bis 1925, Österreich, Deutschland und Schweiz',
    geboren: 1861,
    kurz: 'Er wollte das Unsichtbare so genau erforschen wie die '
        'Naturwissenschaft das Sichtbare.',
    stimme: 'Du magst klare Schritte und willst geistige Dinge üben wie ein '
        'Handwerk. Steiner hat dafür genaue Übungen beschrieben.',
    bild: mystikBildSteiner,
    kapitel: [
      MystikKapitel(
          'Der Goethe-Forscher',
          'Steiner wird im Februar 1861 in Kraljevec geboren, im heutigen '
              'Kroatien. In Wien studiert er an der Technischen Hochschule '
              'und gibt Goethes naturwissenschaftliche Schriften heraus. Als '
              'Hauslehrer hilft er einem Jungen, den man für kaum bildbar '
              'hielt. 1891 wird er Doktor der Philosophie, bald darauf '
              'erscheint die „Philosophie der Freiheit“.'),
      MystikKapitel(
          'Von der Theosophie zur Anthroposophie',
          'In Berlin wird er 1902 Leiter der deutschen Theosophen. Er hält '
              'Tausende Vorträge über Engel, Wiedergeburt und den Weg der '
              'Menschheit. Mit der Führung in Indien überwirft er sich. Ende '
              '1912 entsteht die Anthroposophische Gesellschaft.'),
      MystikKapitel(
          'Das Goetheanum brennt',
          'In Dornach bei Basel baut er mit Freiwilligen einen Doppelkuppelbau '
              'aus Holz, das Goetheanum. In der Silvesternacht 1922 auf 1923 '
              'brennt es nieder. Steiner lässt gleich weiterarbeiten und '
              'entwirft einen neuen Bau aus Beton.'),
      MystikKapitel(
          'Was geblieben ist',
          'Aus seinen Ideen entstehen in wenigen Jahren die Waldorfschule, '
              'eine eigene Medizin mit der Ärztin Ita Wegman und 1924 in '
              'Koberwitz ein Kurs, aus dem die biologisch-dynamische '
              'Landwirtschaft wird. Er stirbt am 30. März 1925 in Dornach.'),
    ],
    stationen: [
      AktenStation('1861', 'Geburt in Kraljevec'),
      AktenStation('1893', 'Die Philosophie der Freiheit'),
      AktenStation('1902', 'Leiter der deutschen Theosophen'),
      AktenStation('1912', 'Anthroposophische Gesellschaft'),
      AktenStation('1922', 'Das erste Goetheanum brennt ab'),
      AktenStation('1924', 'Landwirtschaftlicher Kurs in Koberwitz'),
      AktenStation('1925', 'Tod in Dornach'),
    ],
    worte: [
      MystikWort(
          'Es schlummern in jedem Menschen Fähigkeiten, durch die er sich '
              'Erkenntnisse über höhere Welten erwerben kann.',
          Fund(
              'SteinerRudolfWieErlangtManErkenntnisseDerHoeherenWelten1918105S.',
              9,
              _stw),
          wo: 'Der erste Satz des Buches'),
      MystikWort(
          'Schaffe dir Augenblicke innerer Ruhe und lerne in diesen '
              'Augenblicken das Wesentliche von dem Unwesentlichen '
              'unterscheiden.',
          Fund(
              'SteinerRudolfWieErlangtManErkenntnisseDerHoeherenWelten1918105S.',
              15,
              _stw),
          wo: 'Eine der ersten Regeln für den Schüler'),
    ],
    uebung: MystikUebung(
      titel: 'Der Tag rückwärts',
      herkunft: 'Die Rückschau am Abend gehört zu den bekanntesten Übungen '
          'aus Steiners Schule. Wir haben sie auf wenige Minuten gekürzt.',
      vorher: 'Am besten kurz vor dem Schlafen. Du gehst deinen Tag in Bildern '
          'durch, vom Abend zurück bis zum Aufwachen.',
      schritte: [
        MystikSchritt(
            'Beim Jetzt anfangen',
            'Schließ die Augen. Sieh dich von außen, wie du gerade dasitzt. '
                'Wie einen Fremden, dem du gewogen bist.',
            60),
        MystikSchritt(
            'Der Abend',
            'Geh Bild für Bild zurück. Was war vor einer Stunde? Und davor? '
                'Bleib bei dem, was man sehen konnte.',
            120),
        MystikSchritt(
            'Der Nachmittag',
            'Weiter zurück. Wem bist du begegnet? Schau dir zu, ohne dich zu '
                'loben oder zu tadeln.',
            120),
        MystikSchritt(
            'Der Morgen',
            'Bis zum Vormittag, bis zum ersten Schritt aus dem Haus, bis zum '
                'Aufwachen.',
            120),
        MystikSchritt(
            'Das Wesentliche',
            'Lass den Tag als Ganzes stehen. Was davon war wesentlich, was '
                'war es nicht?',
            60),
      ],
      heisst: 'Steiner würde sagen: Wer sich ruhig von außen ansieht, lernt '
          'sich zu führen. Lücken im Tag sind normal.',
      heute: 'Nimm dir morgen früh fünf Minuten, bevor du zum ersten Mal aufs '
          'Telefon schaust.',
      frage: 'Welches Bild des Tages war wesentlich?',
    ),
    strittig: 'Steiner hat sich in Vorträgen abwertend über Schwarze, '
        'Indigene und Juden geäußert. 2007 beantragte das Familienministerium '
        'deshalb, zwei seiner Vortragsbände als jugendgefährdend einzustufen. '
        'Seine geistigen Aussagen lassen sich nicht nachprüfen, viele '
        'Forscher nennen sie Pseudowissenschaft. Viele Menschen schätzen '
        'trotzdem, was aus seinen Ideen wurde.',
    wege: [
      MystikWeg('Die Akasha-Chronik in der App', 'seite:akasha'),
    ],
    quellen: [
      AktenQuelle('Wikipedia, Rudolf Steiner',
          'https://de.wikipedia.org/wiki/Rudolf_Steiner'),
      AktenQuelle(
          _stw,
          'https://archive.org/details/'
              'SteinerRudolfWieErlangtManErkenntnisseDerHoeherenWelten1918105S.'),
    ],
  ),
  Mystiker(
    id: 'gurdjieff',
    name: 'Georges Gurdjieff',
    wann: 'um 1866 bis 1949, Kaukasus und Paris',
    geboren: 1866,
    kurz: 'Er sagte seinen Schülern: Ihr schlaft. Und dann weckte er sie, oft '
        'unsanft.',
    stimme: 'Du merkst, wie oft du auf Autopilot läufst, und willst wach '
        'werden. Schmeicheln soll dir dabei niemand. Das hätte Gurdjieff '
        'auch nicht getan.',
    bild: mystikBildGurdjieff,
    kapitel: [
      MystikKapitel(
          'Ein Junge zwischen den Völkern',
          'Gurdjieff kommt in Alexandropol zur Welt, dem heutigen Gjumri in '
              'Armenien. Schon das Jahr ist unsicher, genannt werden 1866 bis '
              '1877. Er wächst in Kars auf, wo viele Sprachen und Religionen '
              'zusammenkommen. Danach will er viele Jahre durch Asien und '
              'Ägypten gereist sein, auf der Suche nach altem Wissen. Belegt '
              'ist davon fast nichts.'),
      MystikKapitel(
          'Moskau und die Flucht',
          '1912 taucht er in Moskau auf und sammelt Schüler. 1915 kommt der '
              'Schriftsteller Ouspensky dazu, 1916 der Komponist Thomas de '
              'Hartmann. Mitten in der Revolution führt er seine Gruppe über '
              'den Kaukasus nach Tiflis und Konstantinopel. Unterwegs übt sie '
              'heilige Tänze.'),
      MystikKapitel(
          'Das Institut im Wald',
          '1922 bezieht er ein großes Haus in Avon bei Fontainebleau, das '
              'Prieuré. Berühmte Leute kommen, um Ställe zu bauen, zu '
              'graben und zu tanzen. Die Schriftstellerin Katherine Mansfield '
              'stirbt dort 1923 an Tuberkulose. 1924 überlebt er einen '
              'schweren Autounfall und beginnt danach zu schreiben. 1932 '
              'schließt das Haus.'),
      MystikKapitel(
          'Rue des Colonels-Renard',
          'In Paris lehrt er in seiner kleinen Wohnung weiter, auch im Krieg. '
              'Es gibt lange Essen, Trinksprüche und unbequeme Fragen. Er '
              'stirbt am 29. Oktober 1949 in Neuilly. Seine Gruppen gibt es '
              'bis heute.'),
    ],
    stationen: [
      AktenStation('1866 bis 1877', 'Geburt, das Jahr ist unsicher'),
      AktenStation('1912', 'Erste Schüler in Moskau'),
      AktenStation('1919', 'Erstes Institut in Tiflis'),
      AktenStation('1922', 'Das Prieuré in Avon'),
      AktenStation('1924', 'Schwerer Autounfall'),
      AktenStation('1949', 'Tod bei Paris'),
    ],
    worte: [
      MystikWort(
          'All the faults in the functioning of the human machine, due to the '
              'conditions of ordinary life, increase with time, and any '
              'repairs of the machine at work can only be obtained by a '
              'constant and determined struggle against all the resulting '
              'defects.',
          Fund('in.ernet.dli.2015.127965', 30, _her),
          deutsch: 'Alle Fehler im Lauf der menschlichen Maschine, die aus '
              'dem gewöhnlichen Leben kommen, werden mit der Zeit größer. '
              'Reparieren lässt sich die laufende Maschine nur durch einen '
              'beständigen und entschlossenen Kampf gegen alle Schäden, die '
              'daraus entstehen.',
          wo: 'Aus seinem ersten gedruckten Text'),
    ],
    uebung: MystikUebung(
      titel: 'Stopp und Selbsterinnern',
      herkunft: 'Das Selbsterinnern und die Stopp-Übung gehören zu '
          'Gurdjieffs Arbeit. Bei ihm rief ein Lehrer Stopp, hier tut es der '
          'Gong.',
      vorher: 'Tu dabei etwas Einfaches, zum Beispiel aufräumen oder im '
          'Zimmer gehen. Nicht am Herd, nicht im Straßenverkehr und nicht '
          'auf der Leiter.',
      schritte: [
        MystikSchritt(
            'Weitermachen',
            'Mach ganz normal, was du tust. Beim nächsten Gong hältst du mitten '
                'in der Bewegung an.',
            60),
        MystikSchritt(
            'Stopp',
            'Halt an. Beweg dich nicht. Wie stehst du da? Welches Gesicht '
                'machst du? Was hast du gerade gedacht?',
            30),
        MystikSchritt(
            'Zwei Pfeile',
            'Mach weiter. Ein Teil der Aufmerksamkeit geht zu dem, was du '
                'tust. Der andere zu dir, der es tut. Halt beides zugleich.',
            120),
        MystikSchritt(
            'Stopp',
            'Halt an. Warst du noch da? Oder schon wieder weg? Ärgere dich '
                'nicht, sieh es nur.',
            30),
        MystikSchritt(
            'Noch einmal wach',
            'Spür deinen rechten Fuß, während du weitermachst. Er ist dein '
                'Anker. Ich bin hier.',
            120),
        MystikSchritt(
            'Letztes Stopp',
            'Halt an und atme einmal tief. Zähl nach: Wie viele Sekunden '
                'warst du wirklich wach?',
            40),
      ],
      heisst: 'Gurdjieff würde sagen: Du hast bemerkt, dass du schläfst. '
          'Genau das ist der Anfang vom Aufwachen.',
      heute: 'Such dir eine Tür aus. Jedes Mal, wenn du heute durchgehst, '
          'erinnere dich kurz an dich.',
      frage: 'Wobei bist du am schnellsten wieder eingeschlafen?',
    ),
    strittig: 'Gurdjieff konnte grob sein und nahm von reichen Schülern viel '
        'Geld. Der Autor Louis Pauwels erhob 1954 schwere Vorwürfe gegen '
        'seine Methoden. Schüler wie de Hartmann blieben ihm ihr Leben lang '
        'dankbar. Seine Reisen lassen sich kaum prüfen.',
    wege: [
      MystikWeg('Bodyscan: den Körper Stück für Stück spüren',
          'seite:bodyscan'),
    ],
    quellen: [
      AktenQuelle('Wikipedia, George Gurdjieff (englisch)',
          'https://en.wikipedia.org/wiki/George_Gurdjieff'),
      AktenQuelle(_her, 'https://archive.org/details/in.ernet.dli.2015.127965'),
    ],
  ),
  Mystiker(
    id: 'crowley',
    name: 'Aleister Crowley',
    wann: '1875 bis 1947, England, Kairo und Sizilien',
    geboren: 1875,
    kurz: 'Dichter, Bergsteiger und Magier. Die Presse nannte ihn den '
        'verdorbensten Mann der Welt.',
    stimme: 'Du willst selbst ausprobieren und nichts nur glauben. Crowley '
        'führte über alles Buch. Nimm von ihm das Tagebuch, und lies das '
        'Dunkle dazu.',
    bild: mystikBildCrowley,
    kapitel: [
      MystikKapitel(
          'Aus frommem Haus',
          'Crowley wird am 12. Oktober 1875 in Leamington Spa geboren. Die '
              'Eltern gehören zu einer strengen christlichen Gemeinschaft. '
              'Als er elf ist, stirbt der Vater, und der Sohn wendet sich '
              'gegen alles, was er gelernt hat. Ein Erbe macht ihn frei. In '
              'Cambridge schreibt er Gedichte und spielt Schach, dann '
              'klettert er in den Alpen. 1898 tritt er in den geheimen Orden '
              'der Goldenen Dämmerung ein.'),
      MystikKapitel(
          'Kairo, April 1904',
          'Auf der Hochzeitsreise in Kairo hört er nach eigener Aussage an '
              'drei Tagen, vom 8. bis 10. April, eine Stimme. Sie diktiert '
              'ihm das „Buch des Gesetzes“. Daraus wird seine Religion '
              'Thelema, das griechische Wort für Wille.'),
      MystikKapitel(
          'Berge und Tote',
          '1902 versucht er sich am K2, 1905 am Kangchendzönga. Dort '
              'verunglücken der Schweizer Alexis Pache und drei Träger '
              'tödlich. Crowley hört die Schreie und bleibt im Zelt. Später '
              'sagt er, er habe vom Abstieg abgeraten.'),
      MystikKapitel(
          'Die Abtei und das Ende',
          'Ein Arzt gibt ihm Heroin gegen Asthma, er wird süchtig. 1920 '
              'gründet er in Cefalù auf Sizilien eine Gemeinschaft. 1923 '
              'stirbt dort der junge Raoul Loveday, die Zeitung John Bull '
              'schreibt vom verdorbensten Mann der Welt, und Italien weist '
              'ihn aus. Crowley stirbt am 1. Dezember 1947 verarmt in '
              'Hastings.'),
    ],
    stationen: [
      AktenStation('1875', 'Geburt in Leamington Spa'),
      AktenStation('1898', 'Eintritt in die Goldene Dämmerung'),
      AktenStation('1904', 'Das Buch des Gesetzes in Kairo'),
      AktenStation('1909', 'Die Zeitschrift The Equinox'),
      AktenStation('1920', 'Die Abtei von Thelema in Cefalù'),
      AktenStation('1923', 'Tod von Raoul Loveday, Ausweisung'),
      AktenStation('1947', 'Tod in Hastings'),
    ],
    worte: [
      MystikWort('The method of science, the aim of religion',
          Fund('equinox-v1n1', 4, _equ),
          deutsch: 'Die Methode der Wissenschaft, das Ziel der Religion',
          wo: 'Motto seiner Zeitschrift'),
      MystikWort(
          'It is absolutely necessary that all experiments should be recorded '
              'in detail during, or immediately after, their performance.',
          Fund('equinox-v1n1', 34, _equ),
          deutsch: 'Es ist unbedingt nötig, dass alle Versuche genau '
              'aufgezeichnet werden, währenddessen oder gleich danach.',
          wo: 'Erste Regel in Liber E'),
      MystikWort('Every man and every woman is a star.',
          Fund('MagickInTheoryAndPracticeAleisterCrowley', 7, _mag),
          deutsch: 'Jeder Mann und jede Frau ist ein Stern.',
          wo: 'Aus dem Buch des Gesetzes'),
    ],
    uebung: MystikUebung(
      titel: 'Der Versuch mit Protokoll',
      herkunft: 'Das genaue Aufschreiben verlangt Crowley in Liber E. Nur '
          'diesen Teil übernehmen wir. Drogen und Rituale lassen wir weg.',
      vorher: 'Such dir eine Frage an dich selbst, zum Beispiel: Wie lange '
          'kann ich ruhig sitzen? Danach schreibst du auf, was war.',
      schritte: [
        MystikSchritt(
            'Den Stand festhalten',
            'Wie geht es dir gerade? Gib dir für Ruhe eine Zahl von eins bis '
                'zehn und merk sie dir.',
            45),
        MystikSchritt(
            'Eine Haltung wählen',
            'Setz dich so hin, dass du nichts mehr ändern musst. Ab jetzt '
                'bewegst du dich nicht. Wenn etwas schmerzt, hör auf.',
            60),
        MystikSchritt(
            'Zählen',
            'Zähl jedes Mal mit, wenn du dich doch bewegst oder bewegen '
                'willst. Nur zählen, nicht schimpfen.',
            180),
        MystikSchritt(
            'Noch einmal messen',
            'Welche Zahl hat deine Ruhe jetzt? Und wie oft wolltest du dich '
                'bewegen?',
            45),
        MystikSchritt(
            'Gleich aufschreiben',
            'Nimm die beiden Zahlen und ein Wort dazu. Schreib sie jetzt auf, '
                'nicht später. Später wird die Erinnerung schöner.',
            45),
      ],
      heisst: 'Crowley würde sagen: Glaub nichts, auch mir nicht, bevor du es '
          'geprüft und notiert hast.',
      heute: 'Schreib heute Abend drei Dinge auf, die wirklich passiert sind, '
          'ohne Deutung.',
      frage: 'Welche Zahl vorher, welche nachher, und wie oft wolltest du '
          'dich bewegen?',
    ),
    strittig: 'Crowley hat Menschen ausgenutzt, Drogen verherrlicht und sich '
        'rassistisch geäußert. Andere sehen in ihm einen '
        'der wichtigsten Magier der Neuzeit. Wir zeigen ihn, weil fast jede '
        'moderne Magie von ihm geprägt ist. Ein Vorbild ist er nicht.',
    quellen: [
      AktenQuelle('Wikipedia, Aleister Crowley (englisch)',
          'https://en.wikipedia.org/wiki/Aleister_Crowley'),
      AktenQuelle(_equ, 'https://archive.org/details/equinox-v1n1'),
      AktenQuelle(
          _mag,
          'https://archive.org/details/'
              'MagickInTheoryAndPracticeAleisterCrowley'),
    ],
  ),
];
