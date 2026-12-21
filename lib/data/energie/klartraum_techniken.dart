// Techniques for the night, step by step, and where they come from.

import '../akten/akten_modell.dart';

class KlartraumTechnik {
  const KlartraumTechnik({
    required this.id,
    required this.name,
    required this.kurz,
    required this.schritte,
    required this.belegt,
    required this.quellen,
    this.achtung = '',
  });

  final String id;
  final String name;
  final String kurz;
  final List<String> schritte;

  /// What studies found, in plain words.
  final String belegt;
  final String achtung;
  final List<AktenQuelle> quellen;
}

const _aspy = AktenQuelle('Aspy 2020, Studie mit 355 Teilnehmern',
    'https://pmc.ncbi.nlm.nih.gov/articles/PMC7379166/');
const _wiki = AktenQuelle(
    'Wikipedia: Lucid dream', 'https://en.wikipedia.org/wiki/Lucid_dream');
const _laberge = AktenQuelle('Wikipedia: Stephen LaBerge',
    'https://en.wikipedia.org/wiki/Stephen_LaBerge');
const _psi = AktenQuelle('Psi Encyclopedia: Lucid Dreaming',
    'https://psi-encyclopedia.spr.ac.uk/articles/lucid-dreaming/');

const klartraumTechniken = [
  KlartraumTechnik(
    id: 'mild',
    name: 'MILD',
    kurz: 'Du nimmst dir vor, den Traum zu erkennen.',
    schritte: [
      'Ruf dir den letzten Traum zurück, so genau du kannst.',
      'Such darin eine Stelle, die im Wachen unmöglich wäre.',
      'Sag dir langsam: Wenn ich das nächste Mal träume, erinnere ich mich '
          'daran, dass ich träume.',
      'Geh in Gedanken in den Traum zurück. An dieser Stelle merkst du: Ich '
          'träume.',
      'Wechsle zwischen Satz und Bild, bis du einschläfst.',
    ],
    belegt: 'MILD stammt von Stephen LaBerge. Nach fünf Stunden Schlaf geübt, '
        'gehört es zu den am besten untersuchten Wegen. Es half vor allem '
        'Menschen, die sich gut an Träume erinnern und danach schnell wieder '
        'einschliefen.',
    quellen: [_aspy, _laberge],
  ),
  KlartraumTechnik(
    id: 'wbtb',
    name: 'WBTB',
    kurz: 'Kurz aufwachen, dann mit klarem Kopf weiterschlafen.',
    schritte: [
      'Stell einen leisen Wecker auf etwa fünf Stunden nach dem Einschlafen.',
      'Steh auf, trink einen Schluck Wasser, lass das Licht klein.',
      'Schreib zwei Stichworte zu deinem letzten Traum auf.',
      'Leg dich nach fünf bis zehn Minuten wieder hin.',
      'Üb dabei MILD oder SSILD und lass dich in den Schlaf sinken.',
    ],
    belegt: 'Zusammen mit Realitätschecks und MILD hatten die Teilnehmer einer '
        'australischen Studie in 17 von 100 Nächten einen Klartraum, vorher in '
        '9 von 100. Die Schlafqualität litt in der Folgestudie nicht.',
    achtung: 'Nur in Nächten, nach denen du ausschlafen kannst.',
    quellen: [_aspy],
  ),
  KlartraumTechnik(
    id: 'ssild',
    name: 'SSILD',
    kurz: 'Sehen, hören, spüren im Wechsel.',
    schritte: [
      'Wach nach etwa fünf Stunden auf und leg dich bequem wieder hin.',
      'Schau in das Dunkel hinter deinen Lidern.',
      'Lausch auf Geräusche, auch auf die in deinem Kopf.',
      'Spür deinen Körper: Gewicht, Wärme, Kribbeln.',
      'Vier schnelle Runden, dann vier langsame. Dreh dich in deine '
          'Schlaflage und lass los.',
    ],
    belegt:
        'Der Wechsel der Sinne wirkte in der Studie von 2020 ähnlich gut wie '
        'MILD. Beides gemischt brachte nicht mehr als eines allein.',
    quellen: [_aspy],
  ),
  KlartraumTechnik(
    id: 'wild',
    name: 'WILD',
    kurz: 'Der Körper schläft ein, du bleibst wach.',
    schritte: [
      'Leg dich nach einer Schlafpause auf den Rücken oder auf die Seite.',
      'Entspann dich von den Füßen bis zur Stirn.',
      'Zähl deinen Atem. Nach jeder Zahl denkst du: Ich träume.',
      'Bilder tauchen auf. Schau zu, ohne nach ihnen zu greifen.',
      'Wird eine Szene fest, geh einfach hinein.',
    ],
    belegt:
        'LaBerge zeichnete im Schlaflabor beide Wege auf. Wach in den Traum '
        'zu gehen war der seltenere.',
    achtung: 'Es kann eine Schlafstarre auftreten: Du bist wach, kannst dich '
        'aber kurz nicht bewegen. Das macht manchen Angst. Beweg einen Finger, '
        'dann löst sie sich.',
    quellen: [_wiki, _laberge],
  ),
  KlartraumTechnik(
    id: 'haende',
    name: 'Hände suchen',
    kurz: 'Ein ruhiger Weg ohne Wecker.',
    schritte: [
      'Setz dich entspannt aufs Bett und schau auf deine Handflächen.',
      'Sag dir fünf Minuten lang: Heute Nacht sehe ich im Traum meine Hände '
          'und weiß, dass ich träume.',
      'Lass den Gedanken los und schlaf ein.',
      'Wachst du nachts auf, schau kurz auf deine Hände und wiederhol den '
          'Satz.',
    ],
    belegt: 'Eine Übung aus der Praxis. Größere Studien nur zu dieser Methode '
        'haben wir nicht gefunden.',
    quellen: [_psi],
  ),
];

/// Nights in which nothing was practised.
const klartraumOhneTechnik = 'keine';

String klartraumTechnikName(String id) => klartraumTechniken
    .firstWhere((t) => t.id == id,
        orElse: () => const KlartraumTechnik(
            id: klartraumOhneTechnik,
            name: 'Keine Übung',
            kurz: '',
            schritte: [],
            belegt: '',
            quellen: []))
    .name;

const klartraumGeschichte =
    'Frederik van Eeden sammelte von 1898 bis 1912 eigene Träume und gab ihnen '
    '1913 den Namen „lucid dreams“.\n\n'
    'Am 12. April 1975 zeichnete Keith Hearne in England zum ersten Mal Signale '
    'aus einem Klartraum auf. Sein Schläfer Alan Worsley bewegte im Traum die '
    'Augen so, wie sie es verabredet hatten.\n\n'
    'Stephen LaBerge wies es wenig später in Stanford unabhängig davon nach, '
    'machte 1980 seinen Doktor darüber und gründete 1987 das Lucidity '
    'Institute.\n\n'
    'Viel älter ist die Übung in Asien. Der tibetische Traumyoga gehört zum '
    'buddhistischen Weg.';

const klartraumQuellen = [
  _aspy,
  AktenQuelle('Keith Hearne, eigene Seite', 'https://www.keithhearne.com/'),
  _laberge,
  _wiki,
  _psi,
];
