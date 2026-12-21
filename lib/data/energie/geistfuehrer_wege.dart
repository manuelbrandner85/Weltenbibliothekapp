// Guided journeys to meet a guide: five landscapes with one common way in
// and one common way home. Written for this app.

import '../../services/energie/fruehere_leben_reise.dart';
import '../../widgets/wb/wb_ambient.dart';

const _ankommen = [
  ReiseSchritt(
      'a1',
      'Schön, dass du dir diese Zeit nimmst. Mach es dir bequem. Du bist hier '
          'sicher, und du kannst jederzeit zurück.',
      pause: 10),
  ReiseSchritt(
      'a2',
      'Atme ruhig durch die Nase ein. Und lass den Atem lange wieder hinaus. '
          'Noch einmal ein. Und wieder hinaus.',
      pause: 16),
  ReiseSchritt(
      'a3',
      'Dein Gesicht wird weich. Deine Schultern sinken. Deine Hände liegen '
          'einfach da. Du musst nichts festhalten.',
      pause: 16),
  ReiseSchritt(
      'a4',
      'Überlege dir eine Frage, die dich gerade beschäftigt. Sprich sie einmal '
          'innerlich aus. Dann lass sie los. Du nimmst sie mit, ohne sie zu '
          'tragen.',
      pause: 20),
];

const _begegnung = [
  ReiseSchritt(
      'm1',
      'Hier wartet jemand auf dich. Noch siehst du nur, dass da jemand ist. '
          'Wie fühlt sich die Nähe an? Du bestimmst den Abstand.',
      pause: 25),
  ReiseSchritt(
      'm2',
      'Wenn du dich wohlfühlst, sieh genauer hin. Ist es ein Mensch, ein Tier, '
          'ein Licht oder nur ein Gefühl? Alt oder jung? Welche Farben siehst '
          'du?',
      pause: 30),
  ReiseSchritt(
      'm3',
      'Falls sich etwas nicht gut anfühlt, sag ruhig: Du bist nicht für mich '
          'hier. Dann geht es fort. Wer dir guttut, der drängt dich nie.',
      pause: 16),
  ReiseSchritt('m4', 'Was möchtest du jetzt tun?', wahl: [
    ReiseWahl('Nach dem Namen fragen', 'name'),
    ReiseWahl('Meine Frage stellen', 'frage'),
    ReiseWahl('Einfach still beieinander sein', 'still'),
  ]),
  ReiseSchritt(
      'name',
      'Frag: Wie darf ich dich nennen? Nimm das erste Wort, das kommt. Es muss '
          'kein richtiger Name sein. Auch ein Klang genügt.',
      pause: 30,
      weiter: 'n1'),
  ReiseSchritt(
      'frage',
      'Stell deine Frage. Dann warte. Die Antwort kann ein Satz sein, ein Bild, '
          'eine Bewegung oder ein Blick.',
      pause: 40,
      weiter: 'n1'),
  ReiseSchritt(
      'still',
      'Setzt euch nebeneinander. Niemand muss etwas sagen. Spür, wie es ist, '
          'nicht allein zu sein.',
      pause: 45,
      weiter: 'n1'),
  ReiseSchritt(
      'n1',
      'Vielleicht wird dir etwas gegeben. Ein Gegenstand, ein Wort, eine Farbe. '
          'Sieh es dir gut an. Was könnte es für dich bedeuten?',
      pause: 30),
  ReiseSchritt(
      'n2',
      'Gibt es etwas, das du in den nächsten Tagen tun kannst? Etwas Kleines, '
          'das zu dieser Begegnung passt? Lass es auftauchen.',
      pause: 25),
  ReiseSchritt(
      'n3',
      'Bedanke dich. Macht aus, woran du merkst, dass dieser Begleiter wieder '
          'da ist. Ein Zeichen, ein Gefühl, ein Ort.',
      pause: 25),
  ReiseSchritt(
      'heim1',
      'Jetzt gehst du denselben Weg zurück. Der Begleiter bleibt hier oder '
          'begleitet dich ein Stück, so wie du es möchtest.',
      pause: 14),
  ReiseSchritt(
      'heim2',
      'Mit jedem Schritt wird deine Umgebung heller und klarer. Du spürst den '
          'Boden unter dir. Du spürst die Luft auf deiner Haut.',
      pause: 10),
  ReiseSchritt(
      'heim3',
      'Du weißt, wer du bist und wo du bist. Du entscheidest selbst über dein '
          'Leben. Was du mitbringst, darfst du prüfen wie jeden guten Rat.',
      pause: 8),
  ReiseSchritt(
      'heim4',
      'Beweg Finger und Zehen. Streck dich. Atme tief ein und öffne die Augen, '
          'wenn du so weit bist.',
      pause: 6,
      ende: true),
];

