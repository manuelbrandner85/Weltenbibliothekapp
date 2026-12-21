// Pressure points: where they are, how to press, what the tradition says and
// when to leave them alone.

import '../akten/akten_modell.dart';

/// Where on the body a point lies, to group the list.
enum MeridianAnsicht {
  vorne('Vorne'),
  hinten('Hinten'),
  gesicht('Gesicht'),
  handinnen('Hand innen'),
  handruecken('Handrücken'),
  bein('Bein innen'),
  fuss('Fuß oben'),
  sohle('Fußsohle');

  const MeridianAnsicht(this.label);
  final String label;
}

class DruckPunkt {
  const DruckPunkt({
    required this.id,
    required this.name,
    required this.deutsch,
    required this.ansicht,
    required this.lage,
    required this.tradition,
    required this.url,
    this.mass,
    this.vorsicht,
    this.schwanger = false,
    this.sekunden = 120,
    this.doppelt = true,
  });

  /// German short form, for example Di4.
  final String id;

  /// Chinese name and its meaning.
  final String name;
  final String deutsch;
  final MeridianAnsicht ansicht;

  final String lage;

  /// How to measure with your own fingers.
  final String? mass;
  final String tradition;
  final String? vorsicht;

  /// Leave it out during pregnancy.
  final bool schwanger;
  final int sekunden;

  /// The point is on both sides of the body.
  final bool doppelt;
  final String url;
}

const _y = 'https://www.yinyanghouse.com/theory/acupuncturepoints';
const _bauch = 'Nicht direkt nach dem Essen und nur sanft drücken.';

