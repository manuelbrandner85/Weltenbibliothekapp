// Sternenhimmel heute – kuratierte, geprüfte Daten.
//
// Planeten-Steckbriefe: NASA Planetary Fact Sheet
//   https://nssdc.gsfc.nasa.gov/planetary/factsheet/ (abgerufen 12.12.2026).
// Sternschnuppen: IMO Meteor Shower Calendar (International Meteor
//   Organization), typische Maxima und ZHR-Werte.
// Finsternisse: NASA Eclipse Web Site (Fred Espenak, NASA/GSFC)
//   https://eclipse.gsfc.nasa.gov/SEdecade/SEdecade2021.html
//   https://eclipse.gsfc.nasa.gov/LEdecade/LEdecade2021.html
//   and the tables SEdecade2031 and LEdecade2031
//   (abgerufen 12.12.2026). Zeiten dort in Dynamischer Zeit (TD);
//   TD − UTC ≈ 69 s, hier als UTC gespeichert (auf die Minute gerundet).

/// Steckbrief eines Himmelskörpers.
class PlanetProfile {
  const PlanetProfile({
    required this.name,
    required this.diameter,
    required this.distance,
    required this.dayLength,
    required this.orbit,
    required this.moons,
    required this.mythology,
    this.weekday,
  });

  final String name;
  final String diameter;
  final String distance;
  final String dayLength;
  final String orbit;
  final String moons;
  final String mythology;
  final String? weekday;
}

const String kFactSheetSource = 'NASA Planetary Fact Sheet';
const String kFactSheetUrl = 'https://nssdc.gsfc.nasa.gov/planetary/factsheet/';

/// Schlüssel = deutscher Name wie im Server-Vertrag (/api/planet/sky).
const Map<String, PlanetProfile> kPlanetProfiles = {
  'Merkur': PlanetProfile(
    name: 'Merkur',
    diameter: '4.879 km',
    distance: '57,9 Mio. km',
    dayLength: 'rund 176 Erdtage von Sonnenaufgang zu Sonnenaufgang '
        '(eine Drehung um sich selbst: 58,6 Tage)',
    orbit: '88 Tage',
    moons: 'keine',
    mythology: 'Benannt nach Mercurius, dem römischen Götterboten und Gott '
        'der Händler; bei den Griechen Hermes. Er ist der schnellste Planet '
        'am Himmel – passend zum flinken Boten.',
    weekday: 'Mittwoch heißt auf Französisch „mercredi“ (Tag des Merkur). '
        'Das englische „Wednesday“ ist der Tag Wodans, den die Germanen mit '
        'Merkur gleichsetzten.',
  ),
  'Venus': PlanetProfile(
    name: 'Venus',
    diameter: '12.104 km',
    distance: '108,2 Mio. km',
    dayLength: 'rund 117 Erdtage von Sonnenaufgang zu Sonnenaufgang; sie '
        'dreht sich rückwärts (eine Drehung: 243 Tage)',
    orbit: '224,7 Tage',
    moons: 'keine',
    mythology: 'Benannt nach Venus, der römischen Göttin der Liebe und '
        'Schönheit; bei den Griechen Aphrodite. Als hellster Planet ist sie '
        'Morgen- und Abendstern.',
    weekday: 'Freitag ist der Tag der germanischen Göttin Frija (Frigg), '
        'die mit Venus gleichgesetzt wurde – vergleiche französisch '
        '„vendredi“.',
  ),
  'Mars': PlanetProfile(
    name: 'Mars',
    diameter: '6.792 km',
    distance: '228,0 Mio. km',
    dayLength: '24,7 Stunden (24 h 40 min)',
    orbit: '687 Tage',
    moons: '2 (Phobos und Deimos)',
    mythology: 'Benannt nach Mars, dem römischen Kriegsgott; bei den '
        'Griechen Ares. Die rötliche Farbe erinnerte an Blut und Kampf. '
        'Seine Monde heißen „Furcht“ und „Schrecken“.',
    weekday: 'Dienstag geht auf den germanischen Gott Tiu (Tyr) zurück, '
        'der mit Mars gleichgesetzt wurde – englisch „Tuesday“, '
        'französisch „mardi“.',
  ),
  'Jupiter': PlanetProfile(
    name: 'Jupiter',
    diameter: '142.984 km',
    distance: '778,5 Mio. km',
    dayLength: '9,9 Stunden (kürzester Tag aller Planeten)',
    orbit: '11,9 Jahre (4.331 Tage)',
    moons: '95 bestätigte (Stand NASA-Faktenblatt)',
    mythology: 'Benannt nach Iuppiter, dem obersten römischen Gott des '
        'Himmels und Donners; bei den Griechen Zeus. Der größte Planet trägt '
        'den Namen des Göttervaters.',
    weekday: 'Donnerstag ist der Tag Donars (Thor), des germanischen '
        'Donnergottes, der mit Jupiter gleichgesetzt wurde – französisch '
        '„jeudi“.',
  ),
  'Saturn': PlanetProfile(
    name: 'Saturn',
    diameter: '120.536 km',
    distance: '1.432 Mio. km',
    dayLength: '10,7 Stunden',
    orbit: '29,4 Jahre (10.747 Tage)',
    moons: '274 bestätigte (Stand NASA-Faktenblatt, 2025)',
    mythology: 'Benannt nach Saturnus, dem römischen Gott der Aussaat und '
        'der Zeit; bei den Griechen Kronos, Vater des Zeus. Der langsamste '
        'der freiäugig sichtbaren Planeten.',
    weekday: 'Das englische „Saturday“ ist nach Saturn benannt. Der deutsche '
        '„Samstag“ stammt dagegen vom Sabbat.',
  ),
  'Uranus': PlanetProfile(
    name: 'Uranus',
    diameter: '51.118 km',
    distance: '2.867 Mio. km',
    dayLength: '17,2 Stunden (rückläufige Drehung, Achse fast liegend)',
    orbit: '84 Jahre (30.589 Tage)',
    moons: '28 bestätigte (Stand NASA-Faktenblatt)',
    mythology: 'Benannt nach Uranos, dem griechischen Gott des Himmels – '
        'als einziger Planet mit griechischem statt römischem Namen. '
        '1781 von Wilhelm Herschel mit dem Fernrohr entdeckt.',
  ),
  'Neptun': PlanetProfile(
    name: 'Neptun',
    diameter: '49.528 km',
    distance: '4.515 Mio. km',
    dayLength: '16,1 Stunden',
    orbit: 'rund 164 Jahre (59.800 Tage)',
    moons: '16 bestätigte (Stand NASA-Faktenblatt)',
    mythology: 'Benannt nach Neptunus, dem römischen Gott des Meeres; bei '
        'den Griechen Poseidon. 1846 von Johann Gottfried Galle in Berlin '
        'gefunden, nach Berechnungen von Urbain Le Verrier.',
  ),
  'Mond': PlanetProfile(
    name: 'Mond',
    diameter: '3.475 km',
    distance: '384.400 km von der Erde (mit ihr 149,6 Mio. km von der Sonne)',
    dayLength: '29,5 Erdtage von Vollmond zu Vollmond – so lange dauert '
        'auch ein Tag auf dem Mond',
    orbit: '27,3 Tage um die Erde',
    moons: 'keine',
    mythology: 'Bei den Griechen die Göttin Selene, bei den Römern Luna. '
        'Bei den Germanen war der Mond männlich: Mani, Bruder der '
        'Sonnengöttin Sol.',
    weekday: 'Montag ist der Tag des Mondes – englisch „Monday“, '
        'französisch „lundi“.',
  ),
};