const _ordner = 'energie/geistfuehrer';

const geistfuehrerReisen = [
  Reise(
    id: 'wald',
    titel: 'Der alte Wald',
    kurz: 'Du gehst einen Moosweg entlang, bis du auf eine Lichtung kommst.',
    bild: '$_ordner/wald.webp',
    bildText: 'Moosbedeckter Weg durch einen alten Wald im Morgenlicht',
    klang: WBSound.wald,
    rueckweg: 'heim1',
    schritte: [
      ..._ankommen,
      ReiseSchritt(
          'w1',
          'Du stehst am Rand eines alten Waldes. Die Stämme sind dick und mit '
              'Moos bewachsen. Es riecht nach Erde und Harz.',
          pause: 20),
      ReiseSchritt(
          'w2',
          'Ein weicher Weg führt hinein. Jeder Schritt ist leise. Zwischen den '
              'Blättern fallen helle Flecken auf den Boden.',
          pause: 20),
      ReiseSchritt('w3', 'Der Weg teilt sich. Wohin gehst du?', wahl: [
        ReiseWahl('Dem Bach nach', 'bach'),
        ReiseWahl('Zum größten Baum', 'baum'),
      ]),
      ReiseSchritt(
          'bach',
          'Du folgst dem Bach. Das Wasser ist klar und läuft über runde Steine. '
              'Es führt dich auf eine Lichtung, auf der die Sonne liegt.',
          pause: 22,
          weiter: 'm1'),
      ReiseSchritt(
          'baum',
          'Du gehst zu dem größten Baum und legst die Hand an die Rinde. Er ist '
              'sehr alt. Hinter ihm öffnet sich eine Lichtung, auf der die '
              'Sonne liegt.',
          pause: 22,
          weiter: 'm1'),
      ..._begegnung,
    ],
  ),
  Reise(
    id: 'berg',
    titel: 'Der Berg am Morgen',
    kurz: 'Ein ruhiger Aufstieg zu einer Hütte über den Wolken.',
    bild: '$_ordner/berg.webp',
    bildText: 'Bergpfad über einem Wolkenmeer bei Sonnenaufgang',
    klang: WBSound.bergsee,
    rueckweg: 'heim1',
    schritte: [
      ..._ankommen,
      ReiseSchritt(
          'w1',
          'Es ist früh am Morgen. Du gehst einen breiten Pfad hinauf. Die Luft '
              'ist kühl und klar. Unter dir liegen die Wolken wie ein Meer.',
          pause: 22),
      ReiseSchritt(
          'w2',
          'Dein Schritt ist leicht. Mit jeder Kehre bleibt etwas im Tal zurück, '
              'das du gerade nicht brauchst.',
          pause: 20),
      ReiseSchritt('w3', 'Oben siehst du zwei Ziele. Welches lockt dich?',
          wahl: [
            ReiseWahl('Die kleine Holzhütte mit Licht', 'huette'),
            ReiseWahl('Der flache Stein mit der weiten Sicht', 'stein'),
          ]),
      ReiseSchritt(
          'huette',
          'Aus dem Schornstein steigt Rauch. Die Tür steht einen Spalt offen. '
              'Drinnen ist es warm, und am Tisch sind zwei Stühle.',
          pause: 22,
          weiter: 'm1'),
      ReiseSchritt(
          'stein',
          'Du setzt dich auf den Stein. Er ist schon warm von der Sonne. Vor '
              'dir liegt das ganze Land. Neben dir ist noch Platz.',
          pause: 22,
          weiter: 'm1'),
      ..._begegnung,
    ],
  ),
  Reise(
    id: 'meer',
    titel: 'Die Bucht bei Nacht',
    kurz: 'Am Strand brennt ein Feuer. Jemand hat es für dich gemacht.',
    bild: '$_ordner/meer.webp',
    bildText: 'Kleines Feuer am Strand einer stillen Bucht in der Nacht',
    klang: WBSound.meer,
    rueckweg: 'heim1',
    schritte: [
      ..._ankommen,
      ReiseSchritt(
          'w1',
          'Du gehst barfuß an einem Strand entlang. Es ist Nacht, und der Mond '
              'liegt auf dem Wasser. Der Sand ist noch warm.',
          pause: 22),
      ReiseSchritt(
          'w2',
          'Die Wellen kommen und gehen. Dein Atem findet denselben Rhythmus. In '
              'der Ferne siehst du ein kleines Feuer.',
          pause: 22),
      ReiseSchritt('w3', 'Wie möchtest du näher kommen?', wahl: [
        ReiseWahl('Am Wasser entlang zum Feuer', 'feuer'),
        ReiseWahl('Erst ins Meer hinausschauen', 'blick'),
      ]),
      ReiseSchritt(
          'feuer',
          'Du gehst auf das Licht zu. Das Holz knistert. Ein Tuch liegt bereit, '
              'als hätte jemand gewusst, dass du kommst. Setz dich.',
          pause: 22,
          weiter: 'm1'),
      ReiseSchritt(
          'blick',
          'Du bleibst stehen und schaust hinaus. Auf dem Mondlicht scheint ein '
              'Weg zu liegen. Nach einer Weile spürst du, dass du nicht allein '
              'am Strand bist.',
          pause: 25,
          weiter: 'm1'),
      ..._begegnung,
    ],
  ),
  Reise(
    id: 'wueste',
    titel: 'Die Wüste unter Sternen',
    kurz: 'Weite, Stille und eine Quelle zwischen Felsen.',
    bild: '$_ordner/wueste.webp',
    bildText: 'Sanddünen unter der Milchstraße',
    klang: WBSound.stille,
    rueckweg: 'heim1',
    schritte: [
      ..._ankommen,
      ReiseSchritt(
          'w1',
          'Vor dir liegt eine weite Wüste. Die Sonne ist untergegangen. Der '
              'Himmel ist so voller Sterne, dass sie Schatten werfen könnten.',
          pause: 24),
      ReiseSchritt(
          'w2',
          'Es ist vollkommen still. Du hörst nur deinen Atem und den Sand unter '
              'deinen Füßen. Hier gibt es nichts, was etwas von dir will.',
          pause: 24),
      ReiseSchritt('w3', 'Wonach ist dir?', wahl: [
        ReiseWahl('Auf die höchste Düne steigen', 'duene'),
        ReiseWahl('Die Quelle zwischen den Felsen suchen', 'quelle'),
      ]),
      ReiseSchritt(
          'duene',
          'Du steigst hinauf, langsam, und setzt dich oben in den kühlen Sand. '
              'Von allen Seiten umgibt dich der Himmel.',
          pause: 24,
          weiter: 'm1'),
      ReiseSchritt(
          'quelle',
          'Zwischen den Felsen glänzt Wasser. Du kniest dich hin und trinkst. '
              'Es ist kühl und schmeckt nach Stein. Im Wasser stehen die '
              'Sterne.',
          pause: 24,
          weiter: 'm1'),
      ..._begegnung,
    ],
  ),
  Reise(
    id: 'garten',
    titel: 'Der Klostergarten',
    kurz: 'Ein Innenhof mit Brunnen, Rosen und einer offenen Tür.',
    bild: '$_ordner/garten.webp',
    bildText: 'Innenhof eines alten Klosters mit Brunnen und Kräuterbeeten',
    klang: WBSound.klangschale,
    rueckweg: 'heim1',
    schritte: [
      ..._ankommen,
      ReiseSchritt(
          'w1',
          'Du trittst durch einen Torbogen in einen stillen Innenhof. In der '
              'Mitte plätschert ein Brunnen. Es duftet nach Lavendel und '
              'Rosen.',
          pause: 22),
      ReiseSchritt(
          'w2',
          'Du gehst im Kreis unter den Bögen entlang. Licht und Schatten '
              'wechseln sich ab. Licht. Schatten. Licht.',
          pause: 22),
      ReiseSchritt('w3', 'Wo möchtest du bleiben?', wahl: [
        ReiseWahl('Auf der Bank am Brunnen', 'bank'),
        ReiseWahl('Hinter der offenen Tür', 'tuer'),
      ]),
      ReiseSchritt(
          'bank',
          'Du setzt dich auf die Steinbank. Ein Vogel badet im Brunnen und '
              'fliegt wieder auf. Dann ist es ruhig.',
          pause: 22,
          weiter: 'm1'),
      ReiseSchritt(
          'tuer',
          'Hinter der Tür liegt ein heller, einfacher Raum. Eine Kerze brennt. '
              'Der Raum ist nicht leer, und das fühlt sich gut an.',
          pause: 22,
          weiter: 'm1'),
      ..._begegnung,
    ],
  ),
];
