// The 36 cards of the small Lenormand deck. The core meanings follow the
// lists in the German and English Wikipedia (sources below), in own words.
// The pictures are the originals of "Das Spiel der Hofnung", Nuremberg about
// 1799, British Museum.

class LenormandKarte {
  const LenormandKarte(
    this.nr,
    this.name,
    this.blatt,
    this.ton, {
    required this.kern,
    required this.text,
    required this.nomen,
    required this.dazu,
    required this.haus,
    required this.heute,
  });

  /// 1 to 36, also the number of the house in the big table.
  final int nr;
  final String name;

  /// The playing card in the corner.
  final String blatt;

  /// 1 friendly, 0 open, -1 heavy.
  final int ton;

  /// A few key words.
  final String kern;

  /// What the tradition says.
  final String text;

  /// The card as first of a pair: the topic.
  final String nomen;

  /// The card as second of a pair: what it adds.
  final String dazu;

  /// What the place with this number stands for in the big table.
  final String haus;

  /// One small step for today.
  final String heute;

  String get bild =>
      'pages:energie/lenormand/${nr.toString().padLeft(2, '0')}.webp';
}

LenormandKarte lenormandKarte(int nr) => lenormandKarten[nr - 1];

/// The two cards in a sentence: the first names the topic, the second colours
/// it.
String lenormandPaar(int erste, int zweite) =>
    '${lenormandKarte(erste).nomen}. ${lenormandKarte(zweite).dazu}';

