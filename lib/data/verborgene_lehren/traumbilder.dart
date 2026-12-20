// Old dream books side by side: what each of them says about a picture in a
// dream, with the page in the scan. The German sentences are short renderings
// of the passages, the Latin is quoted.

import '../akten/akten_modell.dart';
import 'bilder.dart';
import 'modell.dart';

class TraumQuelle {
  const TraumQuelle({
    required this.id,
    required this.name,
    required this.wann,
    required this.werk,
    required this.herkunft,
    required this.start,
    required this.text,
    this.bild,
  });

  /// Identifier at the Internet Archive.
  final String id;
  final String name;
  final String wann;
  final String werk;
  final String herkunft;

  /// First page worth reading, counted from 0.
  final int start;
  final String text;
  final AktenBild? bild;

  Fund fund(int seite) => Fund(id, seite, werk, herkunft: herkunft);
}

class TraumDeutung {
  const TraumDeutung(this.quelle, this.seite, this.text, {this.original = ''});

  final TraumQuelle quelle;

  /// Page of the scan, counted from 0.
  final int seite;
  final String text;
  final String original;
}

class TraumBild {
  const TraumBild(this.id, this.name, this.worte, this.deutungen);

  final String id;
  final String name;

  /// Words that point to this picture, matched as whole words.
  final List<String> worte;
  final List<TraumDeutung> deutungen;
}

const traumArtemidor = TraumQuelle(
  id: 'BIUSante_55615',
  name: 'Artemidor',
  wann: '2. Jahrhundert, Griechenland',
  werk: 'Artemidoros, Symbolik der Träume, deutsch von Krauss, Wien 1881',
  herkunft: 'BIU Santé Paris, gemeinfrei',
  start: 18,
  text: 'Artemidor sammelte jedes Traumbuch, das er finden konnte, und '
      'sprach viele Jahre mit den Wahrsagern auf den Märkten. Bei ihm kommt es darauf an, wer träumt: Derselbe '
      'Traum kann für Arme gut und für Reiche schlecht sein.',
  bild: bildTraumArtemidor,
);

const traumAraber = TraumQuelle(
  id: '10249176bsb',
  name: 'Das arabische Traumbuch',
  wann: 'aus dem Mittelalter, deutsch gedruckt 1702',
  werk: 'Der Musulmannische Traumdeuter, Hamburg 1702',
  herkunft: 'Bayerische Staatsbibliothek, gemeinfrei',
  start: 11,
  text: 'Die Bibliothek nennt als Verfasser Abd ar-Rahman ibn Nasr '
      'asch-Schaizari. Er erzählt mehrfach von Ibn Sirin, dem berühmtesten '
      'Traumdeuter des Islam, gestorben 728. Viele Bücher tragen dessen '
      'Namen. Ob er selbst eines geschrieben hat, ist zweifelhaft.',
  bild: bildTraumArabisch,
);

const traumDaniel = TraumQuelle(
  id: '9412012.nlm.nih.gov',
  name: 'Somniale Danielis',
  wann: 'Mittelalter, gedruckt um 1480',
  werk: 'Somnia Danielis, lateinischer Druck, Rom um 1480',
  herkunft: 'National Library of Medicine, gemeinfrei',
  start: 6,
  text: 'Ein Traumbuch des Mittelalters, so kurz wie ein Nachschlagewerk: '
      'eine Zeile je Traum. Es beruft sich auf den Propheten '
      'Daniel, geschrieben hat er es nicht.',
  bild: bildTraumDaniel,
);

const traumTalmud = TraumQuelle(
  id: 'band-1_202412',
  name: 'Talmud',
  wann: 'Spätantike, Babylonien',
  werk: 'Der babylonische Talmud, Band 1, deutsch von Goldschmidt, 1929',
  herkunft: 'Internet Archive',
  start: 253,
  text: 'Die Gelehrten streiten hier über Träume. Einer sagt: „Ein '
      'ungedeuteter Traum ist wie ein ungelesener Brief.“ Und es steht dort '
      'die Geschichte eines Deuters, der Gutes sagte, wenn man ihn bezahlte, '
      'und Schlechtes, wenn nicht.',
);

const traumQuellen = [
  traumArtemidor,
  traumAraber,
  traumDaniel,
  traumTalmud,
];