/// Jährlicher Sternschnuppenstrom.
class MeteorShower {
  const MeteorShower({
    required this.name,
    required this.peakMonth,
    required this.peakDay,
    required this.peakLabel,
    required this.zhr,
    required this.parent,
  });

  final String name;
  final int peakMonth;
  final int peakDay;

  /// Typischer Maximumstermin (je nach Jahr ±1 Tag).
  final String peakLabel;

  /// Zenitale Stundenrate unter idealen Bedingungen.
  final int zhr;

  /// Ursprungskörper.
  final String parent;
}

const String kMeteorSource = 'IMO Meteor Shower Calendar';
const String kMeteorUrl = 'https://www.imo.net/resources/calendar/';

const List<MeteorShower> kMeteorShowers = [
  MeteorShower(
      name: 'Quadrantiden',
      peakMonth: 1,
      peakDay: 3,
      peakLabel: '3./4. Januar',
      zhr: 80,
      parent: 'Asteroid 2003 EH1 (vermutlich erloschener Komet)'),
  MeteorShower(
      name: 'Lyriden',
      peakMonth: 4,
      peakDay: 22,
      peakLabel: '22. April',
      zhr: 18,
      parent: 'Komet C/1861 G1 (Thatcher)'),
  MeteorShower(
      name: 'Eta-Aquariiden',
      peakMonth: 5,
      peakDay: 6,
      peakLabel: '5./6. Mai',
      zhr: 50,
      parent: 'Komet 1P/Halley'),
  MeteorShower(
      name: 'Perseiden',
      peakMonth: 8,
      peakDay: 12,
      peakLabel: '12./13. August',
      zhr: 100,
      parent: 'Komet 109P/Swift-Tuttle'),
  MeteorShower(
      name: 'Orioniden',
      peakMonth: 10,
      peakDay: 21,
      peakLabel: '21. Oktober',
      zhr: 20,
      parent: 'Komet 1P/Halley'),
  MeteorShower(
      name: 'Leoniden',
      peakMonth: 11,
      peakDay: 17,
      peakLabel: '17./18. November',
      zhr: 15,
      parent: 'Komet 55P/Tempel-Tuttle'),
  MeteorShower(
      name: 'Geminiden',
      peakMonth: 12,
      peakDay: 14,
      peakLabel: '13./14. Dezember',
      zhr: 150,
      parent: 'Asteroid (3200) Phaethon'),
  MeteorShower(
      name: 'Ursiden',
      peakMonth: 12,
      peakDay: 22,
      peakLabel: '22. Dezember',
      zhr: 10,
      parent: 'Komet 8P/Tuttle'),
];

