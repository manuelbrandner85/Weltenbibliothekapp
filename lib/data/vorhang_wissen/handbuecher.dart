// Real manuals of influence, released or published long ago. Each entry names
// the trick and how to notice it. Meant for protection: the chapters with
// violence or technical sabotage are left out.

import '../../services/original_werk.dart';
import 'original_eintrag.dart';

const _wikiEn = 'https://en.wikipedia.org/wiki/';
const _sabotage = 'SimpleSabotageFieldManualStrategicServicesProvisional';

final handbuecher = <OriginalEintrag>[
  OriginalEintrag(
    id: 'fm33',
    titel: 'Psychologische Operationen, US-Armee',
    kurz: 'Das Feldhandbuch FM 33-1 von 1979 erklärt jeden Trick mit Namen',
    bild: 'wissen_vorhang/fm33.webp',
    bildText: 'Titelseite des Feldhandbuchs FM 33-1',
    belegt: 'Die US-Armee brachte ihren Fachleuten mit diesem Buch bei, wie '
        'man Stimmungen lenkt. Anhang I zählt die Techniken auf. Dort steht '
        'auch, wozu das Wissen noch gut ist: um die Tricks des Gegners zu '
        'durchschauen. Genau dafür kannst du es heute nutzen.',
    werke: [
      OriginalWerk(
        titel: 'FM 33-1, Psychological Operations',
        herkunft: 'Internet Archive, US-Armee 1979, gemeinfrei',
        url: archivSeite('FM33-1PsychologicalOperations'),
        manifest: archivManifest('FM33-1PsychologicalOperations'),
        start: 242,
        satz: 'Hier beginnt Anhang I mit den Techniken.',
        erklaerungen: const {
          115: 'Der Mitläufer-Effekt: Wenn einige zustimmen, ziehen andere '
              'nach.',
          242: 'Der Anfang von Anhang I. Im ersten Satz steht, dass man die '
              'Techniken auch kennen soll, um die des Gegners aufzudecken.',
          243: 'Ablehnung wecken und glänzende Allgemeinplätze: große Worte, '
              'denen kaum jemand widerspricht.',
          244: 'Beschimpfen und Schuldige benennen. Das Handbuch rät hier '
              'selbst zur Vorsicht, weil es nach hinten losgehen kann.',
          245: 'Vertraute Wörter wie Heimat, Familie und Kinder sollen warme '
              'Gefühle auf den Redner übertragen.',
          246: 'Berühmte und angesehene Leute als Zeugen.',
          247: 'Andeutungen: Man sagt nichts Falsches, lässt aber den '
              'Verdacht wachsen.',
          248: 'Schuld durch Nähe und Gerüchte. Auch ein Foto kann andeuten, '
              'was niemand auszusprechen wagt.',
          249: 'Vereinfachen: eine einfache Antwort auf eine schwierige '
              'Frage, ohne jedes Vielleicht.',
        },
      ),
    ],
    punkteTitel: 'Die Tricks und woran du sie erkennst',
    punkte: const [
      (
        'Glänzende Allgemeinplätze',
        'Freiheit, Ehre, Zukunft: Alle nicken, keiner fragt nach. Frage: Was '
            'genau soll passieren, wer bezahlt es und bis wann?'
      ),
      (
        'Alle machen mit',
        'Du sollst glauben, du bist der Letzte. Frage: Wie viele sind es '
            'wirklich und wer hat gezählt?'
      ),
      (
        'Der berühmte Zeuge',
        'Ein bekanntes Gesicht leiht der Sache sein Ansehen. Frage: Kennt sich '
            'die Person damit aus und wird sie dafür bezahlt?'
      ),
      (
        'Schuld durch Nähe',
        'Jemand steht auf einem Foto neben einem Schurken. Frage: Was hat er '
            'selbst getan und was belegt das Bild?'
      ),
      (
        'Nur die halbe Karte',
        'Es stimmt alles, aber das Wichtigste fehlt. Frage: Was würde die '
            'andere Seite dazu sagen?'
      ),
      (
        'Das kleinere Übel',
        'Es gibt angeblich nur zwei Wege, und der andere ist schlimmer. '
            'Frage: Wer hat die übrigen Wege gestrichen?'
      ),
    ],
    quellen: [
      (
        'Internet Archive, das ganze Handbuch',
        archivSeite('FM33-1PsychologicalOperations')
      ),
    ],
  ),
  OriginalEintrag(
    id: 'sabotage',
    titel: 'Einfache Sabotage, OSS 1944',
    kurz: 'Wie man eine Firma mit Sitzungen lahmlegt',
    bild: 'wissen_vorhang/sabotage.webp',
    bildText: 'Titelseite des Handbuchs von 1944',
    belegt: 'Das OSS, der Vorläufer der CIA, druckte das Heft am 17. Januar '
        '1944 für Helfer im besetzten Europa. Der Geheimdienst CIA gab es 2008 '
        'frei. Berühmt wurde ein Abschnitt ohne jedes Werkzeug: Er beschreibt, '
        'wie man einen Betrieb allein durch Reden, Ausschüsse und Papier '
        'bremst. Ob das im Krieg gewirkt hat, ist kaum belegt.',
    werke: [
      OriginalWerk(
        titel: 'Simple Sabotage Field Manual',
        herkunft: 'Internet Archive, OSS 1944, Auszug, gemeinfrei',
        url: archivSeite(_sabotage),
        start: 5,
        seiten: [
          for (var n = 0; n <= 4; n++) archivScan(_sabotage, _sabotage, n),
          archivScan(_sabotage, _sabotage, 31, ausschnitt: '0,24,100,65'),
          archivScan(_sabotage, _sabotage, 32),
          archivScan(_sabotage, _sabotage, 33, ausschnitt: '0,9,100,47'),
        ],
        satz: 'Wir zeigen die Einleitung und die Seiten über Sitzungen und '
            'Büros.',
        erklaerungen: const {
          2: 'Das Vorwort vom 17. Januar 1944.',
          5: 'Der berühmte Abschnitt: alles über den Dienstweg, lange Reden, '
              'Ausschüsse mit mindestens fünf Leuten, Streit um einzelne '
              'Wörter.',
          6: 'Ratschläge für Vorgesetzte: Anordnungen nur schriftlich, '
              'Unwichtiges zuerst, Sitzungen genau dann, wenn viel zu tun '
              'ist.',
          7: 'Mehr Papier, mehr Unterschriften: Drei Leute sollen genehmigen, '
              'wo einer reicht.',
        },
      ),
    ],
    punkteTitel: 'Woran du es heute bemerkst',
    punkte: const [
      (
        'Alles in den Ausschuss',
        'Eine Frage wird immer weiter vertagt. Hilft: Wer entscheidet und bis '
            'wann?'
      ),
      (
        'Noch einmal von vorn',
        'Was beschlossen war, wird neu aufgerollt. Hilft: ein kurzes '
            'Protokoll, das alle gesehen haben.'
      ),
      (
        'Streit um Wörter',
        'Über Formulierungen wird länger geredet als über die Sache. Hilft: '
            'erst die Sache entscheiden, dann den Text.'
      ),
      (
        'Regeln bis zum letzten Buchstaben',
        'Die Vorschrift wird wichtiger als ihr Zweck. Hilft: nach dem Zweck '
            'fragen.'
      ),
    ],
    quellen: [
      (
        'Wikipedia, Simple Sabotage Field Manual (englisch)',
        '${_wikiEn}Simple_Sabotage_Field_Manual'
      ),
      ('Internet Archive, Scan', archivSeite(_sabotage)),
    ],
    hinweis: 'Die Seiten über Beschädigung von Technik lassen wir weg.',
  ),
  OriginalEintrag(
    id: 'bernays',
    titel: 'Propaganda von Edward Bernays',
    kurz: 'Das Buch von 1928, das die moderne Werbung erklärt',
    bild: 'wissen_vorhang/bernays.webp',
    bildText: 'Seite aus der Ausgabe von 1928',
    belegt: 'Edward Bernays war Berater für Öffentlichkeitsarbeit. Gleich im '
        'ersten Kapitel schreibt er von einer unsichtbaren Regierung, die den '
        'Geschmack und die Gedanken der Masse formt. Er hielt das für nötig '
        'und machte daraus einen Beruf. Er empfahl, nicht das Produkt '
        'anzupreisen, sondern die Gewohnheit zu verändern, aus der der Wunsch '
        'danach entsteht.',
    werke: [
      OriginalWerk(
        titel: 'Propaganda',
        herkunft: 'Internet Archive, New York 1928, in den USA gemeinfrei',
        url: archivSeite('propaganda00bern_0'),
        manifest: archivManifest('propaganda00bern_0'),
        start: 12,
        satz: 'Hier beginnt das erste Kapitel: Das Chaos ordnen.',
        erklaerungen: const {
          12: 'Der berühmte Anfang. Bernays schreibt von Menschen, die den '
              'unsichtbaren Mechanismus der Gesellschaft lenken.',
          13: 'Wenige, die den Geist der Masse verstehen, ziehen nach Bernays '
              'die Fäden.',
          40: 'Man muss nicht alle überzeugen. Es genügt, die Anführer '
              'kleiner Gruppen zu gewinnen.',
          55: 'Menschen wollen Dinge oft nicht wegen ihres Nutzens, sondern '
              'weil sie für etwas anderes stehen.',
          57: 'Bernays vergleicht alte und neue Werbung. Das alte Vorbild '
              'sagt: Kauf dieses Klavier, sofort.',
          59: 'Der neue Weg: Man macht das Musikzimmer zur Mode. Dann kommt '
              'der Kunde von selbst auf die Idee, ein Klavier zu kaufen.',
        },
      ),
    ],
    punkteTitel: 'Die Tricks und woran du sie erkennst',
    punkte: const [
      (
        'Den Anführer gewinnen',
        'Nicht dich spricht man an, sondern den, dem du folgst. Frage: Warum '
            'reden gerade alle meine Vorbilder darüber?'
      ),
      (
        'Die Mode vor der Ware',
        'Erst wird ein Lebensgefühl verkauft, das Produkt kommt später. '
            'Frage: Wollte ich das schon vor einem Monat?'
      ),
      (
        'Das Ding als Zeichen',
        'Ein Auto steht für Erfolg, ein Duft für Liebe. Frage: Was bleibt, '
            'wenn ich das Zeichen wegdenke?'
      ),
    ],
    quellen: const [
      (
        'Wikipedia, Propaganda (englisch)',
        '${_wikiEn}Propaganda_(book)'
      ),
    ],
  ),
  OriginalEintrag(
    id: 'kubark',
    titel: 'KUBARK, Verhörhandbuch der CIA',
    kurz: 'Freigegebene Seiten von 1963 über Gesprächstricks',
    bild: 'wissen_vorhang/kubark.webp',
    bildText: 'Titelblatt des Handbuchs mit Freigabestempel',
    belegt: 'KUBARK war der Deckname der CIA für sich selbst. Das Handbuch vom '
        'Juli 1963 wurde im Januar 1997 freigegeben. Die Zeitung Baltimore Sun '
        'hatte 1994 danach gefragt. Es enthält auch Kapitel über Zwang, aus '
        'denen spätere Anleitungen für Lateinamerika entstanden. Dafür wurde '
        'die CIA scharf kritisiert. Wir zeigen nur Seiten über Gesprächstricks, '
        'damit du sie erkennst.',
    werke: [
      OriginalWerk(
        titel: 'KUBARK Counterintelligence Interrogation',
        herkunft: 'Internet Archive, CIA 1963, Auszug, gemeinfrei',
        url: archivSeite('kubark-full'),
        seiten: [
          for (final n in const [2, 3, 71, 76, 77, 80])
            archivScan('kubark-full', 'Kubark%20Full', n),
        ],
        satz: 'Sechs Seiten aus dem freigegebenen Handbuch.',
        erklaerungen: const {
          0: 'Das Titelblatt.',
          1: 'Das Inhaltsverzeichnis.',
          2: '„Niemand liebt dich“: Man sagt dem Befragten, alle hätten schon '
              'gegen ihn ausgesagt. Darunter „Das allsehende Auge“: Man tut, '
              'als wüsste man längst alles.',
          3: '„Iwan ist ein Trottel“: Man lobt den Befragten und macht seine '
              'eigenen Leute schlecht.',
          4: 'Der böse und der gute Polizist, im Handbuch „Mutt and Jeff“.',
          5: '„Alice im Wunderland“: sinnlose Fragen, bis nichts mehr einen '
              'Zusammenhang hat.',
        },
      ),
    ],
    punkteTitel: 'Die Tricks und woran du sie erkennst',
    punkte: const [
      (
        'Ich weiß schon alles',
        'Jemand tut so, als müsstest du nur noch bestätigen. Das gibt es auch '
            'am Telefon bei Betrügern. Hilft: Frage, was genau er weiß, und '
            'bestätige nichts.'
      ),
      (
        'Guter und böser Partner',
        'Einer schimpft, der andere ist nett. Beide wollen dasselbe. Hilft: '
            'nur auf die Forderung schauen, nicht auf den Ton.'
      ),
      (
        'Die anderen haben dich verraten',
        'Du sollst dich allein fühlen und deshalb reden. Hilft: Zeit nehmen '
            'und selbst bei den anderen nachfragen.'
      ),
      (
        'Verwirrung',
        'Zu viele Fragen auf einmal, bis du irgendetwas zustimmst. Hilft: '
            'unterbrechen und alles schriftlich verlangen.'
      ),
    ],
    quellen: const [
      (
        'Wikipedia, Verhörhandbücher von US-Armee und CIA (englisch)',
        '${_wikiEn}U.S._Army_and_CIA_interrogation_manuals'
      ),
    ],
    hinweis: 'Die Kapitel über Zwang und Gewalt lassen wir bewusst weg.',
  ),
];
