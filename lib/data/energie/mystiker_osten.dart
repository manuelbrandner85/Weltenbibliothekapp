// Rabia, Milarepa, Rumi and Ramakrishna.
// Facts from the linked pages, quotes from the scanned editions.

import '../akten/akten_modell.dart';
import '../verborgene_lehren/modell.dart';
import 'mystiker_bilder.dart';
import 'mystiker_modell.dart';

const _rab = 'Margaret Smith, Rabia the Mystic and her Fellow-Saints in Islam, '
    'Cambridge 1928';
const _mil = 'Milaraspa, tibetische Texte in Auswahl, übertragen von Berthold '
    'Laufer, 1922';
const _mas = 'Masnavi i Manavi, gekürzt und übersetzt von E. H. Whinfield, '
    '1898';
const _ram = 'Max Müller, Ramakrishna, His Life and Sayings, 1898';

const mystikerOsten = <Mystiker>[
  Mystiker(
    id: 'rabia',
    name: 'Rabia von Basra',
    wann: 'um 716 bis 801, Basra',
    geboren: 716,
    kurz: 'Erzählt wird von einer Sklavin, die Gott liebte, ohne etwas dafür '
        'zu wollen.',
    stimme: 'Du liebst, ohne aufzurechnen. Rabia wollte weder Lohn noch '
        'Schutz, nur den Geliebten selbst. Diese Freiheit suchst du auch.',
    bild: mystikBildRabia,
    kapitel: [
      MystikKapitel(
          'Die vierte Tochter',
          'Was man über Rabia erzählt, stammt fast alles aus viel späterer '
              'Zeit, vor allem vom Dichter Attar. Nach ihm kommt sie in '
              'einem bitterarmen Haus in Basra zur Welt, als vierte Tochter. '
              'In der Nacht der Geburt gibt es nicht einmal Öl für eine '
              'Lampe.'),
      MystikKapitel(
          'Verkauft',
          'In einer Hungersnot verliert sie die Familie und wird als Sklavin '
              'verkauft. Am Tag arbeitet sie, in der Nacht betet sie. Eines '
              'Nachts sieht ihr Herr sie beten, und über ihr steht ein Licht. '
              'Am Morgen lässt er sie frei.'),
      MystikKapitel(
          'Ein Krug, eine Matte, ein Ziegel',
          'Danach lebt sie in großer Armut. Erzählt wird von einem '
              'zerbrochenen Krug, einer alten Matte und einem Ziegel als '
              'Kopfkissen. Männer von Rang wollen sie heiraten, sie lehnt '
              'ab. Gelehrte sitzen bei ihr und gehen mit neuen Fragen '
              'heim.'),
      MystikKapitel(
          'Liebe ohne Lohn',
          'Vor Rabia sprachen viele Fromme vor allem von der Furcht vor Gott. '
              'Ihr Name steht bei den Sufis für eine andere Haltung: Gott '
              'lieben, weder aus Angst vor der Hölle noch aus Hoffnung auf '
              'das Paradies.'),
    ],
    stationen: [
      AktenStation('um 716', 'Geburt in Basra'),
      AktenStation('Legende', 'Sklavin, dann freigelassen'),
      AktenStation('801', 'Tod in Basra'),
      AktenStation('um 1200', 'Attar schreibt ihre Legende auf'),
    ],
    worte: [
      MystikWort(
          'It is the Lord of the house whom I need, what have I to do with '
              'the house?',
          Fund('hiddenlantern-rabia-the-mystic', 41, _rab, nurLink: true),
          deutsch: 'Den Herrn des Hauses brauche ich. Was soll ich mit dem '
              'Haus?',
          wo: 'Auf dem Weg nach Mekka, mit dem Haus ist die Kaaba gemeint'),
      MystikWort('The Neighbour first, and then the House.',
          Fund('hiddenlantern-rabia-the-mystic', 183, _rab, nurLink: true),
          deutsch: 'Erst der Nachbar, dann das Haus.',
          wo: 'Antwort auf die Frage nach dem Paradies'),
    ],
    uebung: MystikUebung(
      titel: 'Beten, ohne zu bitten',
      herkunft: 'Die Haltung ist die von Rabia: nichts wollen, weder Lohn '
          'noch Schutz. Die Schritte sind für die App.',
      vorher: 'Du brauchst dafür keine bestimmte Religion. Richte dich an '
          'das, was dir heilig ist.',
      schritte: [
        MystikSchritt(
            'Still werden',
            'Setz dich hin, wie du bist. Du musst nicht würdig sein und nicht '
                'fromm.',
            60),
        MystikSchritt(
            'Die Bitten ablegen',
            'Welche Bitte trägst du mit dir herum? Leg sie neben dich. Sie ist '
                'nicht verboten, sie hat nur gerade Pause.',
            90),
        MystikSchritt(
            'Die Angst ablegen',
            'Gibt es etwas, vor dem du dich schützen willst? Leg auch das '
                'neben dich.',
            90),
        MystikSchritt(
            'Nur zuwenden',
            'Jetzt wende dich dem zu, was du liebst. Ohne Grund. Wenn Worte '
                'kommen, nimm einfache: Du bist da. Ich bin da.',
            180),
        MystikSchritt(
            'Den Nachbarn sehen',
            'Rabia sagt: Erst der Nachbar, dann das Haus. Denk zum Schluss '
                'an einen Menschen in deiner Nähe und wünsch ihm Gutes.',
            60),
      ],
      heisst: 'Rabia würde sagen: Liebe, die etwas will, ist noch ein Handel. '
          'Du hast eben einen Moment ohne Handel geübt.',
      heute: 'Tu heute jemandem etwas Gutes und erwarte nicht einmal ein '
          'Danke.',
      frage: 'Wie fühlt es sich an, um nichts zu bitten?',
    ),
    strittig: 'Von Rabia selbst ist keine Zeile erhalten. Auch ihre '
        'Begegnungen mit dem Gelehrten Hasan von Basra lassen sich nicht '
        'belegen. Was wir haben, sind Geschichten. Sie zeigen, wie die Sufis '
        'sie sahen.',
    wege: [
      MystikWeg('Rabias berühmtes Gebet bei den Vergessenen Meistern',
          'meister:rabia'),
      MystikWeg('Al-Halladsch, der für seine Liebe starb', 'meister:halladsch'),
    ],
    quellen: [
      AktenQuelle('Wikipedia, Rabia of Basra (englisch)',
          'https://en.wikipedia.org/wiki/Rabia_of_Basra'),
      AktenQuelle(_rab,
          'https://archive.org/details/hiddenlantern-rabia-the-mystic'),
    ],
  ),
  Mystiker(
    id: 'milarepa',
    name: 'Milarepa',
    wann: '1052 bis 1135, Tibet',
    geboren: 1052,
    kurz: 'Aus dem Zauberer, der Menschen getötet haben soll, wurde Tibets '
        'beliebtester Heiliger.',
    stimme: 'Du trägst etwas mit dir, das du bereust, oder du willst dich '
        'gründlich ändern. Milarepa zeigt, dass kein Anfang zu dunkel ist.',
    bild: mystikBildMilarepa,
    kapitel: [
      MystikKapitel(
          'Rache',
          'Milarepas Leben kennen wir aus einer Erzählung, die rund '
              'dreihundertfünfzig Jahre später entstand. Danach stirbt sein '
              'Vater früh, und Onkel und Tante nehmen der Familie alles. Die '
              'Mutter will Rache. Der Sohn lernt Zauberei, lässt ein Haus '
              'über den Verwandten einstürzen und schickt Hagel auf die '
              'Felder.'),
      MystikKapitel(
          'Die Türme',
          'Dann packt ihn die Reue. Er sucht den Lehrer Marpa. Der nimmt ihn '
              'nicht an, er lässt ihn schuften. Immer wieder soll Milarepa '
              'einen Turm bauen, einreißen und neu bauen. Am Ende steht der '
              'neunstöckige Sekar Guthog, den man heute noch zeigt. Erst als '
              'Milarepa am Ende ist, bekommt er die Unterweisung.'),
      MystikKapitel(
          'Die Höhlen',
          'Er zieht sich in die Berge zurück und lebt in Höhlen, nur mit '
              'einem Baumwolltuch bekleidet. Daher kommt sein Name, Mila im '
              'Baumwollkleid. Er übt jahrelang, und als die Tante von früher '
              'vor ihm steht, vergibt er ihr.'),
      MystikKapitel(
          'Der Sänger',
          'Milarepa lehrt mit Liedern. Gampopa und Rechungpa tragen seine '
              'Lehre weiter. Die Sammlung der „Hunderttausend Gesänge“ wird in '
              'Tibet bis heute geliebt, und seine Geschichte wird immer neu '
              'erzählt.'),
    ],
    stationen: [
      AktenStation('1052', 'Geburt in Westtibet nach der Überlieferung'),
      AktenStation('Jugend', 'Zauberei und Rache'),
      AktenStation('Danach', 'Turmbau bei Marpa'),
      AktenStation('Später', 'Leben in Höhlen, erste Schüler'),
      AktenStation('1135', 'Tod nach der Überlieferung'),
      AktenStation('um 1490', 'Tsangnyön Heruka schreibt die Lebensgeschichte'),
    ],
    worte: [
      MystikWort(
          'Dies Meditieren in der Einsamkeit / Ist ein Führer, um die Bodhi '
              'zu erreichen.',
          Fund('milaraspatibeti00milgoog', 49, _mil),
          wo: 'Aus einem Lied, Bodhi heißt Erwachen'),
      MystikWort(
          'Dies einfache Baumwolltuch, das nicht kalt noch warm ist, / Ist ein '
              'Führer, um auf Wünsche zu verzichten.',
          Fund('milaraspatibeti00milgoog', 49, _mil),
          wo: 'Aus demselben Lied'),
      MystikWort(
          'Die Erleuchtung durch die Meditation ist wie die Strömung eines '
              'Flusses.',
          Fund('milaraspatibeti00milgoog', 26, _mil),
          wo: 'Aus einem anderen Lied'),
    ],
    uebung: MystikUebung(
      titel: 'Den Geist anschauen',
      herkunft: 'In Milarepas Schule schaut man direkt auf den eigenen Geist. '
          'Dies ist eine einfache Form zum Kennenlernen, keine Einweihung.',
      vorher: 'Setz dich aufrecht hin und lass die Augen halb offen. Der Atem '
          'läuft von allein.',
      schritte: [
        MystikSchritt(
            'Sitzen wie ein Berg',
            'Der Rücken ist aufrecht, die Schultern sind weich. Du sitzt da '
                'wie ein Berg, um den das Wetter zieht.',
            60),
        MystikSchritt(
            'Gedanken kommen lassen',
            'Halt keinen Gedanken auf. Schau, wie der nächste auftaucht. '
                'Woher kommt er?',
            120),
        MystikSchritt(
            'Den Fluss sehen',
            'Milarepa vergleicht das Üben mit der Strömung eines Flusses. '
                'Du sitzt am Ufer. Alles darf vorbeiziehen.',
            150),
        MystikSchritt(
            'Wer schaut?',
            'Dreh den Blick um. Wer ist es, der die Gedanken sieht? Such '
                'keine Antwort in Worten.',
            150),
        MystikSchritt(
            'Ein Ton zum Schluss',
            'Milarepa hätte gesungen. Summ einen einzigen Ton, so lange du '
                'ausatmest. Dann hör, wie es still wird.',
            60),
      ],
      heisst: 'Milarepa würde sagen: Du bist nicht das Wetter. Auch schlimme '
          'Gedanken ziehen vorbei, wenn du sie nicht festhältst.',
      heute: 'Gibt es etwas, das du wiedergutmachen kannst? Fang heute mit '
          'dem kleinsten Stück an.',
      frage: 'Welcher Gedanke kam immer wieder?',
    ),
    strittig: 'Der Forscher Andrew Quintman sagt, dass man über den Milarepa '
        'der Geschichte sehr wenig sicher weiß. Schon seine Lebensdaten '
        'werden verschieden angegeben. Die berühmte Lebensgeschichte ist ein '
        'Kunstwerk, kein Protokoll.',
    quellen: [
      AktenQuelle('Wikipedia, Milarepa (englisch)',
          'https://en.wikipedia.org/wiki/Milarepa'),
      AktenQuelle(_mil, 'https://archive.org/details/milaraspatibeti00milgoog'),
    ],
  ),
  Mystiker(
    id: 'rumi',
    name: 'Rumi',
    wann: '1207 bis 1273, Konya',
    geboren: 1207,
    kurz: 'Ein Prediger traf einen Wanderer und wurde zum Dichter der Liebe.',
    stimme: 'Du fühlst zuerst und denkst danach. Musik, Sehnsucht und Liebe '
        'öffnen dir mehr als jede Erklärung. Das ist Rumis Weg.',
    bild: mystikBildRumi,
    kapitel: [
      MystikKapitel(
          'Auf der Flucht',
          'Dschalal ad-Din wird am 30. September 1207 im Osten des damaligen '
              'persischen Sprachraums geboren, in der Gegend von Balch. Der '
              'Vater ist ein bekannter Prediger. Die Familie verlässt die '
              'Heimat, bevor die Mongolen kommen, zieht jahrelang nach Westen '
              'und kommt schließlich nach Konya in der heutigen Türkei. Nach '
              'dem Tod des Vaters übernimmt Rumi dessen Schule.'),
      MystikKapitel(
          'Schams',
          'Im Herbst 1244 begegnet er dem Wanderderwisch Schams von Täbris. '
              'Die beiden ziehen sich zurück und reden tagelang. Rumi lässt '
              'seine Schüler warten, und die sind eifersüchtig. Schams '
              'verschwindet einmal, kommt wieder und verschwindet dann für '
              'immer. Manche sagen, er sei ermordet worden.'),
      MystikKapitel(
          'Aus Schmerz wird Gesang',
          'Rumi sucht ihn und findet ihn nicht, außer in sich selbst. Er '
              'dichtet, hört Musik und dreht sich dazu. Rund 35.000 Verse '
              'sammelt sein Diwan, der den Namen von Schams trägt. Später '
              'diktiert er das Masnavi, ein Lehrgedicht mit über 25.000 '
              'Versen voller Geschichten.'),
      MystikKapitel(
          'Die Hochzeitsnacht',
          'Rumi stirbt am 17. Dezember 1273 in Konya. Seine Schüler nennen '
              'diesen Tag Hochzeitsnacht, denn er geht zum Geliebten. Aus '
              'seinem Kreis entsteht der Orden der Mevlevi, die drehenden '
              'Derwische. Bis heute feiern sie jedes Jahr im Dezember in '
              'Konya.'),
    ],
    stationen: [
      AktenStation('1207', 'Geburt in der Gegend von Balch'),
      AktenStation('um 1231', 'Er übernimmt die Schule des Vaters'),
      AktenStation('1244', 'Begegnung mit Schams'),
      AktenStation('Danach', 'Schams verschwindet, der Diwan entsteht'),
      AktenStation('1273', 'Tod in Konya, die Hochzeitsnacht'),
    ],
    worte: [
      MystikWort(
          'I regard not the words that are spoken, but the heart that offers '
              'them.',
          Fund('masnaviimanavi', 131, _mas),
          deutsch: 'Ich achte nicht auf die gesprochenen Worte, sondern auf '
              'das Herz, das sie darbringt.',
          wo: 'Gott spricht zu Mose, nachdem der einen Hirten getadelt hat'),
      MystikWort('I do not require fine words, but a burning heart.',
          Fund('masnaviimanavi', 131, _mas),
          deutsch: 'Ich brauche keine schönen Worte, sondern ein brennendes '
              'Herz.',
          wo: 'Aus derselben Geschichte von Mose und dem Hirten'),
    ],
    uebung: MystikUebung(
      titel: 'Hören, bis das Herz antwortet',
      herkunft: 'Bei den Mevlevi heißt das Hören Sama. Dazu gehört das '
          'Drehen, das man bei Lehrern lernt. Hier üben wir nur das Hören.',
      vorher: 'Such dir unten einen Klang aus oder hör auf die Geräusche in '
          'deinem Raum. Setz dich so, dass du dich frei bewegen kannst.',
      schritte: [
        MystikSchritt(
            'Die Hand aufs Herz',
            'Leg eine Hand auf die Brust. Spür, wie sie sich hebt und senkt.',
            60),
        MystikSchritt(
            'Nur hören',
            'Hör auf den Klang oder auf die Stille. Frag nicht, was er '
                'bedeutet. Lass ihn an dich heran.',
            120),
        MystikSchritt(
            'Die Sehnsucht finden',
            'Wonach sehnst du dich, wenn es ganz still ist? Bei Rumi klagt '
                'die Flöte, weil man sie vom Schilf getrennt hat. Lass deine '
                'Sehnsucht da sein.',
            120),
        MystikSchritt(
            'Eine kleine Bewegung',
            'Wenn dein Körper sich wiegen will, lass ihn. Ganz klein reicht. '
                'Bleib sitzen, wenn dir schnell schwindlig wird.',
            120),
        MystikSchritt(
            'Ein ungeschliffener Satz',
            'Sag dem, was du liebst, einen einzigen Satz. Er muss nicht schön '
                'sein.',
            60),
      ],
      heisst: 'Rumi würde sagen: Deine Sehnsucht ist kein Mangel. Sie ist der '
          'Weg selbst.',
      heute: 'Hör heute ein Lied, das dich berührt, von Anfang bis Ende, ohne '
          'etwas nebenher zu tun.',
      frage: 'Welchen ungeschliffenen Satz hast du gesagt?',
    ),
    strittig: 'Viele Rumi-Sprüche im Netz sind sehr freie Nachdichtungen. Der '
        'gläubige Muslim, der er war, kommt darin oft nicht vor. Hier stehen '
        'Stellen aus einer Übersetzung von 1898, übertragen aus dem '
        'Englischen.',
    wege: [
      MystikWeg('Das Lied der Rohrflöte, Zeile für Zeile',
          'schrift:rumi_rohrfloete'),
      MystikWeg('Hafis und die Rose', 'schrift:hafis_rose'),
    ],
    quellen: [
      AktenQuelle(
          'Wikipedia, Rumi',
          'https://de.wikipedia.org/wiki/Dschal%C4%81l_ad-D%C4%ABn_Muhammad_'
              'R%C5%ABm%C4%AB'),
      AktenQuelle(_mas, 'https://archive.org/details/masnaviimanavi'),
    ],
  ),
  Mystiker(
    id: 'ramakrishna',
    name: 'Ramakrishna',
    wann: '1836 bis 1886, Bengalen',
    geboren: 1836,
    kurz: 'Ein Tempelpriester, der viele Religionen übte und überall '
        'denselben Gott fand.',
    stimme: 'Du findest in vielen Wegen etwas Wahres und willst dich nicht '
        'festlegen lassen. Ramakrishna ist sie der Reihe nach gegangen und '
        'fand überall dasselbe.',
    bild: mystikBildRamakrishna,
    kapitel: [
      MystikKapitel(
          'Kraniche vor einer Wolke',
          'Er wird am 18. Februar 1836 in Kamarpukur geboren, einem Dorf in '
              'Bengalen. Mit zehn oder elf Jahren sieht er weiße Kraniche vor '
              'einer schwarzen Gewitterwolke und fällt vor Glück in '
              'Ohnmacht. So erzählt er es später selbst.'),
      MystikKapitel(
          'Der Priester der Kali',
          '1852 kommt er nach Kalkutta. 1855 wird der große Tempel von '
              'Dakshineswar eröffnet, gestiftet von der reichen Witwe Rani '
              'Rasmani. Dort dient er bald der Göttin Kali. Er will sie '
              'nicht nur verehren, er will sie sehen, und vergisst darüber '
              'Schlaf und Essen. Viele halten ihn für verrückt. 1859 wird er '
              'mit Sarada Devi verheiratet, die später selbst als Heilige '
              'verehrt wird.'),
      MystikKapitel(
          'Ein Weg nach dem anderen',
          'Jetzt geht er planmäßig vor. Er übt Tantra und die Liebe zu '
              'Krishna. 1865 führt ihn der Mönch Tota Puri in die Lehre ein, '
              'dass alles eins ist. Danach lebt er eine Zeit lang nach dem '
              'Islam und wendet sich auch Christus zu. Sein Ergebnis: Die '
              'Wege sind verschieden, das Ziel ist eins.'),
      MystikKapitel(
          'Die Schüler',
          'In den letzten Jahren kommen junge Leute aus Kalkutta zu ihm, '
              'darunter Narendranath Datta. Als Swami Vivekananda trägt der '
              'die Lehre später in die Welt. Ramakrishna erkrankt an '
              'Kehlkopfkrebs und stirbt in der Nacht zum 16. August '
              '1886.'),
    ],
    stationen: [
      AktenStation('1836', 'Geburt in Kamarpukur'),
      AktenStation('1855', 'Der Tempel von Dakshineswar wird eröffnet'),
      AktenStation('1859', 'Heirat mit Sarada Devi'),
      AktenStation('1865', 'Lehrzeit bei Tota Puri'),
      AktenStation('1886', 'Tod bei Kalkutta'),
      AktenStation('1898', 'Max Müller macht seine Worte in Europa bekannt'),
    ],
    worte: [
      MystikWort(
          'Many are the names of God, and infinite the forms that lead us to '
              'know Him. In whatsoever name or form you desire to call Him, '
              'in that very form and name you will see Him.',
          Fund('in.ernet.dli.2015.163505', 105, _ram),
          deutsch: 'Viele Namen hat Gott, und endlos sind die Formen, die uns '
              'zu ihm führen. In dem Namen und in der Form, in der du ihn '
              'rufen willst, wirst du ihn sehen.',
          wo: 'Spruch 4 der Sammlung'),
      MystikWort(
          'A boat may stay in the water, but water should not stay in the '
              'boat. An aspirant may live in the world, but the world should '
              'not live in him.',
          Fund('in.ernet.dli.2015.163505', 175, _ram),
          deutsch: 'Ein Boot darf im Wasser sein, aber das Wasser soll nicht '
              'im Boot sein. Wer sucht, darf in der Welt leben, aber die Welt '
              'soll nicht in ihm leben.',
          wo: 'Spruch 301 der Sammlung'),
    ],
    uebung: MystikUebung(
      titel: 'Einen Namen wiederholen',
      herkunft: 'Das Wiederholen eines heiligen Namens heißt in Indien Japa '
          'und gehört zu Ramakrishnas Alltag. Die Kurzform ist für die App.',
      vorher: 'Wähl einen Namen oder ein Wort, das dir heilig ist. Gott, '
          'Mutter, Licht oder Frieden, was für dich stimmt.',
      schritte: [
        MystikSchritt(
            'Das Wort wählen',
            'Bleib bei dem ersten Wort, das sich warm anfühlt. Du musst es '
                'niemandem erklären.',
            45),
        MystikSchritt(
            'Leise sprechen',
            'Sag das Wort leise bei jedem Ausatmen. Lass dir Zeit.',
            120),
        MystikSchritt(
            'Nur flüstern',
            'Jetzt bewegen sich nur noch die Lippen. Wenn du abschweifst, '
                'fang einfach wieder an.',
            120),
        MystikSchritt(
            'Innen',
            'Der Mund ist still, das Wort klingt innen weiter. Vielleicht '
                'schlägt es im Takt deines Herzens.',
            150),
        MystikSchritt(
            'Das Wort loslassen',
            'Hör auf zu sprechen, auch innerlich. Schau, was übrig bleibt.',
            75),
      ],
      heisst: 'Ramakrishna würde sagen: Der Name ist nur das Boot. Wichtig '
          'ist, dass du losfährst.',
      heute: 'Lies heute einen kurzen Text aus einer Religion, die nicht '
          'deine ist, und such darin einen Satz, dem du zustimmst.',
      frage: 'Welches Wort hast du gewählt, und warum gerade dieses?',
    ),
    strittig: 'Schon Zeitgenossen stritten, ob seine Zustände heilig oder '
        'krankhaft waren. Auch das Buch „Kali’s Child“ von Jeffrey Kripal, '
        'das seine Mystik erotisch deutet, wird bis heute heftig '
        'bestritten.',
    wege: [
      MystikWeg('Mantras hören und mitsprechen', 'seite:mantras'),
      MystikWeg('Lalla aus Kaschmir', 'meister:lalla'),
    ],
    quellen: [
      AktenQuelle('Wikipedia, Ramakrishna (englisch)',
          'https://en.wikipedia.org/wiki/Ramakrishna'),
      AktenQuelle(_ram, 'https://archive.org/details/in.ernet.dli.2015.163505'),
    ],
  ),
];