/// Art einer Finsternis.
enum EclipseKind { solar, lunar }

class Eclipse {
  const Eclipse({
    required this.kind,
    required this.maximumUtc,
    required this.type,
    required this.visibility,
    this.centralPath,
    this.europe = false,
  });

  final EclipseKind kind;

  /// Größte Finsternis (UTC, aus TD umgerechnet, auf die Minute).
  final DateTime maximumUtc;

  /// Deutsch: Total, Ringförmig, Hybrid, Partiell, Halbschatten.
  final String type;

  /// Sichtbarkeitsgebiet laut NASA (übersetzt).
  final String visibility;

  /// Zentralzone (total/ringförmig) laut NASA, falls vorhanden.
  final String? centralPath;

  /// Europa (ganz oder teilweise) liegt im Sichtbarkeitsgebiet laut NASA.
  final bool europe;

  /// Map of NASA below pages_extra/.
  String get karte {
    String z(int n) => '$n'.padLeft(2, '0');
    final d = maximumUtc;
    return 'ursprung/himmel/karten/${kind == EclipseKind.solar ? 's' : 'm'}_'
        '${d.year}${z(d.month)}${z(d.day)}.webp';
  }
}

const String kEclipseSource = 'NASA Eclipse Web Site (F. Espenak, NASA/GSFC)';
const String kEclipseUrl = 'https://eclipse.gsfc.nasa.gov/eclipse.html';