/// The Egyptian dream book, for which no free edition exists.
const traumAegypten =
    'Eines der ältesten Traumbücher liegt auf einem ägyptischen Papyrus im '
    'Britischen Museum, genannt Chester Beatty 3. Er gehörte dem Schreiber '
    'Kenhirkhopeschef aus der Arbeitersiedlung Deir el-Medina und war schon '
    'zu seiner Zeit alt. Oft bedeutet dort ein froher Traum etwas '
    'Trauriges. Eine freie Ausgabe mit den einzelnen Deutungen haben wir '
    'nicht gefunden. Deshalb stehen sie hier nicht.';

const traumAegyptenQuelle = AktenQuelle('Wikipedia: Deir el-Medina, englisch',
    'https://en.wikipedia.org/wiki/Deir_el-Medina');

const traumBilder = <TraumBild>[
  TraumBild('zahn', 'Zähne', [
    'Zahn',
    'Zähne',
    'Gebiss',
    'Zahnlücke',
  ], [
    TraumDeutung(
        traumArtemidor,
        56,
        'Der Mund ist das Haus, die Zähne sind die Menschen darin. Geht '
        'ein Zahn verloren, verliert man den Menschen, für den er '
        'steht.'),
    TraumDeutung(
        traumArtemidor,
        57,
        'Fallen alle Zähne aus, leert sich das Haus. Wer Schulden hat, '
        'zahlt sie zurück. Kranke bleiben am Leben.'),
    TraumDeutung(
        traumAraber,
        123,
        'Zähne sind Hausgenossen und Verwandte. Fallen alle aus, lebt '
        'man lange und überlebt seine Verwandten.'),
    TraumDeutung(traumDaniel, 14, 'Viele Zähne verlieren: ein Freund stirbt.',
        original: 'Dentes plures perdere sig. mortem amici'),
    TraumDeutung(
        traumTalmud,
        258,
        'Einem Mann wurde gesagt, die ausgefallenen Zähne seien seine '
        'Kinder. Er hatte den Deuter nicht bezahlt.'),
  ]),
  TraumBild('haar', 'Haare', [
    'Haar',
    'Haare',
    'Frisur',
    'Glatze',
    'kahl',
  ], [
    TraumDeutung(
        traumArtemidor,
        47,
        'Ganz geschoren zu werden ist für die meisten schlecht. '
        'Schneidet ein Friseur die Haare, ist es gut für alle.'),
    TraumDeutung(traumAraber, 115,
        'Haare sind Besitz. Werden sie geschoren, verliert man etwas.'),
    TraumDeutung(
        traumAraber,
        137,
        'Ein Diener träumte, sein Kopf werde rasiert. Ibn Sirin soll '
        'gesagt haben: Er kommt aus der Gewalt seines Herrn.'),
    TraumDeutung(traumDaniel, 11, 'Langes Haar: Ehre.',
        original: 'Caput cum crinibus longis s. honorem'),
    TraumDeutung(traumDaniel, 11, 'Geschorener Kopf: Schaden.',
        original: 'Caput tonsum s. dampnum'),
  ]),
  TraumBild('schlange', 'Schlange', [
    'Schlange',
    'Viper',
    'Natter',
    'Kobra',
  ], [
    TraumDeutung(
        traumArtemidor,
        139,
        'Eine schleichende Krankheit oder ein Feind. Was die Schlange '
        'mit dir tut, das tut auch der Feind. Manchmal Reichtum, weil '
        'Schlangen Schätze bewachen.'),
    TraumDeutung(
        traumAraber,
        208,
        'Ein heimlicher Feind. Wer sie tötet, besiegt ihn. Gehorcht sie '
        'dir, bekommst du Besitz.'),
    TraumDeutung(traumDaniel, 20, 'Schlangen töten: Feinde besiegen.',
        original: 'Serpentes occidere sig. inimicos vincere'),
  ]),
  TraumBild('hund', 'Hund', [
    'Hund',
    'Hündin',
    'Welpe',
  ], [
    TraumDeutung(
        traumArtemidor,
        130,
        'Haushunde stehen für Partner, Haushalt und Besitz. Wedeln sie, '
        'ist alles sicher. Bellen und Beißen bedeutet Streit und '
        'Verlust.'),
    TraumDeutung(
        traumAraber,
        207,
        'Ein Feind, der nicht scharf hasst. Bellen heißt, dass jemand '
        'unfreundlich redet.'),
    TraumDeutung(traumDaniel, 13, 'Hunde bellen hören: Feinde besiegen.',
        original: 'Canes audire latrare … s. superare inimicos'),
    TraumDeutung(
        traumTalmud,
        261,
        'Sag am Morgen einen guten Vers über Hunde, bevor dir ein '
        'schlechter einfällt.'),
  ]),
  TraumBild('loewe', 'Löwe', [
    'Löwe',
    'Löwin',
  ], [
    TraumDeutung(
        traumArtemidor,
        134,
        'Ein zahmer Löwe bringt Glück und Gewinn. Ein drohender steht '
        'für Angst, Krankheit oder einen mächtigen Menschen.'),
    TraumDeutung(
        traumAraber,
        203,
        'Ein mächtiger Feind und starker Herr. Wer auf ihm reitet, '
        'bekommt Macht.'),
    TraumDeutung(
        traumDaniel, 17, 'Ein laufender Löwe: Geschäfte kommen schnell voran.',
        original: 'Leonem currere s. expeditionem de negotiis'),
  ]),
  TraumBild('adler', 'Adler', [
    'Adler',
  ], [
    TraumDeutung(
        traumArtemidor,
        145,
        'Sitzt er auf einem Felsen oder hohen Baum, gelingen Vorhaben. '
        'Fliegt er ruhig, bringt er Glück.'),
    TraumDeutung(
        traumAraber,
        217,
        'Macht und Hoheit. Ein schwarzer Adler ist ein harter '
        'Herrscher.'),
    TraumDeutung(traumDaniel, 9, 'Ein Adler fliegt über dir: Ehre.',
        original: 'Aquilam super se videre volare s. honorem'),
  ]),
  TraumBild('rabe', 'Rabe', [
    'Rabe',
    'Krähe',
  ], [
    TraumDeutung(traumAraber, 218, 'Ein Lügner.'),
    TraumDeutung(traumDaniel, 13, 'Einen Raben hören: Klage.',
        original: 'Corvum audire s. planctum'),
  ]),
  TraumBild('biene', 'Bienen', [
    'Biene',
    'Bienen',
    'Wespe',
    'Wespen',
    'Bienenstock',
  ], [
    TraumDeutung(
        traumArtemidor,
        148,
        'Gut für Bauern und Imker. Für alle anderen Unruhe, Wunden oder '
        'Krankheit. Wespen sind für alle schlecht.'),
    TraumDeutung(traumAraber, 211, 'Ein guter Hausvater und redlicher Mann.'),
    TraumDeutung(traumDaniel, 9, 'Bienen fangen: Gewinn.',
        original: 'Apes capere significat lucrum'),
  ]),
  TraumBild('fisch', 'Fische', [
    'Fisch',
    'Fische',
    'angeln',
  ], [
    TraumDeutung(
        traumArtemidor,
        140,
        'Viele große Fische fangen ist gut und bringt etwas ein. Kleine '
        'nicht.'),
    TraumDeutung(traumAraber, 215,
        'Große und viele Fische sind Reichtum. Kleine machen Sorgen.'),
    TraumDeutung(
        traumDaniel,
        19,
        'Große Fische sehen: Heiterkeit. Fische fangen: ein schlechtes '
        'Zeichen.',
        original: 'Pisces capere malum signum est'),
  ]),
  TraumBild('pferd', 'Pferd', [
    'Pferd',
    'Pferde',
    'Stute',
    'Hengst',
    'Reiten',
    'Ross',
  ], [
    TraumDeutung(
        traumArtemidor,
        84,
        'Ein Pferd reiten, das gut gehorcht, ist gut für alle. Das '
        'Pferd steht auch für die geliebte Frau oder ein Schiff.'),
    TraumDeutung(
        traumDaniel, 14, 'Weiße Pferde: Heiterkeit. Schwarze Pferde: Ärger.',
        original: 'Equos albos videre sig. hilaritatem'),
  ]),
  TraumBild('wasser', 'Wasser und Fluss', [
    'Wasser',
    'Fluss',
    'Bach',
    'Strom',
    'schwimmen',
  ], [
    TraumDeutung(
        traumArtemidor,
        157,
        'Im Fluss stehen und nicht herauskommen bedeutet schweres Leid. '
        'Fließt ein klarer Bach ins Haus, kommt ein reicher Besucher '
        'und hilft. Trübes Wasser schadet dem Haus.'),
    TraumDeutung(traumDaniel, 15,
        'Ein klarer Fluss: Sicherheit. Einen trüben überqueren: Angst.',
        original: 'Flumen clarum s. securitatem'),
    TraumDeutung(traumDaniel, 9, 'Klares Wasser trinken: ein gutes Zeichen.',
        original: 'Aquam claram bibere bonum signum est'),
    TraumDeutung(
        traumTalmud,
        261,
        'Der Strom bedeutet Frieden. Sag morgens einen Vers vom '
        'Frieden, der wie ein Strom kommt.'),
  ]),
  TraumBild('meer', 'Meer', [
    'Meer',
    'Ozean',
    'Welle',
    'Wellen',
  ], [
    TraumDeutung(
        traumArtemidor,
        151,
        'Leichte Wellen: gute Geschäfte. Windstille: nichts geht voran. '
        'Sturm: Verwirrung und Verlust.'),
    TraumDeutung(
        traumDaniel, 17, 'Ruhiges Meer: Heiterkeit. Stürmisches Meer: Zorn.',
        original: 'Mare quietum videre s. hilaritatem'),
  ]),
  TraumBild('regen', 'Regen', [
    'Regen',
  ], [
    TraumDeutung(
        traumArtemidor,
        121,
        'Regen ohne Sturm ist gut für alle, außer für Reisende. '
        'Wolkenbruch und Sturm bringen Gefahr und Verlust.'),
    TraumDeutung(traumAraber, 74, 'Gottes Hilfe.'),
    TraumDeutung(traumDaniel, 19, 'Regen sehen: Überfluss.',
        original: 'Pluviam videre significat habundantiam'),
  ]),
  TraumBild('schnee', 'Schnee', [
    'Schnee',
  ], [
    TraumDeutung(
        traumArtemidor,
        122,
        'Schnee zur falschen Jahreszeit: Die Geschäfte kommen nur '
        'frostig voran.'),
    TraumDeutung(traumDaniel, 18, 'Schnee sehen: ein gutes Zeichen.',
        original: 'Nives videre bonum signum est'),
  ]),
  TraumBild('feuer', 'Feuer', [
    'Feuer',
    'Brand',
    'Flamme',
    'Flammen',
  ], [
    TraumDeutung(
        traumArtemidor,
        122,
        'Ein kleines klares Feuer am Himmel: Vorgesetzte drohen. Ein '
        'riesiges: Feinde oder Hunger.'),
    TraumDeutung(
        traumAraber,
        71,
        'Feuer anzünden, um sich zu wärmen, bringt Vorteil. Wer sich '
        'verbrennt, über den wird schlecht geredet.'),
    TraumDeutung(traumDaniel, 16, 'Feuer sehen: Schaden oder Gefahr.',
        original: 'Ignem videre significat dampnum vel periculum'),
    TraumDeutung(traumDaniel, 13, 'Ein Haus brennen sehen: Ärgernis.',
        original: 'Domum videre ardere sig. scandalum'),
  ]),
  TraumBild('sonne', 'Sonne', [
    'Sonne',
    'Sonnenaufgang',
    'Sonnenuntergang',
  ], [
    TraumDeutung(
        traumArtemidor,
        170,
        'Geht sie klar im Osten auf, ist das gut für alle. Wer etwas '
        'versteckt, wird entdeckt.'),
    TraumDeutung(
        traumAraber, 61, 'Ein König, manchmal auch Vater oder Mutter.'),
    TraumDeutung(traumDaniel, 20,
        'Eine klare Sonne: Die Mächtigen sitzen fest im Sattel.',
        original: 'Solem clarum videre sig. stabilitatem dominorum'),
  ]),
  TraumBild('mond', 'Mond', [
    'Mond',
    'Vollmond',
  ], [
    TraumDeutung(
        traumAraber, 64, 'Liegt der Mond im Schoß, bedeutet er ein Kind.'),
    TraumDeutung(traumDaniel, 17,
        'Heller Mond: Heiterkeit. Fällt der Mond vom Himmel: Krankheit.',
        original: 'Lunam de celo cadere sig. infirmitatem'),
  ]),
  TraumBild('stern', 'Sterne', [
    'Stern',
    'Sterne',
    'Sternschnuppe',
  ], [
    TraumDeutung(traumArtemidor, 174,
        'Fallende Sterne bedeuten für Reiche Armut und Einsamkeit.'),
    TraumDeutung(
        traumDaniel, 20, 'Sterne fallen vom Himmel: Der Kaiser ist in Gefahr.',
        original: 'Stellas cadere de celo sig. periculum imperatoris'),
  ]),
  TraumBild('erdbeben', 'Erdbeben', [
    'Erdbeben',
    'Beben',
  ], [
    TraumDeutung(
        traumArtemidor,
        188,
        'Erdbeben bringen den Menschen Leid. Gut sind sie nur für alle, '
        'die reisen wollen oder Schulden haben.'),
    TraumDeutung(traumAraber, 99,
        'Wer selbst durchgeschüttelt wird, den erwartet nichts Gutes.'),
    TraumDeutung(traumDaniel, 20, 'Ein Erdbeben hören: Böses an diesem Ort.',
        original: 'Terremotum audire sig. malitiam de isto loco'),
  ]),
  TraumBild('berg', 'Berg', [
    'Berg',
    'Gipfel',
  ], [
    TraumDeutung(
        traumAraber,
        93,
        'Einen Berg besteigen bringt Würde und Ehre. Gerade hinauf '
        'klettern heißt Mühe.'),
    TraumDeutung(traumDaniel, 16, 'Auf einem Berg stehen: Gefahr.',
        original: 'In monte videre se significat periculum'),
    TraumDeutung(
        traumTalmud,
        261,
        'Sag morgens einen guten Vers über die Berge, bevor dir ein '
        'trauriger einfällt.'),
  ]),
  TraumBild('treppe', 'Treppe', [
    'Treppe',
    'Leiter',
    'Stufe',
    'Stufen',
  ], [
    TraumDeutung(
        traumArtemidor,
        189,
        'Die Treppe steht für Abreise und Ortswechsel, ihre Stufen für '
        'Fortschritt.'),
    TraumDeutung(traumDaniel, 20, 'Eine Leiter hinaufsteigen: Ehre.',
        original: 'Scalam ascendere sig. honorem'),
    TraumDeutung(traumDaniel, 14, 'Eine Leiter hinabsteigen: Heiterkeit.',
        original: 'Descendere per scalam sig. hilaritatem'),
  ]),
  TraumBild('schiff', 'Schiff', [
    'Schiff',
    'Boot',
    'Segelboot',
  ], [
    TraumDeutung(traumAraber, 82, 'Ein Schiff bedeutet meistens Rettung.'),
    TraumDeutung(
        traumDaniel, 18, 'Schiffe sehen oder mit ihnen fahren ist gut.',
        original: 'Naves videre aut navigare bonum est'),
  ]),
  TraumBild('bruecke', 'Brücke', [
    'Brücke',
  ], [
    TraumDeutung(traumDaniel, 13, 'Von einer Brücke fallen: ein Hindernis.',
        original: 'De ponte cadere significat impedimentum'),
    TraumDeutung(traumDaniel, 19, 'Über eine kaputte Brücke gehen: Furcht.',
        original: 'Pontem ruptum transire sig. timorem'),
  ]),
  TraumBild('fliegen', 'Fliegen', [
    'fliegen',
    'schweben',
    'Flügel',
  ], [
    TraumDeutung(
        traumArtemidor,
        202,
        'Aufrecht und nicht zu hoch über der Erde fliegen bringt Glück. '
        'Mit Flügeln ist es gut für alle.'),
    TraumDeutung(
        traumAraber, 44, 'Besitz und ein bequemes Leben oder eine Reise.'),
    TraumDeutung(traumDaniel, 21, 'Sich fliegen sehen: Man wechselt den Ort.'),
  ]),
  TraumBild('fallen', 'Fallen und nicht wegkommen', [
    'fallen',
    'stürzen',
    'Absturz',
    'Abgrund',
  ], [
    TraumDeutung(traumDaniel, 11,
        'Ins Wasser fallen und nicht aufstehen können: Gefahr.',
        original: 'Cadere in aquam et non posse levare s. mortem vel '
            'periculum'),
    TraumDeutung(traumDaniel, 11, 'Laufen wollen und nicht können: Krankheit.',
        original: 'Currere velle et non posse s. infirmitatem'),
  ]),
  TraumBild('nackt', 'Nackt sein', [
    'nackt',
    'unbekleidet',
    'ausgezogen',
  ], [
    TraumDeutung(
        traumArtemidor,
        118,
        'Gut für Arme und für Menschen mit Schulden, denn sie werden '
        'ihre Sorgen los. Andere verlieren etwas, was das Leben schön '
        'macht.'),
    TraumDeutung(traumDaniel, 18, 'Sich nackt sehen: Mühe.',
        original: 'Nudum se videre esse factum significat labores'),
  ]),
  TraumBild('weinen', 'Weinen', [
    'weinen',
    'weine',
    'weinte',
    'weint',
    'geweint',
    'Tränen',
  ], [
    TraumDeutung(
        traumArtemidor,
        197,
        'Freude. Die Seele verhält sich wie das Wetter: Nach Regen wird '
        'es hell.'),
    TraumDeutung(
        traumAraber,
        40,
        'Oft bedeutet ein Traum sein Gegenteil. Weinen zeigt dann '
        'Freude an.'),
    TraumDeutung(traumDaniel, 19, 'Im Traum weinen: Heiterkeit.',
        original: 'Plangere in sompnio sig. hilaritatem'),
  ]),
  TraumBild('verstorbener', 'Verstorbene', [
    'Verstorbener',
    'Verstorbene',
    'Verstorbenen',
    'Toter',
    'Tote',
    'Toten',
  ], [
    TraumDeutung(traumArtemidor, 197,
        'Waren sie im Leben freundlich zu dir, kommt eine gute Zeit.'),
    TraumDeutung(
        traumAraber,
        146,
        'Was ein Toter im Traum über sich oder andere erzählt, ist '
        'wahr.'),
    TraumDeutung(
        traumDaniel, 17, 'Verstorbene Eltern oder Freunde sehen: Heiterkeit.',
        original: 'Mortuum videre de parentibus seu amicis s. hilaritatem'),
  ]),
  TraumBild('geburt', 'Geburt und Schwangerschaft', [
    'Geburt',
    'schwanger',
    'Schwangerschaft',
    'gebären',
    'geboren',
    'Baby',
  ], [
    TraumDeutung(traumArtemidor, 40,
        'Für Arme viele Güter, für Reiche Sorgen und Prüfungen.'),
    TraumDeutung(
        traumAraber, 114, 'Eine Tochter bedeutet Freude, ein Sohn Sorge.'),
    TraumDeutung(traumDaniel, 14, 'Eine Frau gebären sehen: Sicherheit.',
        original: 'Dominam seu mulierem videre parere s. securitatem'),
  ]),
  TraumBild('hochzeit', 'Hochzeit', [
    'Hochzeit',
    'heiraten',
    'Braut',
    'Bräutigam',
    'geheiratet',
  ], [
    TraumDeutung(traumAraber, 132,
        'Wer seine Braut kennt, gewinnt Ansehen oder Besitz.'),
    TraumDeutung(traumDaniel, 18, 'Hochzeit halten: Schaden.',
        original: 'Nuptias facere s. dampnum'),
  ]),
  TraumBild('spiegel', 'Spiegel', [
    'Spiegel',
    'Spiegelbild',
  ], [
    TraumDeutung(
        traumArtemidor,
        120,
        'Sich selbst ähnlich sehen ist gut für alle, die heiraten '
        'wollen oder traurig sind. Hässlicher auszusehen bedeutet '
        'Krankheit und schlechte Laune.'),
    TraumDeutung(traumDaniel, 14, 'Sein Gesicht im Spiegel sehen: Kinder.',
        original: 'Faciem videre in speculo s. filios habere'),
  ]),
  TraumBild('brot', 'Brot', [
    'Brot',
    'Brötchen',
  ], [
    TraumDeutung(traumAraber, 105,
        'Ehrlich erworbener Besitz und ein friedliches Leben.'),
    TraumDeutung(
        traumDaniel, 19, 'Weißes Brot essen: Gewinn. Schwarzes: Traurigkeit.',
        original: 'Panem album commedere significat lucrum'),
  ]),
  TraumBild('milch', 'Milch', [
    'Milch',
  ], [
    TraumDeutung(traumAraber, 109, 'Glaube oder rechtmäßig erworbener Besitz.'),
    TraumDeutung(traumDaniel, 17, 'Milch trinken: ein gutes Zeichen.',
        original: 'Lac se videre bibere bonum signum est'),
  ]),
  TraumBild('honig', 'Honig', [
    'Honig',
  ], [
    TraumDeutung(traumArtemidor, 334,
        'Wer Brot in Honig taucht, gewinnt Weisheit und Reichtum.'),
    TraumDeutung(traumAraber, 112, 'Reichtum und Genesung.'),
    TraumDeutung(traumDaniel, 18, 'Honig bekommen: Andere tun dir unrecht.',
        original: 'mel accipere s. iniuriatum esse ab aliis'),
  ]),
  TraumBild('ei', 'Eier', [
    'Ei',
    'Eier',
  ], [
    TraumDeutung(
        traumArtemidor,
        189,
        'Wenige Eier bringen Gewinn, viele bringen Sorgen und Streit '
        'vor Gericht.'),
    TraumDeutung(traumDaniel, 19,
        'Weiße Eier: ein gutes Zeichen. Zerbrochene: ein schlechtes.',
        original: 'Ova alba videre bonum signum est'),
  ]),
  TraumBild('blut', 'Blut', [
    'Blut',
    'bluten',
    'blutig',
    'blutete',
  ], [
    TraumDeutung(traumArtemidor, 60,
        'Viel rotes Blut zu spucken bedeutet für Arme Geld.'),
    TraumDeutung(traumDaniel, 20, 'Blut sehen: Schaden.',
        original: 'Sanguinem videre vel exire sig. dampnum'),
  ]),
  TraumBild('schuh', 'Schuhe', [
    'Schuh',
    'Schuhe',
    'Stiefel',
  ], [
    TraumDeutung(
        traumArtemidor, 120, 'Für Schuhe gilt dasselbe wie für Kleider.'),
    TraumDeutung(traumDaniel, 11, 'Neue Schuhe: Trost. Alte: Traurigkeit.',
        original: 'Calciamenta nova habere s. consolationem'),
  ]),
  TraumBild('kleid', 'Kleider', [
    'Kleid',
    'Kleider',
    'Kleidung',
    'Mantel',
    'Hemd',
  ], [
    TraumDeutung(
        traumArtemidor,
        118,
        'Saubere Kleider sind besser als schmutzige. Wer Kleider '
        'wäscht, wird etwas Unangenehmes los.'),
    TraumDeutung(
        traumAraber, 155, 'Weiße Kleider sind gut, gelbe bedeuten Krankheit.'),
    TraumDeutung(traumDaniel, 20, 'Neue Kleider haben: Ehre.',
        original: 'Vestes novas habere significat honorem'),
  ]),
  TraumBild('schmuck', 'Ring und Schmuck', [
    'Ring',
    'Schmuck',
    'Kette',
    'Halskette',
    'Juwel',
    'Edelstein',
  ], [
    TraumDeutung(
        traumArtemidor,
        120,
        'Verliert eine Frau ihre Kette oder ein Mann seinen Ring, geht '
        'ein Besitz oder ein vertrauter Mensch verloren.'),
    TraumDeutung(traumDaniel, 15, 'Edelsteine sehen: Traurigkeit.',
        original: 'Gemmas videre s. tristitiam'),
  ]),
  TraumBild('krone', 'Krone', [
    'Krone',
    'König',
    'Königin',
  ], [
    TraumDeutung(traumDaniel, 11, 'Eine goldene Krone haben: Würde.',
        original: 'Coronam de auro habere s. dignitatem'),
  ]),
  TraumBild('messer', 'Messer und Schwert', [
    'Messer',
    'Schwert',
    'Dolch',
  ], [
    TraumDeutung(
        traumAraber,
        170,
        'Ein gezogenes Schwert bedeutet Zank. Steckt es am Gürtel, '
        'bekommt man ein Amt.'),
    TraumDeutung(traumAraber, 176, 'Das Messer ist der Sohn oder der Bruder.'),
    TraumDeutung(traumDaniel, 13, 'Ein Messer verschenken: Feindschaft.',
        original: 'Cultellum donare s. inimicitiam'),
  ]),
  TraumBild('schluessel', 'Schlüssel', [
    'Schlüssel',
  ], [
    TraumDeutung(
        traumArtemidor,
        238,
        'Wer heiraten will, findet einen treuen Menschen. Eine Reise '
        'wird eher verhindert.'),
  ]),
  TraumBild('baum', 'Baum und Wald', [
    'Baum',
    'Bäume',
    'Wald',
    'Wälder',
  ], [
    TraumDeutung(traumAraber, 99, 'Bäume stehen für Menschen.'),
    TraumDeutung(traumDaniel, 9,
        'Bäume sehen oder hinaufklettern: Ehre. Dürre Bäume: Täuschung.',
        original: 'Arbores videre vel ascendere s. honorem'),
    TraumDeutung(traumDaniel, 16, 'Durch einen Wald gehen: Mühe.',
        original: 'In silva se videre ambulare sig. labores'),
  ]),
  TraumBild('blume', 'Rosen und Blumen', [
    'Rose',
    'Rosen',
    'Blume',
    'Blumen',
    'Blüte',
  ], [
    TraumDeutung(traumAraber, 107, 'Abgeschnittene Rosen bedeuten Ärger.'),
    TraumDeutung(traumDaniel, 20, 'Rosen sehen oder haben: Heiterkeit.',
        original: 'Rosas videre vel habere sig. hilaritatem'),
  ]),
  TraumBild('brunnen', 'Brunnen und Quelle', [
    'Brunnen',
    'Quelle',
  ], [
    TraumDeutung(traumDaniel, 15, 'Klare Quellen sehen: Überfluss.',
        original: 'Fontanas claras videre s. habundantiam'),
    TraumDeutung(
        traumTalmud,
        261,
        'Ein Brunnen bedeutet Frieden, sagt einer. Ein anderer sagt: '
        'die Lehre. Ein dritter: das Leben.'),
  ]),
  TraumBild('maus', 'Maus', [
    'Maus',
    'Mäuse',
  ], [
    TraumDeutung(
        traumArtemidor,
        225,
        'Ein Mitbewohner. Viele Mäuse, die fröhlich spielen, bedeuten '
        'große Freude.'),
  ]),
  TraumBild('wolf', 'Wolf', [
    'Wolf',
    'Wölfe',
  ], [
    TraumDeutung(
        traumAraber, 205, 'Ein harter Fürst, ein Dieb oder ein Lügner.'),
    TraumDeutung(traumDaniel, 17, 'Einen Wolf sehen: sicher vor Feinden.',
        original: 'Lupum videre signi. securitatem ab inimicis'),
  ]),
  TraumBild('katze', 'Katze', [
    'Katze',
    'Kater',
  ], [
    TraumDeutung(traumAraber, 206, 'Ein Dieb. Greift sie an, wird man krank.'),
  ]),
  TraumBild('ameise', 'Ameisen', [
    'Ameise',
    'Ameisen',
  ], [
    TraumDeutung(traumDaniel, 15, 'Ameisen sehen: Streit.',
        original: 'Formicas videre s. litem'),
  ]),
  TraumBild('skorpion', 'Skorpion', [
    'Skorpion',
  ], [
    TraumDeutung(traumArtemidor, 140, 'Skrupellose Menschen.'),
  ]),
  TraumBild('vogel', 'Vögel', [
    'Vogel',
    'Vögel',
    'Taube',
    'Tauben',
  ], [
    TraumDeutung(traumDaniel, 9, 'Viele Vögel sehen: Schaden.',
        original: 'Aves plures videre s. dampnum'),
    TraumDeutung(traumDaniel, 13, 'Eine Taube sehen: Traurigkeit.',
        original: 'Columbam videre s. tristitiam'),
    TraumDeutung(traumTalmud, 261, 'Der Vogel bedeutet Frieden.'),
  ]),
  TraumBild('drache', 'Drache', [
    'Drache',
    'Drachen',
  ], [
    TraumDeutung(traumDaniel, 13, 'Drachen sehen: Gewinn.',
        original: 'Dracones videre sig. lucrum'),
  ]),
  TraumBild('geld', 'Geld und Gold', [
    'Geld',
    'Gold',
    'Münze',
    'Münzen',
    'Schatz',
  ], [
    TraumDeutung(
        traumArtemidor,
        197,
        'Viel Geld bedeutet Sorgen, ein großer Schatz sogar Kummer. '
        'Silber steht für Verträge.'),
    TraumDeutung(
        traumAraber,
        163,
        'Mehr als vier Goldstücke bringen Ärger. Weniger bedeuten '
        'Kinder.'),
  ]),
  TraumBild('eltern', 'Vater und Mutter', [
    'Vater',
    'Mutter',
    'Mama',
    'Papa',
    'Eltern',
  ], [
    TraumDeutung(traumDaniel, 17, 'Die lebende Mutter sehen: Heiterkeit.',
        original: 'Matrem videre vivam s. hilaritatem'),
    TraumDeutung(traumDaniel, 19, 'Den Vater sehen: Trost.',
        original: 'Patrem videre sig. consolationem'),
  ]),
  TraumBild('kirche', 'Kirche', [
    'Kirche',
    'Dom',
    'Kapelle',
  ], [
    TraumDeutung(traumDaniel, 16, 'Sich in der Kirche sehen: Heiterkeit.',
        original: 'In ecclesia se videre sig. hilaritatem'),
  ]),
  TraumBild('krank', 'Krank sein', [
    'krank',
    'Krankheit',
    'Krankenhaus',
  ], [
    TraumDeutung(traumDaniel, 16, 'Sich krank sehen: Traurigkeit.',
        original: 'Infirmum se videre significat tristitiam'),
  ]),
];