const lenormandKarten = <LenormandKarte>[
  LenormandKarte(1, 'Reiter', 'Herz 9', 1,
      kern: 'Neuigkeit, Bewegung, Schwung',
      text: 'Der Reiter bringt etwas zu dir. Er steht für eine Neuigkeit, für '
          'Schnelligkeit und frischen Schwung.',
      nomen: 'Eine Neuigkeit ist unterwegs',
      dazu: 'Es kommt schnell in Bewegung.',
      haus: 'Was auf dich zukommt',
      heute: 'Melde dich bei jemandem, von dem du lange nichts gehört hast.'),
  LenormandKarte(2, 'Klee', 'Karo 6', 1,
      kern: 'kleines Glück, Leichtigkeit, kurze Zeit',
      text: 'Der Klee ist das kleine Glück, das plötzlich da ist und nicht '
          'lange bleibt. Er lädt dich ein, es gleich zu genießen.',
      nomen: 'Ein kleines Glück',
      dazu: 'Es wird leichter, als du denkst.',
      haus: 'Kleine Freuden und Gelegenheiten',
      heute: 'Schreib drei kleine Dinge auf, die heute schön waren.'),
  LenormandKarte(3, 'Schiff', 'Pik 10', 0,
      kern: 'Reise, Ferne, Aufbruch',
      text: 'Das Schiff bricht auf. Es steht für Reisen, für die Ferne und '
          'für Abschied. Im alten Spiel fuhr es zu den Kanarischen Inseln.',
      nomen: 'Ein Aufbruch oder eine Reise',
      dazu: 'Es führt dich weiter weg vom Gewohnten.',
      haus: 'Reisen und Sehnsucht',
      heute: 'Geh einen Weg, den du noch nie gegangen bist.'),
  LenormandKarte(4, 'Haus', 'Herz König', 1,
      kern: 'Zuhause, Familie, Sicherheit',
      text: 'Das Haus steht für dein Zuhause, für die Familie und für alles, '
          'was fest gebaut ist und dir Halt gibt.',
      nomen: 'Dein Zuhause',
      dazu: 'Es wird beständig und vertraut.',
      haus: 'Dein Zuhause und deine Familie',
      heute: 'Mach eine Ecke deiner Wohnung schöner, auch wenn sie klein ist.'),
  LenormandKarte(5, 'Baum', 'Herz 7', 0,
      kern: 'Leben, Wurzeln, lange Dauer',
      text: 'Der Baum wächst langsam. Er steht für das Leben selbst, für deine '
          'Wurzeln und für Dinge, die ihre Zeit brauchen. Auch die Gesundheit '
          'wird ihm zugeordnet. Ob du gesund bist, kann dir aber keine Karte '
          'sagen, sondern nur eine Ärztin oder ein Arzt.',
      nomen: 'Etwas, das langsam wächst',
      dazu: 'Es braucht Zeit und hält dafür lange.',
      haus: 'Deine Kraft und deine Wurzeln',
      heute: 'Setz dich zehn Minuten unter einen Baum oder schau ihn dir an.'),
  LenormandKarte(6, 'Wolken', 'Kreuz König', -1,
      kern: 'Unklarheit, Zweifel, Nebel',
      text: 'Die Wolken verdecken die Sicht. Etwas ist noch nicht klar, '
          'vielleicht ein Missverständnis. Wolken ziehen weiter.',
      nomen: 'Etwas Unklares',
      dazu: 'Noch siehst du nicht alles.',
      haus: 'Was noch im Nebel liegt',
      heute: 'Entscheide heute nichts Großes. Stell lieber eine Frage.'),
  LenormandKarte(7, 'Schlange', 'Kreuz Dame', -1,
      kern: 'Umweg, Verwicklung, Versuchung',
      text: 'Die Schlange kommt nicht geradeaus ans Ziel. Sie steht für '
          'Umwege, Verwicklungen und Versuchung, manche lesen in ihr auch '
          'Weisheit.',
      nomen: 'Eine verwickelte Sache',
      dazu: 'Der Weg dorthin macht Schleifen.',
      haus: 'Umwege und Verwicklungen',
      heute: 'Sag eine Sache heute geradeheraus, freundlich und kurz.'),
  LenormandKarte(8, 'Sarg', 'Karo 9', -1,
      kern: 'Ende, Loslassen, Trauer',
      text: 'Der Sarg ist ein Bild für das Ende einer Sache. Etwas ist vorbei '
          'und darf ruhen, damit Neues Platz hat. Lies ihn nie als Vorhersage '
          'eines Todes.',
      nomen: 'Etwas geht zu Ende',
      dazu: 'Davon darfst du dich verabschieden.',
      haus: 'Was du loslassen darfst',
      heute: 'Räum eine Sache weg, die du nicht mehr brauchst.'),
  LenormandKarte(9, 'Blumen', 'Pik Dame', 1,
      kern: 'Geschenk, Einladung, Freude',
      text: 'Der Blumenstrauß wird überreicht. Er steht für ein Geschenk, eine '
          'Einladung, für Höflichkeit und Schönheit.',
      nomen: 'Ein Geschenk oder eine Einladung',
      dazu: 'Es wird schön und kommt von Herzen.',
      haus: 'Freude und Anerkennung',
      heute: 'Mach jemandem ein ehrliches Kompliment.'),
  LenormandKarte(10, 'Sense', 'Karo Bube', -1,
      kern: 'plötzlicher Schnitt, Ernte, Entscheidung',
      text: 'Die Sense schneidet schnell. Sie steht für etwas Plötzliches, das '
          'sich nicht zurücknehmen lässt, und zugleich für die Ernte.',
      nomen: 'Ein plötzlicher Schnitt',
      dazu: 'Es entscheidet sich schnell.',
      haus: 'Schnelle Entscheidungen',
      heute:
          'Beende eine kleine Sache, die du schon lange vor dir herschiebst.'),
  LenormandKarte(11, 'Rute', 'Kreuz Bube', -1,
      kern: 'Streit, Gespräch, Wiederholung',
      text: 'Die Rute steht für Auseinandersetzung, für Diskussionen und für '
          'Dinge, die sich wiederholen.',
      nomen: 'Ein Streitgespräch',
      dazu: 'Darüber wird viel geredet, vielleicht mehr als einmal.',
      haus: 'Streit und Aussprache',
      heute: 'Hör in einem Gespräch erst ganz zu, bevor du antwortest.'),
  LenormandKarte(12, 'Vögel', 'Karo 7', 0,
      kern: 'Unruhe, Gespräche, Aufregung',
      text: 'Die Vögel zwitschern durcheinander. Sie stehen für Gespräche, '
          'Gerüchte und Unruhe im Kopf. Auf manchen Karten sind es Eulen, dann '
          'denkt man eher an Weisheit.',
      nomen: 'Viele Gespräche',
      dazu: 'Das bringt etwas Unruhe mit.',
      haus: 'Was dich unruhig macht',
      heute:
          'Leg dein Handy eine Stunde weg und achte darauf, was leiser wird.'),
  LenormandKarte(13, 'Kind', 'Pik Bube', 1,
      kern: 'Neubeginn, Neugier, etwas Kleines',
      text: 'Das Kind steht für einen neuen Anfang, für Neugier und '
          'Unbefangenheit, manchmal auch wirklich für ein Kind.',
      nomen: 'Ein neuer Anfang',
      dazu: 'Es ist noch klein und darf wachsen.',
      haus: 'Neues und Kinder',
      heute: 'Probier etwas aus, das du nicht kannst, einfach zum Spaß.'),
  LenormandKarte(14, 'Fuchs', 'Kreuz 9', -1,
      kern: 'Schlauheit, Vorsicht, Täuschung',
      text: 'Der Fuchs ist schlau. Er rät zur Vorsicht, etwas ist vielleicht '
          'nicht so, wie es aussieht. Im alten Spiel lockte er in die Irre.',
      nomen: 'Eine Sache mit Hintergedanken',
      dazu: 'Schau hier genau hin.',
      haus: 'Wo du genau hinschauen solltest',
      heute: 'Lies etwas zweimal, bevor du zusagst oder unterschreibst.'),
  LenormandKarte(15, 'Bär', 'Kreuz 10', 0,
      kern: 'Stärke, Besitz, Einfluss',
      text: 'Der Bär ist stark. Er steht für Kraft und Besitz, als Person für '
          'jemanden mit Einfluss, etwa eine Chefin oder einen älteren '
          'Menschen.',
      nomen: 'Eine starke Person',
      dazu: 'Dahinter steckt viel Kraft.',
      haus: 'Deine Stärke und starke Menschen',
      heute: 'Setz an einer Stelle freundlich eine Grenze.'),
  LenormandKarte(16, 'Sterne', 'Herz 6', 1,
      kern: 'Klarheit, Hoffnung, Ziele',
      text: 'Die Sterne zeigen in der Nacht den Weg. Sie stehen für Hoffnung, '
          'klare Gedanken und deine Ziele.',
      nomen: 'Eine Hoffnung oder ein Ziel',
      dazu: 'Es wird klar und zeigt dir eine Richtung.',
      haus: 'Deine Hoffnungen und Ziele',
      heute: 'Schau heute Abend fünf Minuten in den Himmel.'),
  LenormandKarte(17, 'Storch', 'Herz Dame', 1,
      kern: 'Veränderung, Umzug, Wechsel',
      text: 'Der Storch zieht weiter und kommt wieder. Er steht für '
          'Veränderung, für einen Umzug oder einen neuen Abschnitt.',
      nomen: 'Eine Veränderung',
      dazu: 'Dadurch ändert sich etwas.',
      haus: 'Was sich verändert',
      heute: 'Mach eine Gewohnheit heute einmal anders.'),
  LenormandKarte(18, 'Hund', 'Herz 10', 1,
      kern: 'Freundschaft, Treue, Vertrauen',
      text: 'Der Hund ist treu. Er steht für Freundschaft, Vertrauen und '
          'Menschen, auf die du dich verlassen kannst.',
      nomen: 'Eine Freundschaft',
      dazu: 'Darauf kannst du dich verlassen.',
      haus: 'Deine Freunde',
      heute: 'Danke einer Freundin oder einem Freund für etwas Bestimmtes.'),
  LenormandKarte(19, 'Turm', 'Pik 6', 0,
      kern: 'Abstand, Alleinsein, Amt',
      text: 'Der Turm steht für sich. Er bedeutet Abstand, manchmal '
          'Einsamkeit, und er steht für Ämter und Behörden.',
      nomen: 'Ein Rückzug oder ein Amt',
      dazu: 'Dazu gehört etwas Abstand.',
      haus: 'Ämter, Grenzen und das Alleinsein',
      heute: 'Nimm dir eine halbe Stunde nur für dich.'),
  LenormandKarte(20, 'Park', 'Pik 8', 1,
      kern: 'Öffentlichkeit, Treffen, Gesellschaft',
      text: 'Im Park trifft man Leute. Die Karte steht für Gesellschaft und '
          'für alles, was öffentlich ist.',
      nomen: 'Ein Treffen mit anderen',
      dazu: 'Das spielt sich vor anderen Menschen ab.',
      haus: 'Du unter Menschen',
      heute: 'Geh dorthin, wo Leute sind, und grüß jemanden.'),
  LenormandKarte(21, 'Berg', 'Kreuz 8', -1,
      kern: 'Hindernis, Geduld, Ausdauer',
      text: 'Der Berg steht im Weg. Er bedeutet ein Hindernis. Man kommt '
          'hinüber, aber nicht in einem Schritt.',
      nomen: 'Ein Hindernis',
      dazu: 'Es verzögert sich und kostet Kraft.',
      haus: 'Was dir im Weg steht',
      heute: 'Teil eine große Aufgabe in drei kleine. Mach nur die erste.'),
  LenormandKarte(22, 'Weg', 'Karo Dame', 0,
      kern: 'Entscheidung, Wahl, Möglichkeiten',
      text: 'Der Weg gabelt sich. Eine Entscheidung steht an, und es gibt mehr '
          'als eine Möglichkeit.',
      nomen: 'Eine Entscheidung',
      dazu: 'Du hast dabei die Wahl.',
      haus: 'Deine Entscheidungen',
      heute: 'Schreib zu einer offenen Frage beide Möglichkeiten auf.'),
  LenormandKarte(23, 'Mäuse', 'Kreuz 7', -1,
      kern: 'Verlust, Sorge, etwas nagt',
      text: 'Die Mäuse knabbern. Etwas wird weniger oder eine Sorge nagt an '
          'dir. Oft hilft es, früh hinzuschauen.',
      nomen: 'Eine nagende Sorge',
      dazu: 'Davon wird es nach und nach weniger.',
      haus: 'Was an dir nagt',
      heute: 'Schreib eine Sorge auf und daneben, was du tun kannst.'),
  LenormandKarte(24, 'Herz', 'Herz Bube', 1,
      kern: 'Liebe, Zuneigung, Freude',
      text: 'Das Herz braucht wenig Erklärung. Es steht für Liebe, für tiefe '
          'Gefühle und dafür, mit ganzem Herzen dabei zu sein.',
      nomen: 'Eine Herzenssache',
      dazu: 'Es ist viel Liebe dabei.',
      haus: 'Deine Liebe',
      heute: 'Sag einem Menschen, dass du ihn magst.'),
  LenormandKarte(25, 'Ring', 'Kreuz Ass', 0,
      kern: 'Bindung, Versprechen, Vertrag',
      text: 'Der Ring verbindet. Er steht für Partnerschaft, ein Versprechen '
          'oder einen Vertrag, manchmal für etwas, das sich im Kreis dreht.',
      nomen: 'Eine Bindung oder ein Vertrag',
      dazu: 'Es wird verbindlich.',
      haus: 'Bindungen und Versprechen',
      heute: 'Halte heute ein kleines Versprechen ein, auch eins an dich.'),
  LenormandKarte(26, 'Buch', 'Karo 10', 0,
      kern: 'Geheimnis, Wissen, Verborgenes',
      text: 'Das Buch ist zugeklappt. Es steht für ein Geheimnis, für Wissen '
          'und für das, was du noch nicht weißt. Im alten Spiel war es ein '
          'Zauberbuch.',
      nomen: 'Ein Geheimnis',
      dazu: 'Etwas daran ist noch verborgen.',
      haus: 'Was du noch nicht weißt',
      heute: 'Lies zehn Seiten in einem Buch, das dich neugierig macht.'),
  LenormandKarte(27, 'Brief', 'Pik 7', 0,
      kern: 'Nachricht, Schreiben, Mitteilung',
      text: 'Der Brief bringt eine Nachricht, heute auch als Anruf oder Mail. '
          'Es geht um das, was gesagt oder geschrieben wird.',
      nomen: 'Eine Nachricht',
      dazu: 'Du bekommst etwas Schriftliches oder einen Anruf.',
      haus: 'Nachrichten',
      heute: 'Beantworte eine Nachricht, die schon länger wartet.'),
  LenormandKarte(28, 'Herr', 'Herz Ass', 0,
      kern: 'ein Mann, du selbst oder jemand Nahes',
      text: 'Der Herr ist eine Personenkarte. Er steht für dich, wenn du ihn '
          'als deine Karte nimmst, sonst für einen Mann, der dir nahe ist.',
      nomen: 'Ein Mann, der dir wichtig ist',
      dazu: 'Ein Mann hat damit zu tun.',
      haus: 'Ein wichtiger Mann in deinem Leben',
      heute: 'Denk an einen Mann, der dir gutgetan hat. Sag es ihm, wenn es '
          'geht.'),
  LenormandKarte(29, 'Dame', 'Pik Ass', 0,
      kern: 'eine Frau, du selbst oder jemand Nahes',
      text: 'Die Dame ist eine Personenkarte. Sie steht für dich, wenn du sie '
          'als deine Karte nimmst, sonst für eine Frau, die dir nahe ist.',
      nomen: 'Eine Frau, die dir wichtig ist',
      dazu: 'Eine Frau hat damit zu tun.',
      haus: 'Eine wichtige Frau in deinem Leben',
      heute: 'Denk an eine Frau, die dir gutgetan hat. Sag es ihr, wenn es '
          'geht.'),
  LenormandKarte(30, 'Lilie', 'Pik König', 1,
      kern: 'Harmonie, Familie, Sinnlichkeit',
      text: 'Die Lilie steht für Harmonie in der Familie, dazu für Nähe und '
          'Sinnlichkeit.',
      nomen: 'Harmonie mit den Menschen um dich',
      dazu: 'Es wird friedlich und harmonisch.',
      haus: 'Harmonie und Nähe',
      heute: 'Tu etwas nur, weil es sich gut anfühlt.'),
  LenormandKarte(31, 'Sonne', 'Karo Ass', 1,
      kern: 'Wärme, Lebenskraft, Glück',
      text: 'Die Sonne ist eine sehr freundliche Karte. Sie steht für Wärme, '
          'Lebenskraft und Glück.',
      nomen: 'Ein Erfolg',
      dazu: 'Es geht gut aus und tut dir gut.',
      haus: 'Was dir Kraft gibt',
      heute: 'Geh heute ins Tageslicht, auch wenn es nur kurz ist.'),
  LenormandKarte(32, 'Mond', 'Herz 8', 0,
      kern: 'Gefühle, Intuition, Anerkennung',
      text: 'Der Mond spiegelt die Seele. Er steht für deine Gefühle und dein '
          'Gespür, dazu für Ruhm und Anerkennung.',
      nomen: 'Ein tiefes Gefühl',
      dazu: 'Hier zählt dein Gespür.',
      haus: 'Deine Gefühle',
      heute: 'Frag dich dreimal am Tag: Wie geht es mir gerade?'),
  LenormandKarte(33, 'Schlüssel', 'Karo 8', 1,
      kern: 'Lösung, Sicherheit, Erfolg',
      text: 'Der Schlüssel öffnet. Er steht für den Schlüssel zum Erfolg und '
          'gibt den Karten neben ihm Sicherheit.',
      nomen: 'Eine Lösung',
      dazu: 'Die Karten geben dem viel Gewicht.',
      haus: 'Wo die Lösung liegt',
      heute: 'Such für ein Problem nicht die beste, sondern die erste Lösung.'),
  LenormandKarte(34, 'Fische', 'Karo König', 1,
      kern: 'Geld, Besitz, Fülle',
      text: 'Die Fische stehen für Geld und Besitz. Manche sehen in ihnen auch '
          'das, was tief unter der Oberfläche wirkt.',
      nomen: 'Eine Geldsache',
      dazu: 'Dabei geht es um Geld oder Besitz.',
      haus: 'Geld und Besitz',
      heute: 'Schau kurz nach, wofür du diese Woche Geld ausgegeben hast.'),
  LenormandKarte(35, 'Anker', 'Pik 9', 1,
      kern: 'Arbeit, Halt, Verlässlichkeit',
      text: 'Der Anker hält fest. Er steht für Arbeit, Fleiß und '
          'Verlässlichkeit. Im alten Spiel war er das Bild der Hoffnung: Wer '
          'ihn erreichte, hatte gewonnen.',
      nomen: 'Deine Arbeit',
      dazu: 'Es bekommt einen festen Halt.',
      haus: 'Arbeit und Halt',
      heute: 'Bring eine angefangene Sache ordentlich zu Ende.'),
  LenormandKarte(36, 'Kreuz', 'Kreuz 6', -1,
      kern: 'Last, Schicksal, Bürde',
      text: 'Das Kreuz steht für eine Last und für Schicksal. Es kann dir '
          'zeigen, wo du dir Hilfe holen darfst.',
      nomen: 'Eine Last',
      dazu: 'Das wiegt schwer und ist wichtig.',
      haus: 'Was du trägst',
      heute: 'Bitte jemanden um Hilfe bei etwas, das dir zu schwer ist.'),
];