final List<Eclipse> kEclipses = [
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2027, 2, 6, 16, 0),
      type: 'Ringförmig',
      visibility: 'Südamerika, Antarktis, West- und Südafrika',
      centralPath: 'Chile, Argentinien, Atlantik'),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2027, 2, 20, 23, 13),
      type: 'Halbschatten',
      visibility: 'Amerika, Europa, Afrika, Asien',
      europe: true),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2027, 7, 18, 16, 3),
      type: 'Halbschatten',
      visibility: 'Ostafrika, Asien, Australien, Pazifik'),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2027, 8, 2, 10, 7),
      type: 'Total',
      visibility: 'Afrika, Europa, Naher Osten, West- und Südasien',
      centralPath: 'Marokko, Spanien, Algerien, Libyen, Ägypten, '
          'Saudi-Arabien, Jemen, Somalia',
      europe: true),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2027, 8, 17, 7, 14),
      type: 'Halbschatten',
      visibility: 'Pazifik, Amerika'),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2028, 1, 12, 4, 13),
      type: 'Partiell',
      visibility: 'Amerika, Europa, Afrika',
      europe: true),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2028, 1, 26, 15, 8),
      type: 'Ringförmig',
      visibility: 'östliches Nordamerika, Mittel- und Südamerika, '
          'Westeuropa, Nordwestafrika',
      centralPath: 'Ecuador, Peru, Brasilien, Suriname, Spanien, Portugal',
      europe: true),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2028, 7, 6, 18, 20),
      type: 'Partiell',
      visibility: 'Europa, Afrika, Asien, Australien',
      europe: true),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2028, 7, 22, 2, 56),
      type: 'Total',
      visibility: 'Südostasien, Indonesien, Australien, Neuseeland',
      centralPath: 'Australien, Neuseeland'),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2028, 12, 31, 16, 52),
      type: 'Total',
      visibility: 'Europa, Afrika, Asien, Australien, Pazifik',
      europe: true),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2029, 1, 14, 17, 13),
      type: 'Partiell',
      visibility: 'Nordamerika, Mittelamerika'),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2029, 6, 12, 4, 5),
      type: 'Partiell',
      visibility: 'Arktis, Skandinavien, Alaska, Nordasien, Nordkanada',
      europe: true),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2029, 6, 26, 3, 22),
      type: 'Total',
      visibility: 'Amerika, Europa, Afrika, Naher Osten',
      europe: true),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2029, 7, 11, 15, 36),
      type: 'Partiell',
      visibility: 'Südchile, Südargentinien'),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2029, 12, 5, 15, 3),
      type: 'Partiell',
      visibility: 'Südargentinien, Südchile, Antarktis'),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2029, 12, 20, 22, 42),
      type: 'Total',
      visibility: 'Amerika, Europa, Afrika, Asien',
      europe: true),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2030, 6, 1, 6, 28),
      type: 'Ringförmig',
      visibility: 'Europa, Nordafrika, Naher Osten, Asien, Arktis, Alaska',
      centralPath:
          'Algerien, Tunesien, Griechenland, Türkei, Russland, Nordchina, '
          'Japan',
      europe: true),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2030, 6, 15, 18, 33),
      type: 'Partiell',
      visibility: 'Europa, Afrika, Asien, Australien',
      europe: true),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2030, 11, 25, 6, 50),
      type: 'Total',
      visibility: 'südliches Afrika, südlicher Indischer Ozean, Indonesien, '
          'Australien, Antarktis',
      centralPath: 'Botswana, Südafrika, Australien'),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2030, 12, 9, 22, 27),
      type: 'Halbschatten',
      visibility: 'Amerika, Europa, Afrika, Asien',
      europe: true),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2031, 5, 7, 3, 50),
      type: 'Halbschatten',
      visibility: 'Amerika, Europa, Afrika',
      europe: true),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2031, 5, 21, 7, 14),
      type: 'Ringförmig',
      visibility: 'Afrika, Südasien, Indonesien, Australien',
      centralPath:
          'Angola, Kongo, Sambia, Tansania, Südindien, Malaysia, Indonesien'),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2031, 6, 5, 11, 44),
      type: 'Halbschatten',
      visibility: 'Indonesien, Australien, Pazifik'),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2031, 10, 30, 7, 45),
      type: 'Halbschatten',
      visibility: 'Amerika'),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2031, 11, 14, 21, 6),
      type: 'Hybrid',
      visibility:
          'Pazifik, Süden der USA, Mittelamerika, nordwestliches Südamerika',
      centralPath: 'Pazifik, Panama'),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2032, 4, 25, 15, 13),
      type: 'Total',
      visibility: 'Ostafrika, Asien, Australien, Pazifik'),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2032, 5, 9, 13, 25),
      type: 'Ringförmig',
      visibility: 'südliches Südamerika, südliches Afrika',
      centralPath: 'Südatlantik'),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2032, 10, 18, 19, 2),
      type: 'Total',
      visibility: 'Afrika, Europa, Asien, Australien',
      europe: true),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2032, 11, 3, 5, 33),
      type: 'Partiell',
      visibility: 'Asien'),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2033, 3, 30, 18, 1),
      type: 'Total',
      visibility: 'Nordamerika',
      centralPath: 'Osten Russlands, Alaska'),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2033, 4, 14, 19, 12),
      type: 'Total',
      visibility: 'Europa, Afrika, Asien, Australien',
      europe: true),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2033, 9, 23, 13, 53),
      type: 'Partiell',
      visibility: 'südliches Südamerika, Antarktis'),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2033, 10, 8, 10, 55),
      type: 'Total',
      visibility: 'Asien, Australien, Pazifik, Amerika'),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2034, 3, 20, 10, 17),
      type: 'Total',
      visibility: 'Afrika, Europa, Westasien',
      centralPath:
          'Nigeria, Kamerun, Tschad, Sudan, Ägypten, Saudi-Arabien, Iran, '
          'Afghanistan, Pakistan, Indien, China',
      europe: true),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2034, 4, 3, 19, 5),
      type: 'Halbschatten',
      visibility: 'Europa, Afrika, Asien, Australien',
      europe: true),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2034, 9, 12, 16, 18),
      type: 'Ringförmig',
      visibility: 'Mittelamerika, Südamerika',
      centralPath: 'Chile, Bolivien, Argentinien, Paraguay, Brasilien'),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2034, 9, 28, 2, 46),
      type: 'Partiell',
      visibility: 'Amerika, Europa, Afrika',
      europe: true),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2035, 2, 22, 9, 5),
      type: 'Halbschatten',
      visibility: 'Ostasien, Pazifik, Amerika'),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2035, 3, 9, 23, 4),
      type: 'Ringförmig',
      visibility: 'Australien, Neuseeland, Südpazifik, Mexiko, Antarktis',
      centralPath: 'Neuseeland, Pazifik'),
  Eclipse(
      kind: EclipseKind.lunar,
      maximumUtc: DateTime.utc(2035, 8, 19, 1, 11),
      type: 'Partiell',
      visibility: 'Amerika, Europa, Afrika, Naher Osten',
      europe: true),
  Eclipse(
      kind: EclipseKind.solar,
      maximumUtc: DateTime.utc(2035, 9, 2, 1, 55),
      type: 'Total',
      visibility: 'Ostasien, Pazifik',
      centralPath: 'China, Korea, Japan, Pazifik'),
];