const druckPunkte = <DruckPunkt>[
  // Front
  DruckPunkt(
    id: 'KG17',
    name: 'Danzhong',
    deutsch: 'Mitte der Brust',
    ansicht: MeridianAnsicht.vorne,
    lage: 'Mitten auf dem Brustbein, auf der Höhe der Brustwarzen.',
    tradition: 'Die Lehre nennt ihn Treffpunkt des Qi. Er wird bei engem '
        'Brustgefühl und flachem Atem gedrückt.',
    vorsicht: 'Nur sanft kreisen, der Knochen liegt direkt darunter. Bei '
        'Schmerzen in der Brust sofort den Notruf 112 wählen.',
    sekunden: 60,
    doppelt: false,
    url: '$_y/cv17/',
  ),
  DruckPunkt(
    id: 'KG12',
    name: 'Zhongwan',
    deutsch: 'Mitte des Bauches',
    ansicht: MeridianAnsicht.vorne,
    lage: 'Auf der Mittellinie des Bauches, in der Mitte zwischen Nabel und '
        'dem unteren Ende des Brustbeins.',
    mass: 'Vier Daumenbreiten über dem Nabel.',
    tradition: 'Er gilt als wichtigster Punkt für den Magen, bei Völlegefühl '
        'und wenn Stress auf den Bauch schlägt.',
    vorsicht: _bauch,
    schwanger: true,
    doppelt: false,
    url: '$_y/cv12/',
  ),
  DruckPunkt(
    id: 'Ma25',
    name: 'Tianshu',
    deutsch: 'Angelpunkt des Himmels',
    ansicht: MeridianAnsicht.vorne,
    lage: 'Auf der Höhe des Nabels, links und rechts davon.',
    mass: 'Zwei Daumenbreiten neben dem Nabel.',
    tradition: 'Er wird bei trägem oder unruhigem Darm genutzt.',
    vorsicht: _bauch,
    schwanger: true,
    url: '$_y/st25/',
  ),
  DruckPunkt(
    id: 'KG6',
    name: 'Qihai',
    deutsch: 'Meer des Qi',
    ansicht: MeridianAnsicht.vorne,
    lage: 'Auf der Mittellinie unterhalb des Nabels.',
    mass: 'Zwei Finger breit unter dem Nabel.',
    tradition: 'Hier sammelt sich nach der Lehre die Lebenskraft. Er wird bei '
        'Müdigkeit und Schwäche gedrückt.',
    vorsicht: _bauch,
    schwanger: true,
    doppelt: false,
    url: '$_y/cv6/',
  ),
  DruckPunkt(
    id: 'KG4',
    name: 'Guanyuan',
    deutsch: 'Pass des Ursprungs',
    ansicht: MeridianAnsicht.vorne,
    lage: 'Auf der Mittellinie des Unterbauchs, oberhalb des Schambeins.',
    mass: 'Zwei Daumenbreiten über dem Schambein.',
    tradition: 'Er gilt als Punkt für die Grundkraft, bei Erschöpfung und '
        'kaltem Bauch.',
    vorsicht: _bauch,
    schwanger: true,
    doppelt: false,
    url: '$_y/cv4/',
  ),
  DruckPunkt(
    id: 'Di11',
    name: 'Quchi',
    deutsch: 'Teich an der Biegung',
    ansicht: MeridianAnsicht.vorne,
    lage: 'Am äußeren Ende der Ellenbogenfalte. Beug den Arm, dann siehst du '
        'die Falte.',
    tradition: 'Nach der Lehre kühlt er Hitze. Er wird bei gereizter Haut und '
        'bei Beschwerden am Ellenbogen genutzt.',
    url: '$_y/li11/',
  ),
  DruckPunkt(
    id: 'Mi10',
    name: 'Xuehai',
    deutsch: 'Meer des Blutes',
    ansicht: MeridianAnsicht.vorne,
    lage: 'Oberhalb des Knies auf dem Muskel an der Innenseite des '
        'Oberschenkels.',
    mass: 'Zwei Daumenbreiten über der inneren oberen Ecke der Kniescheibe.',
    tradition: 'Er wird dem Blut zugeordnet, bei Regelbeschwerden und '
        'juckender Haut.',
    schwanger: true,
    url: '$_y/sp10/',
  ),
  DruckPunkt(
    id: 'Ma36',
    name: 'Zusanli',
    deutsch: 'Drei Meilen am Bein',
    ansicht: MeridianAnsicht.vorne,
    lage: 'Unter dem Knie, außen neben der Schienbeinkante.',
    mass: 'Vier Finger breit unter der Kniescheibe, dann einen Finger breit '
        'nach außen.',
    tradition: 'Einer der bekanntesten Punkte. Er soll Magen und Milz '
        'stärken und bei Müdigkeit neue Kraft geben.',
    url: '$_y/st36/',
  ),
  DruckPunkt(
    id: 'Gb34',
    name: 'Yanglingquan',
    deutsch: 'Quelle am Yang-Hügel',
    ansicht: MeridianAnsicht.vorne,
    lage: 'Außen am Unterschenkel, in der Mulde vor und unter dem '
        'Wadenbeinköpfchen.',
    tradition: 'Treffpunkt der Sehnen. Er wird bei verspannten Muskeln und '
        'Krämpfen genutzt.',
    url: '$_y/gb34/',
  ),
  DruckPunkt(
    id: 'Ma40',
    name: 'Fenglong',
    deutsch: 'Üppige Wölbung',
    ansicht: MeridianAnsicht.vorne,
    lage: 'Auf der halben Länge des Unterschenkels, außen auf dem Muskel.',
    mass: 'Zwei Finger breit neben der Schienbeinkante.',
    tradition: 'Er gilt als der Punkt gegen Schleim, zum Beispiel bei einem '
        'Kloßgefühl im Hals.',
    url: '$_y/st40/',
  ),
  // Back
  DruckPunkt(
    id: 'Gb20',
    name: 'Fengchi',
    deutsch: 'Teich des Windes',
    ansicht: MeridianAnsicht.hinten,
    lage: 'Unter dem Schädelrand, in der Mulde zwischen den beiden großen '
        'Nackenmuskeln.',
    tradition: 'Er wird bei steifem Nacken, Kopfschmerz am Hinterkopf und '
        'müden Augen genutzt.',
    url: '$_y/gb20/',
  ),
  DruckPunkt(
    id: 'Bl10',
    name: 'Tianzhu',
    deutsch: 'Säule des Himmels',
    ansicht: MeridianAnsicht.hinten,
    lage: 'Im Nacken, etwas unter dem Haaransatz, außen am dicken '
        'Muskelstrang neben der Wirbelsäule.',
    mass: 'Gut eine Daumenbreite neben der Mitte.',
    tradition: 'Er soll einen steifen Nacken lösen und den Geist beruhigen.',
    url: '$_y/ub10/',
  ),
  DruckPunkt(
    id: 'Gb21',
    name: 'Jianjing',
    deutsch: 'Brunnen der Schulter',
    ansicht: MeridianAnsicht.hinten,
    lage: 'Oben auf der Schulter, in der Mitte zwischen Nacken und '
        'Schulterspitze, am höchsten Punkt.',
    tradition: 'Er wird bei harten Schultern gedrückt. Nach der Lehre zieht er '
        'die Kraft nach unten.',
    schwanger: true,
    url: '$_y/gb21/',
  ),
  DruckPunkt(
    id: 'Bl23',
    name: 'Shenshu',
    deutsch: 'Punkt der Nieren',
    ansicht: MeridianAnsicht.hinten,
    lage: 'Am unteren Rücken auf Höhe des zweiten Lendenwirbels, neben der '
        'Wirbelsäule.',
    mass: 'Zwei Finger breit neben der Mitte.',
    tradition: 'Er wird den Nieren zugeordnet, bei müdem Kreuz und '
        'Erschöpfung.',
    vorsicht: 'Nie auf die Wirbelsäule drücken. Warm reiben genügt.',
    url: '$_y/ub23/',
  ),
  DruckPunkt(
    id: 'Bl40',
    name: 'Weizhong',
    deutsch: 'Mitte der Beuge',
    ansicht: MeridianAnsicht.hinten,
    lage: 'Genau in der Mitte der Kniekehle.',
    tradition: 'Er gilt als der Punkt für den unteren Rücken.',
    vorsicht: 'Nur ganz sanft, hier laufen Gefäße und Nerven. Nicht bei '
        'Krampfadern oder nach einer Thrombose.',
    sekunden: 60,
    url: '$_y/ub40/',
  ),
  DruckPunkt(
    id: 'Bl57',
    name: 'Chengshan',
    deutsch: 'Stütze des Berges',
    ansicht: MeridianAnsicht.hinten,
    lage: 'In der Mitte der Wade, in der Spitze unter dem Wadenmuskel. Heb '
        'die Ferse, dann siehst du sie.',
    tradition: 'Er wird bei Wadenkrämpfen und schweren Beinen gedrückt.',
    vorsicht: 'Nicht bei geschwollener, heißer oder schmerzender Wade. Das '
        'muss ein Arzt ansehen.',
    url: '$_y/ub57/',
  ),
  DruckPunkt(
    id: 'Bl60',
    name: 'Kunlun',
    deutsch: 'Kunlun-Gebirge',
    ansicht: MeridianAnsicht.hinten,
    lage: 'In der Mulde zwischen dem äußeren Knöchel und der Achillessehne.',
    tradition: 'Er wird bei Schmerzen entlang der Wirbelsäule und bei '
        'Kopfdruck genutzt.',
    schwanger: true,
    url: '$_y/ub60/',
  ),
  // Face
  DruckPunkt(
    id: 'LG20',
    name: 'Baihui',
    deutsch: 'Hundert Treffen',
    ansicht: MeridianAnsicht.gesicht,
    lage: 'Oben auf dem Scheitel, auf der Linie zwischen den Spitzen beider '
        'Ohren.',
    tradition: 'Er wird bei Kopfdruck, Schwindel und Unruhe gehalten.',
    doppelt: false,
    sekunden: 60,
    url: '$_y/gv20/',
  ),
  DruckPunkt(
    id: 'Yintang',
    name: 'Yintang',
    deutsch: 'Halle des Siegels',
    ansicht: MeridianAnsicht.gesicht,
    lage: 'Genau in der Mitte zwischen den Augenbrauen.',
    tradition: 'Er wird bei Anspannung und Sorgen gedrückt. Eine '
        'amerikanische Krebsklinik zeigt ihn ihren Patienten gegen Stress.',
    doppelt: false,
    url: 'https://www.mskcc.org/cancer-care/patient-education/'
        'acupressure-stress-and-anxiety',
  ),
  DruckPunkt(
    id: 'Bl2',
    name: 'Zanzhu',
    deutsch: 'Gesammelter Bambus',
    ansicht: MeridianAnsicht.gesicht,
    lage: 'Am inneren Ende der Augenbraue, in der kleinen Kerbe des Knochens.',
    tradition: 'Er wird bei müden Augen und Druck in der Stirn genutzt.',
    vorsicht: 'Nach oben gegen den Knochen drücken, nie auf das Auge.',
    sekunden: 60,
    url: '$_y/ub2/',
  ),
  DruckPunkt(
    id: 'Di20',
    name: 'Yingxiang',
    deutsch: 'Duft empfangen',
    ansicht: MeridianAnsicht.gesicht,
    lage: 'Neben dem Nasenflügel in der Falte, die zum Mund führt.',
    tradition: 'Er soll eine verstopfte Nase frei machen.',
    sekunden: 60,
    url: '$_y/li20/',
  ),
  DruckPunkt(
    id: 'Ma6',
    name: 'Jiache',
    deutsch: 'Kieferknochen',
    ansicht: MeridianAnsicht.gesicht,
    lage: 'Auf dem Kaumuskel vor dem Kieferwinkel. Beiß kurz zu, dann wölbt '
        'er sich.',
    mass: 'Einen Finger breit vor und über dem Kieferwinkel.',
    tradition: 'Er wird bei angespanntem Kiefer und nach dem '
        'Zähneknirschen genutzt.',
    sekunden: 60,
    url: '$_y/st6/',
  ),
  // Inner hand and forearm
  DruckPunkt(
    id: 'Pe8',
    name: 'Laogong',
    deutsch: 'Palast der Arbeit',
    ansicht: MeridianAnsicht.handinnen,
    lage: 'In der Mitte der Handfläche. Mach locker eine Faust: Dort, wo der '
        'Mittelfinger hinzeigt.',
    tradition: 'Im Qigong gilt er als Tor der Kraft. Er soll Hitze und Unruhe '
        'nehmen.',
    url: '$_y/pc8/',
  ),
  DruckPunkt(
    id: 'He7',
    name: 'Shenmen',
    deutsch: 'Tor des Geistes',
    ansicht: MeridianAnsicht.handinnen,
    lage: 'In der Handgelenksfalte auf der Seite des kleinen Fingers, in der '
        'Mulde neben der Sehne.',
    tradition: 'Er wird dem Herzen zugeordnet, bei schlechtem Schlaf und '
        'innerer Unruhe.',
    url: '$_y/ht7/',
  ),
  DruckPunkt(
    id: 'Pe6',
    name: 'Neiguan',
    deutsch: 'Inneres Tor',
    ansicht: MeridianAnsicht.handinnen,
    lage: 'Am inneren Unterarm zwischen den beiden Sehnen, unterhalb der '
        'Handgelenksfalte.',
    mass: 'Leg drei Finger der anderen Hand quer an die Falte. Der Punkt '
        'liegt direkt unter dem Zeigefinger.',
    tradition: 'Er wird bei Übelkeit und auf Reisen gedrückt. Für Übelkeit '
        'nach Operationen gibt es viele Studien, siehe Wissen.',
    sekunden: 150,
    url: 'https://www.mskcc.org/cancer-care/patient-education/'
        'acupressure-nausea-and-vomiting',
  ),
  DruckPunkt(
    id: 'Lu7',
    name: 'Lieque',
    deutsch: 'Unterbrochene Reihe',
    ansicht: MeridianAnsicht.handinnen,
    lage: 'Auf der Daumenseite des Unterarms, knapp über dem vorstehenden '
        'Knochen am Handgelenk.',
    mass: 'Zwei Finger breit über der Handgelenksfalte.',
    tradition: 'Er wird bei beginnender Erkältung, Kratzen im Hals und steifem '
        'Nacken genutzt.',
    url: '$_y/lu7/',
  ),
  // Back of the hand
  DruckPunkt(
    id: 'Di4',
    name: 'Hegu',
    deutsch: 'Tal der Vereinigung',
    ansicht: MeridianAnsicht.handruecken,
    lage: 'Zwischen Daumen und Zeigefinger. Drück beide zusammen: Der Punkt '
        'liegt oben auf dem Muskel, der sich wölbt.',
    tradition: 'Er wird bei Kopfschmerz, Zahnweh und Beschwerden im Gesicht '
        'gedrückt.',
    schwanger: true,
    sekunden: 150,
    url: 'https://www.mskcc.org/cancer-care/patient-education/'
        'acupressure-pain-and-headaches',
  ),
  DruckPunkt(
    id: 'Dü3',
    name: 'Houxi',
    deutsch: 'Hinterer Bach',
    ansicht: MeridianAnsicht.handruecken,
    lage: 'An der Außenkante der Hand unter dem Grundgelenk des kleinen '
        'Fingers. Bei lockerer Faust endet dort die Handfalte.',
    tradition: 'Er wird bei steifem Nacken und Rückenschmerz genutzt.',
    url: '$_y/si3/',
  ),
  DruckPunkt(
    id: '3E5',
    name: 'Waiguan',
    deutsch: 'Äußeres Tor',
    ansicht: MeridianAnsicht.handruecken,
    lage: 'Am äußeren Unterarm zwischen Elle und Speiche.',
    mass: 'Zwei Daumenbreiten über der Handgelenksfalte.',
    tradition: 'Er wird am Anfang einer Erkältung und bei Kopfschmerz an der '
        'Seite genutzt.',
    url: '$_y/th5/',
  ),
  // Inner leg
  DruckPunkt(
    id: 'Mi9',
    name: 'Yinlingquan',
    deutsch: 'Quelle am Yin-Hügel',
    ansicht: MeridianAnsicht.bein,
    lage: 'Innen am Unterschenkel, in der Mulde unter dem dicken Ende des '
        'Schienbeins.',
    tradition: 'Er soll Wasser und Feuchtigkeit ausleiten, bei schweren '
        'Beinen.',
    url: '$_y/sp9/',
  ),
  DruckPunkt(
    id: 'Mi6',
    name: 'Sanyinjiao',
    deutsch: 'Kreuzung der drei Yin',
    ansicht: MeridianAnsicht.bein,
    lage: 'Innen am Unterschenkel, direkt hinter der Schienbeinkante.',
    mass: 'Vier Finger breit über der Spitze des inneren Knöchels.',
    tradition: 'Hier treffen sich drei Meridiane. Er wird bei '
        'Regelbeschwerden, schlechtem Schlaf und Unruhe genutzt.',
    schwanger: true,
    url: '$_y/sp6/',
  ),
  DruckPunkt(
    id: 'Ni3',
    name: 'Taixi',
    deutsch: 'Großer Bach',
    ansicht: MeridianAnsicht.bein,
    lage: 'In der Mulde zwischen dem inneren Knöchel und der Achillessehne.',
    tradition: 'Er soll die Nierenkraft nähren, bei müdem Rücken und innerer '
        'Hitze am Abend.',
    url: '$_y/kd3/',
  ),
  // Foot
  DruckPunkt(
    id: 'Le3',
    name: 'Taichong',
    deutsch: 'Große Woge',
    ansicht: MeridianAnsicht.fuss,
    lage: 'Auf dem Fußrücken in der Mulde zwischen dem ersten und zweiten '
        'Mittelfußknochen. Streich von den Zehen nach oben, bis der Finger '
        'hängen bleibt.',
    tradition: 'Er soll Gestautes lösen, bei Ärger, Anspannung und '
        'Kopfdruck.',
    url: '$_y/lv3/',
  ),
  DruckPunkt(
    id: 'Ma44',
    name: 'Neiting',
    deutsch: 'Innerer Hof',
    ansicht: MeridianAnsicht.fuss,
    lage: 'Auf dem Fußrücken, kurz hinter der Hautfalte zwischen zweiter und '
        'dritter Zehe.',
    tradition: 'Er soll Hitze aus dem Magen nehmen und wird bei Zahnweh '
        'gedrückt.',
    url: '$_y/st44/',
  ),
  DruckPunkt(
    id: 'Ni1',
    name: 'Yongquan',
    deutsch: 'Sprudelnde Quelle',
    ansicht: MeridianAnsicht.sohle,
    lage: 'Auf der Fußsohle in der Mulde, die entsteht, wenn du die Zehen '
        'krümmst.',
    mass: 'Am Ende des vorderen Drittels der Sohle.',
    tradition: 'Er soll die Kraft vom Kopf nach unten holen. Viele drücken ihn '
        'vor dem Einschlafen.',
    url: '$_y/kd1/',
  ),
];

