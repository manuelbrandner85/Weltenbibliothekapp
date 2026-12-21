// Hildegard, Eckhart, Teresa, John of the Cross, Böhme and Swedenborg.
// Facts from the linked pages, quotes from the scanned editions.

import '../akten/akten_modell.dart';
import '../verborgene_lehren/modell.dart';
import 'mystiker_bilder.dart';
import 'mystiker_modell.dart';

const _hilde = 'Hildegard von Bingen, Ursachen und Behandlung der '
    'Krankheiten, übersetzt von Hugo Schulz, 1933';
const _eck = 'Meister Eckharts mystische Schriften, übertragen von Gustav '
    'Landauer, 1903';
const _mor = 'Las Moradas de Santa Teresa de Jesús, spanische Ausgabe';
const _nacht = 'The Dark Night of the Soul, übersetzt von David Lewis, 1908';
const _boe = 'Jakob Böhmes sämmtliche Werke, Band 1, Leipzig 1831';
const _swe = 'Emanuel Swedenborg, Heaven and its Wonders, and Hell, englische '
    'Ausgabe des 19. Jahrhunderts';

const mystikerChristen = <Mystiker>[
  Mystiker(
    id: 'hildegard',
    name: 'Hildegard von Bingen',
    wann: '1098 bis 1179, am Rhein',
    geboren: 1098,
    kurz: 'Sie sah Bilder aus Licht und fand Gott im Grünen der Pflanzen.',
    stimme: 'Du spürst das Göttliche zuerst in der Natur. Hildegard hat dafür '
        'ein eigenes Wort: die Grünkraft. Sie lebt in Bäumen, Kräutern und '
        'Menschen.',
    bild: mystikBildHildegard,
    kapitel: [
      MystikKapitel(
          'Ein Kind hinter Klostermauern',
          'Hildegard kommt 1098 in einer adligen Familie im heutigen '
              'Rheinland-Pfalz zur Welt. Nach eigener Erzählung sieht sie '
              'schon als kleines Kind ein Licht, das andere nicht sehen. Am '
              '1. November 1112 wird sie mit der älteren Jutta von Sponheim '
              'in eine Klause am Kloster Disibodenberg eingeschlossen. Als '
              'Jutta 1136 stirbt, wählen die Schwestern Hildegard zu ihrer '
              'Leiterin.'),
      MystikKapitel(
          'Der Auftrag: Schreib auf, was du siehst',
          'Über ihre Bilder redet sie lange nur mit Vertrauten. 1141, mit '
              'über vierzig Jahren, beginnt sie zu schreiben. Volmar, ein '
              'Mönch, und die Nonne Richardis von Stade helfen ihr beim '
              'Latein. So entsteht der Scivias, auf Deutsch „Wisse die Wege“. '
              '1147 tagt in Trier eine Synode mit dem Papst. Dort wird aus '
              'ihrem Werk gelesen, und sie darf weiterschreiben. Für eine '
              'Frau dieser Zeit ist das fast ohne Beispiel.'),
      MystikKapitel(
          'Das eigene Kloster',
          'Hildegard gründet auf dem Rupertsberg bei Bingen ein eigenes '
              'Kloster. Sie dichtet und vertont Gesänge, schreibt über '
              'Pflanzen, Steine und den Körper und erfindet sogar eine eigene '
              'Sprache, die Lingua ignota. Im Alter predigt sie öffentlich, '
              'unter anderem in Mainz, Würzburg, Trier und Köln. Als Nonne '
              'ist sie damit die Erste.'),
      MystikKapitel(
          'Achthundert Jahre bis zur Kirchenlehrerin',
          'Hildegard stirbt am 17. September 1179. Am Rhein wird sie früh als '
              'Heilige verehrt. Erst am 10. Mai 2012 dehnt Papst Benedikt '
              'XVI. ihre Verehrung auf die ganze Kirche aus. Am 7. Oktober '
              '2012 macht er sie zur Kirchenlehrerin.'),
    ],
    stationen: [
      AktenStation('1098', 'Geburt'),
      AktenStation('1112', 'Leben in der Klause am Disibodenberg'),
      AktenStation('1141', 'Sie beginnt, ihre Visionen aufzuschreiben'),
      AktenStation('1147', 'Synode in Trier: Sie darf weiterschreiben'),
      AktenStation('1179', 'Tod im Kloster Rupertsberg'),
      AktenStation('2012', 'Kirchenlehrerin'),
    ],
    worte: [
      MystikWort('Das Wirken des göttlichen Wortes erweist sich im Ergrünen.',
          Fund('b31363398', 31, _hilde),
          wo: 'Von der Belebung der Geschöpfe'),
      MystikWort(
          'Den Bäumen gibt es ihren Saft, den Früchten den Geschmack, den '
              'Kräutern ihr Grünen.',
          Fund('b31363398', 31, _hilde),
          wo: 'Von den Kräften des Wassers'),
    ],
    uebung: MystikUebung(
      titel: 'Der Gang zur Grünkraft',
      herkunft: 'Die Grünkraft ist Hildegards Gedanke. Den Ablauf haben wir '
          'für die App gebaut, sie selbst hat keinen solchen Gang '
          'beschrieben.',
      vorher: 'Geh nach draußen, wo etwas Lebendiges wächst. Ein Baum am '
          'Straßenrand reicht. Bei schlechtem Wetter nimm eine Zimmerpflanze.',
      schritte: [
        MystikSchritt(
            'Ankommen',
            'Bleib stehen und spür deine Füße auf dem Boden. Lass den Atem '
                'kommen und gehen, wie er will.',
            60),
        MystikSchritt(
            'Etwas Grünes suchen',
            'Such dir eine Pflanze aus, die dich anzieht. Geh nah heran und '
                'schau sie an, als hättest du so etwas noch nie gesehen.',
            90),
        MystikSchritt(
            'Dem Saft folgen',
            'Folg der Pflanze mit den Augen von unten nach oben. Stell dir '
                'vor, wie das Wasser im Inneren aufsteigt, bis in die letzte '
                'Spitze.',
            90),
        MystikSchritt(
            'Die eigene Grünkraft',
            'Leg eine Hand auf deinen Bauch. Für Hildegard lebt dieselbe '
                'Kraft auch in dir. Wo fühlst du dich gerade lebendig, und wo '
                'trocken?',
            120),
        MystikSchritt(
            'Danken',
            'Schau die Pflanze noch einmal an. Sag ihr leise Danke, auf '
                'deine Art. Dann geh langsam weiter.',
            60),
      ],
      heisst: 'Hildegard würde sagen: Wo etwas grünt, wirkt Gott. Deine '
          'trockenen Stellen sind kein Fehler, sie brauchen Wasser.',
      heute: 'Gib heute einer Pflanze Wasser und trink selbst in Ruhe ein '
          'Glas.',
      frage: 'Wo in deinem Leben grünt gerade etwas, und wo ist es trocken?',
    ),
    strittig: 'Das Buch über die Krankheiten ist nur in einer späteren '
        'Abschrift erhalten. Wie viel davon wörtlich von Hildegard stammt, '
        'ist offen. Die „Hildegard-Medizin“ von heute gibt es erst seit den '
        '1970er Jahren. Sie ersetzt keinen Arzt.',
    wege: [
      MystikWeg('Mechthilds Tanz der Seele, Zeile für Zeile',
          'schrift:mechthild_tanz'),
    ],
    quellen: [
      AktenQuelle('Wikipedia, Hildegard von Bingen',
          'https://de.wikipedia.org/wiki/Hildegard_von_Bingen'),
      AktenQuelle(_hilde, 'https://archive.org/details/b31363398'),
    ],
  ),
  Mystiker(
    id: 'eckhart',
    name: 'Meister Eckhart',
    wann: 'um 1260 bis 1328, Erfurt, Paris und Köln',
    geboren: 1260,
    kurz: 'Ein gelehrter Mönch, der auf Deutsch predigte: Lass los, dann ist '
        'Gott schon da.',
    stimme: 'Du suchst nicht noch mehr, sondern weniger. Eckhart ist der '
        'Meister des Lassens. Er traut dir zu, dass das Wichtigste schon in '
        'dir ist.',
    bild: mystikBildEckhart,
    kapitel: [
      MystikKapitel(
          'Vom Kloster an die Universität',
          'Eckhart wird um 1260 in Thüringen geboren und tritt wohl um 1275 '
              'in Erfurt bei den Dominikanern ein. Er fällt früh auf. Mehrmals '
              'lehrt er in Paris, seit 1302 auf einem Lehrstuhl. Daher kommt '
              'der Titel Meister.'),
      MystikKapitel(
          'Predigten in der Sprache der Leute',
          'Ab 1303 leitet er die große Ordensprovinz Saxonia. Später lebt er '
              'in Straßburg und Köln und predigt vor Nonnen und Laien. Er '
              'spricht Deutsch statt Latein und muss dafür Wörter erfinden. '
              'Die Gelassenheit hat offenbar er geprägt. Gemeint ist ein '
              'Mensch, der die Dinge und sich selbst gelassen hat.'),
      MystikKapitel(
          'Der Prozess',
          'Um 1325 beginnen Untersuchungen gegen ihn. Aus seinen Schriften '
              'werden Sätze herausgelöst, die nach Irrlehre klingen. Eckhart '
              'verteidigt sich und unterwirft sich im Voraus dem Urteil des '
              'Papstes. Der Fall kommt nach Avignon. Dort stirbt er, bevor '
              'ein Urteil fällt, vor dem 30. April 1328.'),
      MystikKapitel(
          'Verurteilt und doch gelesen',
          'Im März 1329 verurteilt Papst Johannes XXII. eine Reihe seiner '
              'Sätze in der Bulle „In agro dominico“. Die Predigten werden '
              'trotzdem weiter abgeschrieben und gelesen. Heute schätzen ihn '
              'Christen ebenso wie Menschen, die ohne Kirche suchen.'),
    ],
    stationen: [
      AktenStation('um 1260', 'Geburt in Thüringen'),
      AktenStation('1302', 'Lehrstuhl in Paris'),
      AktenStation('1303', 'Leiter der Ordensprovinz Saxonia'),
      AktenStation('um 1325', 'Untersuchung wegen Irrlehre'),
      AktenStation('1328', 'Tod vor dem Urteil'),
      AktenStation('1329', 'Der Papst verurteilt einzelne Sätze'),
    ],
    worte: [
      MystikWort(
          'Das zweite, was den Menschen allermeist zum Sohn macht, das ist '
              'Gleichmut.',
          Fund('mystische-schriften', 59, _eck),
          wo: 'Aus einer Predigt'),
      MystikWort(
          'Wer an dieser Angel haftet, der ist so gefangen, dass der Fuss und '
              'die Hand, der Mund, die Augen, das Herz und alles was am '
              'Menschen ist, das muss alles Gott zu eigen sein.',
          Fund('mystische-schriften', 44, _eck),
          wo: 'Aus einer Predigt über die Liebe'),
    ],
    uebung: MystikUebung(
      titel: 'Lassen',
      herkunft: 'Das Lassen ist der Kern von Eckharts Predigten. Eine '
          'Anleitung mit Schritten gab er nicht, die ist für die App.',
      vorher: 'Setz dich bequem hin und leg das Telefon neben dich. Du musst '
          'nichts erreichen.',
      schritte: [
        MystikSchritt(
            'Hinsetzen',
            'Setz dich aufrecht und leg die Hände offen in den Schoß. Du '
                'hältst gerade nichts fest.',
            60),
        MystikSchritt(
            'Die Dinge lassen',
            'Denk an etwas, das du unbedingt haben oder behalten willst. Sag '
                'innerlich: Ich lasse es. Nur für diese Minuten.',
            90),
        MystikSchritt(
            'Das Bild von dir lassen',
            'Wer willst du für andere sein? Lass auch dieses Bild einen '
                'Moment liegen. Es läuft dir nicht weg.',
            90),
        MystikSchritt(
            'Jede Vorstellung lassen',
            'Eckhart geht noch weiter und will sogar sein Bild von Gott '
                'loslassen. Lass für einen Moment jede Vorstellung davon '
                'fallen, wie es jetzt sein müsste.',
            90),
        MystikSchritt(
            'Im Grund bleiben',
            'Jetzt ist nichts zu tun. Kommt ein Gedanke, lass ihn. Kommt '
                'ein Gefühl, lass es da sein.',
            180),
        MystikSchritt(
            'Zurückkommen',
            'Beweg die Finger. Schau, was du wieder aufnehmen willst, und was '
                'ruhig liegen bleiben darf.',
            45),
      ],
      heisst: 'Eckhart würde sagen: Du musst nichts dazutun. Was leer wird, '
          'kann sich füllen.',
      heute: 'Lass heute eine Sache bewusst weg, die du nur tust, um gut '
          'dazustehen.',
      frage: 'Was war am schwersten zu lassen?',
    ),
    strittig: 'Ein Bild aus seiner Lebenszeit ist nicht bekannt. Unter seinem '
        'Namen stehen viele Sprüche im Netz, für die niemand eine Stelle '
        'nennt. Hier findest du nur Sätze aus einer gedruckten Ausgabe. '
        'Landauer hat sie 1903 in das Deutsch seiner Zeit gebracht.',
    wege: [
      MystikWeg('Eckharts Armutspredigt, Zeile für Zeile',
          'schrift:eckhart_armut'),
      MystikWeg('Marguerite Porete, eine Zeitgenossin', 'meister:porete'),
    ],
    quellen: [
      AktenQuelle('Wikipedia, Meister Eckhart',
          'https://de.wikipedia.org/wiki/Meister_Eckhart'),
      AktenQuelle(_eck, 'https://archive.org/details/mystische-schriften'),
    ],
  ),
  Mystiker(
    id: 'teresa',
    name: 'Teresa von Ávila',
    wann: '1515 bis 1582, Kastilien',
    geboren: 1515,
    kurz: 'Sie beschrieb die Seele als Burg mit vielen Wohnungen und gründete '
        'ein Kloster nach dem anderen.',
    stimme: 'Du bist warm und praktisch und willst trotzdem in die Tiefe. '
        'Teresa verbindet beides: den Alltag anpacken und nach innen gehen.',
    bild: mystikBildTeresa,
    kapitel: [
      MystikKapitel(
          'Eine Tochter aus Ávila',
          'Teresa wird am 28. März 1515 in Ávila geboren. Ihr Großvater kam '
              'aus einer jüdischen Familie und hatte sich taufen lassen. In '
              'Spanien ist so eine Herkunft damals gefährlich. 1528 stirbt '
              'ihre Mutter. Am 2. November 1535 geht Teresa ins Kloster der '
              'Menschwerdung in Ávila, zwei Jahre später legt sie die Gelübde '
              'ab.'),
      MystikKapitel(
          'Wie tot',
          'Bald wird sie schwer krank. Im August 1539 liegt sie drei Tage da '
              'wie tot, das Grab ist schon ausgehoben. Sie wacht auf, bleibt '
              'aber noch rund drei Jahre lang gelähmt. 1554 trifft sie der '
              'Anblick eines Bildes des leidenden Christus so sehr, dass man '
              'von ihrer zweiten Bekehrung spricht. In den Jahren danach '
              'häufen sich ihre Visionen.'),
      MystikKapitel(
          'Die Gründerin',
          'Teresa will ein einfaches, armes und stilles Kloster. Am 24. '
              'August 1562 beginnt San José in Ávila, zuletzt leben dort '
              'dreizehn Schwestern. Sie reist weiter und gründet neue Häuser. '
              '1567 lernt sie Johannes vom Kreuz kennen und gewinnt ihn für '
              'ihre Sache. 1581 wird ihre Reform als eigene Provinz '
              'anerkannt.'),
      MystikKapitel(
          'Die innere Burg',
          'Neben all dem schreibt sie Bücher. 1577 entsteht die „Innere '
              'Burg“: Die Seele ist ein Schloss aus Kristall mit vielen '
              'Wohnungen, und in der Mitte wohnt Gott. Teresa stirbt am 4. '
              'Oktober 1582 in Alba de Tormes. In dieser Nacht wird der '
              'Kalender umgestellt, auf den 4. folgt der 15. Oktober. 1970 '
              'wird sie als erste Frau zur Kirchenlehrerin ernannt.'),
    ],
    stationen: [
      AktenStation('1515', 'Geburt in Ávila'),
      AktenStation('1539', 'Drei Tage wie tot, danach lange gelähmt'),
      AktenStation('1554', 'Zweite Bekehrung vor einem Christusbild'),
      AktenStation('1562', 'Erstes eigenes Kloster San José'),
      AktenStation('1577', 'Die Innere Burg entsteht'),
      AktenStation('1582', 'Tod in Alba de Tormes'),
      AktenStation('1970', 'Erste Kirchenlehrerin'),
    ],
    worte: [
      MystikWort(
          'no está la cosa en pensar mucho, sino en amar mucho, y ansí, lo que '
              'más os dispertare a amar, eso haced.',
          Fund('las-moradas-de-santa-teresa-de-jesus', 20, _mor),
          deutsch: 'Es kommt nicht darauf an, viel zu denken, sondern viel zu '
              'lieben. Tut also das, was euch am meisten zur Liebe weckt.',
          wo: 'Aus der Inneren Burg'),
      MystikWort(
          'considerar nuestra alma como un castillo todo de diamante u muy '
              'claro cristal, adonde hay muchos aposentos, ansí como en el '
              'cielo hay muchas Moradas.',
          Fund('las-moradas-de-santa-teresa-de-jesus', 5, _mor),
          deutsch: 'Unsere Seele betrachten als eine Burg ganz aus Diamant '
              'oder sehr klarem Kristall, in der es viele Gemächer gibt, so '
              'wie es im Himmel viele Wohnungen gibt.',
          wo: 'Anfang der Inneren Burg'),
      MystikWort(
          'la puerta para entrar en este Castillo es la oración y '
              'consideración',
          Fund('las-moradas-de-santa-teresa-de-jesus', 6, _mor),
          deutsch: 'Das Tor, durch das man in diese Burg eintritt, ist das '
              'Gebet und das Nachsinnen.',
          wo: 'Aus der ersten Wohnung'),
    ],
    uebung: MystikUebung(
      titel: 'Durch die innere Burg gehen',
      herkunft: 'Das Bild der Burg stammt aus Teresas Buch. Die Schritte '
          'sind für die App gekürzt und frei erzählt.',
      vorher: 'Setz dich hin und schließ die Augen, wenn du magst. Du gehst '
          'durch deine eigene Burg, so weit du heute willst.',
      schritte: [
        MystikSchritt(
            'Vor dem Tor',
            'Stell dir eine Burg aus klarem Kristall vor. Das bist du. Du '
                'stehst draußen, wo es laut ist. Atme und schau sie an.',
            60),
        MystikSchritt(
            'Der Hof',
            'Du trittst ein. Im Hof laufen noch deine Sorgen herum. Schick '
                'keine weg. Sag ihnen nur: Ich gehe jetzt weiter hinein.',
            90),
        MystikSchritt(
            'Die Sinne sammeln',
            'Lass die Ohren still werden. Dann die Augen. Dann die Hände. '
                'Alles, was sonst nach draußen läuft, darf heimkommen.',
            90),
        MystikSchritt(
            'Ein ruhiges Zimmer',
            'Du kommst in ein stilles Zimmer. Hier musst du nicht viel denken. '
                'Denk an jemanden, den du liebst, und bleib dabei.',
            120),
        MystikSchritt(
            'Die Mitte',
            'Ganz innen ist es hell. Du musst dort nichts leisten. Bleib '
                'einfach in der Nähe.',
            150),
        MystikSchritt(
            'Zurück in den Alltag',
            'Geh langsam den Weg zurück bis zum Tor. Nimm etwas von der Ruhe '
                'mit in das, was du gleich tust.',
            45),
      ],
      heisst: 'Teresa würde sagen: Entscheidend ist, was dich zur Liebe '
          'weckt. Die Burg bleibt, auch wenn du sie heute nur von außen '
          'gesehen hast.',
      heute: 'Tu heute eine kleine Sache für jemanden, ohne sie zu erwähnen.',
      frage: 'Wie sah es in deiner Burg aus?',
    ),
    strittig: 'Schon zu ihrer Zeit stritt man, ob ihre Visionen von Gott '
        'kommen oder Täuschung sind. Manche deuten ihre Krankheit heute '
        'medizinisch. Nach über vierhundert Jahren lässt sich das nicht mehr '
        'klären.',
    wege: [
      MystikWeg('Madame Guyon und das stille Gebet', 'meister:guyon'),
    ],
    quellen: [
      AktenQuelle('Wikipedia, Teresa von Ávila',
          'https://de.wikipedia.org/wiki/Teresa_von_%C3%81vila'),
      AktenQuelle(_mor,
          'https://archive.org/details/las-moradas-de-santa-teresa-de-jesus'),
    ],
  ),
  Mystiker(
    id: 'johannes',
    name: 'Johannes vom Kreuz',
    wann: '1542 bis 1591, Spanien',
    geboren: 1542,
    kurz: 'In einer dunklen Zelle schrieb er Liebesgedichte an Gott. Von ihm '
        'kommt das Bild der dunklen Nacht.',
    stimme: 'Du gehst gerade durch etwas Dunkles oder kennst solche Zeiten '
        'gut. Johannes redet die Nacht nicht schön. Er sagt, dass sie '
        'irgendwohin führt.',
    bild: mystikBildJohannes,
    kapitel: [
      MystikKapitel(
          'Arm von Anfang an',
          'Juan de Yepes wird 1542 in Fontiveros geboren und wächst in Armut '
              'auf. In Medina del Campo pflegt er als Junge Menschen, die an '
              'Syphilis erkrankt sind. 1563 wird er Karmelit, danach '
              'studiert er in Salamanca.'),
      MystikKapitel(
          'Die Begegnung mit Teresa',
          '1567 trifft er Teresa von Ávila. Sie sucht Männer für ihre Reform '
              'des Ordens und gewinnt ihn. Am 28. November 1568 beginnt er '
              'mit wenigen Brüdern in Duruelo ein einfaches, strenges Leben.'),
      MystikKapitel(
          'Monate im Dunkeln',
          'Gegner der Reform entführen ihn in der Nacht vom 2. auf den 3. '
              'Dezember 1577 und sperren ihn im Kloster von Toledo ein. Genau '
              'dort dichtet er große Teile seines „Geistlichen Gesangs“. '
              'Mitte August 1578 gelingt ihm die Flucht.'),
      MystikKapitel(
          'Der Aufstieg und der Sturz',
          'Danach wirkt er in Baeza, Granada und Segovia und erklärt seine '
              'Gedichte in langen Büchern. 1591 fällt er bei der eigenen '
              'Ordensleitung in Ungnade. Er stirbt am 14. Dezember 1591 in '
              'Úbeda. 1726 wird er heiliggesprochen, 1926 Kirchenlehrer. Seit '
              '1993 ist er der Patron der spanischen Dichter.'),
    ],
    stationen: [
      AktenStation('1542', 'Geburt in Fontiveros'),
      AktenStation('1567', 'Begegnung mit Teresa'),
      AktenStation('1577', 'Entführung und Haft in Toledo'),
      AktenStation('1578', 'Flucht aus dem Kloster'),
      AktenStation('1591', 'Tod in Úbeda'),
      AktenStation('1926', 'Kirchenlehrer'),
    ],
    worte: [
      MystikWort(
          'In a dark night, With anxious love inflamed, O, happy lot! Forth '
              'unobserved I went, My house being now at rest.',
          Fund('darknightofsoul00sain', 28, _nacht),
          deutsch: 'In einer dunklen Nacht, entflammt von banger Liebe, o '
              'glückliches Geschick, ging ich unbemerkt hinaus. Mein Haus lag '
              'nun in Ruhe.',
          wo: 'Erste Strophe des Gedichts, nach der englischen Ausgabe'),
    ],
    uebung: MystikUebung(
      titel: 'Im Dunkeln sitzen',
      herkunft: 'Johannes lehrt, die Dunkelheit auszuhalten und liebevoll '
          'aufmerksam zu bleiben. Das Sitzen mit Uhr ist unsere Form davon.',
      vorher: 'Mach das Licht aus oder sehr klein und setz dich hin. Wenn dir '
          'Dunkelheit Angst macht oder es dir gerade sehr schlecht geht, lass '
          'das Licht an und ruf heute lieber einen Menschen an.',
      schritte: [
        MystikSchritt(
            'Das Haus zur Ruhe bringen',
            'Setz dich ins Dunkel. Im Gedicht liegt das Haus schon in Ruhe. '
                'Lass auch dein Haus still werden: die Schultern, den Bauch, '
                'die Hände.',
            90),
        MystikSchritt(
            'Nichts sehen müssen',
            'Deine Augen suchen vielleicht noch nach etwas. Lass sie '
                'aufhören. Hier muss nichts erkannt werden.',
            90),
        MystikSchritt(
            'Was wehtut',
            'Wenn etwas schwer ist, darf es jetzt da sein. Du musst es nicht '
                'lösen. Sag nur: Es ist Nacht, und ich bin noch da.',
            120),
        MystikSchritt(
            'Liebevoll aufmerksam',
            'Bleib wach und freundlich, ohne ein Ziel. Mehr verlangt Johannes '
                'hier nicht.',
            180),
        MystikSchritt(
            'Das kleine Licht',
            'Mach langsam wieder Licht. Schau die ersten Dinge an, die du '
                'siehst, als wären sie dir geschenkt.',
            60),
      ],
      heisst: 'Johannes würde sagen: Die Nacht ist nicht das Ende des Weges. '
          'Manches wächst nur, solange du es nicht sehen kannst.',
      heute: 'Schalt heute Abend eine halbe Stunde vor dem Schlafen alle '
          'Bildschirme aus.',
      frage: 'Was konntest du im Dunkeln spüren, das im Hellen untergeht?',
    ),
    strittig: 'Heute heißt fast jede Krise „dunkle Nacht der Seele“. Johannes '
        'meint etwas Engeres: eine Zeit auf dem Weg des Gebets, in der jeder '
        'Trost verschwindet. Eine Depression ist etwas anderes und gehört in '
        'Behandlung.',
    quellen: [
      AktenQuelle('Wikipedia, Johannes vom Kreuz',
          'https://de.wikipedia.org/wiki/Johannes_vom_Kreuz'),
      AktenQuelle(_nacht, 'https://archive.org/details/darknightofsoul00sain'),
    ],
  ),
  Mystiker(
    id: 'boehme',
    name: 'Jakob Böhme',
    wann: '1575 bis 1624, Görlitz',
    geboren: 1575,
    kurz: 'Ein Schuster ohne Studium, der den Grund aller Dinge sah und dafür '
        'Schreibverbot bekam.',
    stimme: 'Du denkst selbst und lässt dir ungern sagen, was erlaubt ist. '
        'Böhme hatte keinen Titel, nur seine Werkstatt und den Mut, '
        'hinzuschauen.',
    bild: mystikBildBoehme,
    kapitel: [
      MystikKapitel(
          'Der Schuster',
          'Böhme kommt 1575 in Alt Seidenberg bei Görlitz zur Welt und lernt '
              'das Handwerk des Schusters. Am 24. April 1599 wird er Bürger '
              'von Görlitz und kauft eine Schuhbank für 240 Mark. Im selben '
              'Jahr heiratet er. Vier Söhne kommen zur Welt.'),
      MystikKapitel(
          'Der Blick in den Grund',
          'Um 1600 beginnt für ihn eine Reihe von inneren Erlebnissen. Viele '
              'Jahre behält er sie für sich. 1612 schreibt er auf, was er '
              'gesehen hat: „Aurora oder Morgenröte im Aufgang“. Gedacht ist '
              'das nur für ihn selbst.'),
      MystikKapitel(
          'Schreibverbot',
          'Ein Adliger, Karl Ender von Sercha, lässt die Handschrift '
              'abschreiben. Sie gerät an den Görlitzer Pfarrer Gregor '
              'Richter, und der tobt. Böhme wird kurz festgenommen und darf '
              'nicht mehr schreiben. Er verkauft seine Schuhbank und handelt '
              'mit Garn. Ab 1618 schreibt er wieder, und jetzt hört er nicht '
              'mehr auf.'),
      MystikKapitel(
          'Kein Platz auf dem Friedhof',
          '1624 erscheint „Der Weg zu Christo“ im Druck, und der Streit '
              'bricht neu aus. Richter stirbt im August, Böhme am 17. November '
              '1624. Ein kirchliches Begräbnis wird ihm zuerst verweigert, '
              'später wird sein Grab beschmutzt. 1682 erscheinen in Amsterdam '
              'seine gesammelten Werke. Philosophen wie Schelling und Baader '
              'greifen seine Gedanken auf.'),
    ],
    stationen: [
      AktenStation('1575', 'Geburt in Alt Seidenberg'),
      AktenStation('um 1600', 'Erste innere Erlebnisse'),
      AktenStation('1612', 'Aurora, danach Schreibverbot'),
      AktenStation('1618', 'Er schreibt wieder'),
      AktenStation('1624', 'Der Weg zu Christo und Tod in Görlitz'),
      AktenStation('1682', 'Gesammelte Werke in Amsterdam'),
    ],
    worte: [
      MystikWort(
          'Es ist in dir, und so du magst eine Stunde schweigen von allem '
              'deinen Wollen und Sinnen: so wirst du unaussprechliche Worte '
              'Gottes hören.',
          Fund('smtlichewerke01boehuoft', 141, _boe),
          wo: 'Vom übersinnlichen Leben, der Meister zum Jünger'),
      MystikWort(
          'Dein eigen Hören, Wollen und Sehen verhindert dich, daß du Gott '
              'nicht siehest noch hörest.',
          Fund('smtlichewerke01boehuoft', 141, _boe),
          wo: 'Vom übersinnlichen Leben, der Meister zum Jünger'),
    ],
    uebung: MystikUebung(
      titel: 'Licht auf Metall',
      herkunft: 'Von Böhme wird erzählt, dass ihm der Glanz auf einem '
          'Zinngefäß den Blick nach innen öffnete. Das Schweigen von Wollen '
          'und Sinnen lehrt er selbst. Wir verbinden beides.',
      vorher: 'Stell etwas Glänzendes auf den Tisch, zum Beispiel einen Topf '
          'oder eine Schale. Eine Lampe soll sich matt darin spiegeln. Schau '
          'nie in die Sonne, auch nicht in ihr Spiegelbild.',
      schritte: [
        MystikSchritt(
            'Den Glanz suchen',
            'Setz dich vor das Metall. Such die Stelle, an der das Licht am '
                'schönsten liegt. Der Blick bleibt weich, blinzle ganz '
                'normal.',
            60),
        MystikSchritt(
            'Nur schauen',
            'Du musst nichts deuten. Schau, wie sich der Glanz verändert, '
                'wenn du dich ein wenig bewegst.',
            120),
        MystikSchritt(
            'Das Wollen schweigt',
            'Böhme sagt: Schweig von allem deinem Wollen und Sinnen. Wenn du '
                'merkst, dass du etwas willst, lass es kurz los und schau '
                'weiter.',
            150),
        MystikSchritt(
            'Nach innen',
            'Schließ die Augen und hör in die Stille. Vielleicht siehst du '
                'noch einen Rest vom Licht. Folg ihm, bis es dunkel wird.',
            120),
        MystikSchritt(
            'Festhalten',
            'Öffne die Augen. Merk dir einen einzigen Satz, der dir jetzt in '
                'den Sinn kommt.',
            45),
      ],
      heisst: 'Böhme würde sagen: Es ist in dir. Kein Amt und keine Schule '
          'steht zwischen dir und deinem Inneren.',
      heute: 'Schreib heute einen Gedanken auf, den du sonst für dich '
          'behältst, nur für dich.',
      frage: 'Welcher Satz kam dir in der Stille?',
    ),
    strittig: 'Die Szene mit dem Zinngefäß stammt aus späteren Erzählungen. '
        'Seine Sprache ist dunkel, und über vieles darin wird bis heute '
        'gestritten.',
    wege: [
      MystikWeg('Valentin Weigel, der Pfarrer, der schwieg',
          'meister:weigel'),
      MystikWeg('Jane Leade in London', 'meister:leade'),
    ],
    quellen: [
      AktenQuelle('Wikipedia, Jakob Böhme',
          'https://de.wikipedia.org/wiki/Jakob_B%C3%B6hme'),
      AktenQuelle('Wikipedia, Jakob Böhme (englisch, mit dem Zinngefäß)',
          'https://en.wikipedia.org/wiki/Jakob_B%C3%B6hme'),
      AktenQuelle(_boe, 'https://archive.org/details/smtlichewerke01boehuoft'),
    ],
  ),
  Mystiker(
    id: 'swedenborg',
    name: 'Emanuel Swedenborg',
    wann: '1688 bis 1772, Stockholm und London',
    geboren: 1688,
    kurz: 'Ein angesehener Forscher, der mit über fünfzig anfing, mit Engeln '
        'zu reden.',
    stimme: 'Du nimmst Träume und die andere Welt ernst und willst sie '
        'trotzdem genau beschreiben. Swedenborg schrieb über den Himmel so '
        'nüchtern wie über ein Bergwerk.',
    bild: mystikBildSwedenborg,
    kapitel: [
      MystikKapitel(
          'Der Ingenieur',
          'Swedenborg wird 1688 in Stockholm geboren. Von 1710 bis 1714 reist '
              'er durch Europa und lernt von Forschern. 1716 bekommt er eine '
              'Stelle bei der Aufsicht über die schwedischen Bergwerke. 1718 '
              'hilft er, Kriegsschiffe über Land zu ziehen. 1734 erscheint '
              'sein großes Werk über Natur und Metalle.'),
      MystikKapitel(
          'Eine Tür geht auf',
          'Um die Mitte seines Lebens verändern ihn Träume und Visionen. Er '
              'ist überzeugt, dass er mit Engeln und Verstorbenen spricht. '
              '1747 gibt er sein Amt auf. Von da an schreibt er nur noch über '
              'das, was er dort erlebt. Die „Himmlischen Geheimnisse“ '
              'erscheinen von 1749 bis 1756 in vielen Bänden.'),
      MystikKapitel(
          'Der Brand von Stockholm',
          'Berühmt macht ihn eine Geschichte von 1759. Er soll in Göteborg '
              'einen Brand beschrieben haben, der zur selben Zeit im weit '
              'entfernten Stockholm wütete. Der Philosoph Kant schreibt 1766 '
              'ein ganzes Buch über ihn und nennt ihn den „Erzphantasten '
              'unter allen Phantasten“.'),
      MystikKapitel(
          'Himmel und Hölle',
          'Für Swedenborg ist der Himmel kein Ort der Belohnung. Jeder kommt '
              'nach dem Tod dahin, wo sein Herz ohnehin schon wohnt. Er '
              'stirbt am 29. März 1772 in London. Später wird er im Dom von '
              'Uppsala beigesetzt. Noch das Weltparlament der Religionen von '
              '1893 in Chicago geht auf einen seiner Anhänger zurück, Charles '
              'Bonney.'),
    ],
    stationen: [
      AktenStation('1688', 'Geburt in Stockholm'),
      AktenStation('1716', 'Stelle bei der Bergwerksaufsicht'),
      AktenStation('1747', 'Er gibt sein Amt auf'),
      AktenStation('1759', 'Der Brand von Stockholm'),
      AktenStation('1766', 'Kant schreibt über den Geisterseher'),
      AktenStation('1772', 'Tod in London'),
    ],
    worte: [
      MystikWort('heaven is within, and not without any one.',
          Fund('concerningheave00swedgoog', 35, _swe),
          deutsch: 'Der Himmel ist in jedem Menschen und nicht außerhalb.',
          wo: 'Aus dem Buch über Himmel und Hölle'),
      MystikWort(
          'all the happiness of the angels is in use, from use, and according '
              'to use.',
          Fund('concerningheave00swedgoog', 230, _swe),
          deutsch: 'Alles Glück der Engel liegt darin, nützlich zu sein. Es '
              'kommt daraus und ist so groß wie der Nutzen.',
          wo: 'Über die Freude des Himmels'),
    ],
    uebung: MystikUebung(
      titel: 'Entsprechungen finden',
      herkunft: 'Swedenborg lehrt, dass alles Sichtbare etwas Innerem '
          'entspricht. Die Übung am eigenen Gegenstand ist für die App.',
      vorher: 'Such dir einen Gegenstand im Zimmer, der dir ins Auge fällt. '
          'Nimm den ersten, nicht den schönsten.',
      schritte: [
        MystikSchritt(
            'Genau hinsehen',
            'Schau den Gegenstand an wie ein Forscher. Woraus ist er? Was ist '
                'seine Aufgabe? Wo ist er abgenutzt?',
            90),
        MystikSchritt(
            'Der Nutzen',
            'Swedenborg fragt nach dem Nutzen. Wem dient dieses Ding? Was '
                'würde fehlen, wenn es weg wäre?',
            90),
        MystikSchritt(
            'Die Entsprechung',
            'Jetzt dreh den Blick nach innen. Was in dir tut etwas Ähnliches? '
                'Nimm das Erste, das kommt.',
            120),
        MystikSchritt(
            'An der Schwelle',
            'Schließ die Augen. Swedenborg erlebte viel zwischen Schlafen und '
                'Wachen. Lass Bilder kommen, ohne sie zu lenken.',
            180),
        MystikSchritt(
            'Mitnehmen',
            'Öffne die Augen. Welches Bild ist geblieben? Halt es mit einem '
                'Wort fest.',
            45),
      ],
      heisst: 'Swedenborg würde sagen: Das Äußere zeigt dir dein Inneres. Und '
          'der Himmel beginnt da, wo du jemandem nützt.',
      heute: 'Leg heute Abend Papier und Stift neben das Bett und schreib '
          'morgen früh das erste Bild auf.',
      frage: 'Welcher Gegenstand war es, und was in dir gleicht ihm?',
    ),
    strittig: 'Den Brand von Stockholm gab es. Offen ist, wann Swedenborg '
        'davon erzählte. Sein Biograf Lars Bergquist kommt zu dem Schluss, '
        'dass es erst Tage später war. Die berühmte Fassung erzählt es '
        'anders.',
    wege: [
      MystikWeg('Dein Traumtagebuch öffnen', 'seite:traumtagebuch'),
    ],
    quellen: [
      AktenQuelle('Wikipedia, Emanuel Swedenborg',
          'https://de.wikipedia.org/wiki/Emanuel_Swedenborg'),
      AktenQuelle(_swe, 'https://archive.org/details/concerningheave00swedgoog'),
    ],
  ),
];