/// One stop in the history of the deck.
class LenormandStation {
  const LenormandStation(this.wann, this.text, this.quelle, this.url);
  final String wann;
  final String text;
  final String quelle;
  final String url;
}

const _wikiKarten = 'https://de.wikipedia.org/wiki/Lenormandkarten';
const _wikiPerson = 'https://en.wikipedia.org/wiki/Marie_Anne_Lenormand';
const _anleitung = 'https://www.tarotassociation.net/lenormand/GameofHope.pdf';

/// The sheet all card pictures were taken from.
const lenormandBildquelle = 'https://commons.wikimedia.org/wiki/'
    'File:Das_Spiel_der_Hofnung_(The_Game_of_Hope).png';
const lenormandBildnachweis =
    'Johann Kaspar Hechtel, „Das Spiel der Hofnung“, Nürnberg um 1799, '
    'British Museum 1896,0501.495, gemeinfrei, über Wikimedia Commons';

const lenormandGeschichte = <LenormandStation>[
  LenormandStation(
      '1772',
      'Marie Anne Lenormand kommt in Alençon in der Normandie zur Welt. In '
          'Paris wird sie später als Wahrsagerin bekannt. Sie sagte, sie habe '
          'auch Kaiserin Joséphine die Karten gelegt.',
      'Wikipedia: Marie Anne Lenormand (englisch)',
      _wikiPerson),
  LenormandStation(
      'Um 1799',
      'In Nürnberg erscheint „Das Spiel der Hofnung“ von Johann Kaspar '
          'Hechtel, ein Würfelspiel aus 36 Bildkarten in sechs Reihen. Wer auf '
          'dem Anker landet, gewinnt. Die Anleitung schlägt auch schon ein '
          'heiteres Orakel vor: mischen, abheben, dann vier Reihen zu acht und '
          'eine Reihe zu vier Karten auslegen.',
      'Übersetzung der Spielanleitung (englisch)',
      _anleitung),
  LenormandStation(
      '1843',
      'Marie Anne Lenormand stirbt in Paris. Ihr Name kam erst nach ihrem Tod '
          'auf dieses Kartenspiel.',
      'Wikipedia: Lenormandkarten',
      _wikiKarten),
  LenormandStation(
      'Um 1850',
      'Die 36 Karten erscheinen als „Petit Lenormand“. Bilder und Nummern '
          'gehen auf Hechtels Spiel zurück.',
      'Wikipedia: Lenormandkarten',
      _wikiKarten),
  LenormandStation(
      '1972',
      'Detlef Hoffmann zeigt in einem Buch über Wahrsagekarten, dass die '
          'Karten vom „Spiel der Hofnung“ abstammen.',
      'Wikipedia: Lenormandkarten',
      _wikiKarten),
];

const lenormandQuellen = <String, String>{
  'Wikipedia: Lenormandkarten, Bedeutungen und Legungen': _wikiKarten,
  'Wikipedia (englisch): Bedeutungen und große Tafel': _wikiPerson,
};