List<DruckPunkt> punkteAuf(MeridianAnsicht a) => [
      for (final p in druckPunkte)
        if (p.ansicht == a) p,
    ];

const druckAnleitung = <String>[
  'Setz dich bequem hin und atme ruhig.',
  'Such die Stelle mit den Fingern. Oft ist sie etwas empfindlicher als die '
      'Haut daneben.',
  'Drück mit dem Daumen fest, aber nie so, dass es wehtut.',
  'Mach kleine Kreise, zwei bis drei Minuten lang. Danach kommt die andere '
      'Seite.',
];

const druckVerbote = 'Drück nicht auf Wunden, Ausschlag, Schwellungen, '
    'Krampfadern oder frische Narben. In der Schwangerschaft lässt du die '
    'markierten Punkte weg. Drücken ersetzt keinen Arzt.';

const druckQuellen = <AktenQuelle>[
  AktenQuelle(
      'Memorial Sloan Kettering: Akupressur bei Schmerz (englisch)',
      'https://www.mskcc.org/cancer-care/patient-education/'
          'acupressure-pain-and-headaches'),
  AktenQuelle('Wikipedia: Maß Cun (englisch)',
      'https://en.wikipedia.org/wiki/Cun_(unit)'),
  AktenQuelle('Wikipedia: Liste der Akupunkturpunkte (englisch)',
      'https://en.wikipedia.org/wiki/List_of_acupuncture_points'),
];
