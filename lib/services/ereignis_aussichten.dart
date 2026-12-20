// "Ereignis-Vorhersage": what can really be calculated, and open questions
// people can tip on. Chances come from the earthquake catalogue of the USGS
// and the space weather forecast of NOAA; the questions name how they are
// decided. Nothing here is guessed.

import 'dart:math' as math;

import '../screens/materie/kaninchenbau/services/kb_result.dart';

/// Chance in percent of at least one event within [tage] days, when [anzahl]
/// of them were counted in [beobachtet] days. Assumes they come
/// independently of each other (Poisson).
double chanceInProzent({
  required int anzahl,
  required int beobachtet,
  required int tage,
}) {
  if (anzahl <= 0 || beobachtet <= 0 || tage <= 0) return 0;
  return (1 - math.exp(-anzahl / beobachtet * tage)) * 100;
}

/// "71 %", never a false certainty at the ends.
String prozentText(double wert) {
  if (wert < 1) return 'unter 1 %';
  if (wert > 99) return 'über 99 %';
  return '${wert.round()} %';
}

class BebenAussicht {
  const BebenAussicht({
    required this.was,
    required this.zeitraum,
    required this.anzahl,
    required this.prozent,
  });

  final String was;
  final String zeitraum;

  /// Quakes counted since [bebenSeit].
  final int anzahl;
  final double prozent;
}

class SonnenAussicht {
  const SonnenAussicht(this.datum, this.stark, this.sehrStark);

  final DateTime datum;

  /// Percent for flares of class M and X today, tomorrow, the day after.
  final List<int> stark;
  final List<int> sehrStark;
}

class SturmAussicht {
  const SturmAussicht(this.kp, this.wann);

  /// Highest forecast value on the scale from 0 to 9 and its time (UTC).
  final double kp;
  final DateTime wann;

  String get text {
    if (kp >= 7) {
      return 'Starker Sonnensturm erwartet. Polarlichter können dann auch in '
          'Deutschland zu sehen sein.';
    }
    if (kp >= 5) {
      return 'Leichter bis mäßiger Sonnensturm erwartet. Polarlichter sind '
          'vor allem im Norden Europas zu sehen.';
    }
    return 'Kein Sonnensturm erwartet. Das Magnetfeld bleibt ruhig.';
  }
}

/// First day of the counted quakes.
const bebenSeit = 1976;

class _BebenFrage {
  const _BebenFrage(this.was, this.zeitraum, this.tage, this.filter);
  final String was;
  final String zeitraum;
  final int tage;
  final String filter;
}

const _bebenFragen = [
  _BebenFrage('Stärke 7 oder mehr, weltweit', 'in den nächsten 30 Tagen', 30,
      'minmagnitude=7'),
  _BebenFrage('Stärke 8 oder mehr, weltweit', 'in den nächsten 12 Monaten', 365,
      'minmagnitude=8'),
  _BebenFrage(
      'Stärke 6 oder mehr, Europa und Mittelmeer',
      'in den nächsten 12 Monaten',
      365,
      'minmagnitude=6&minlatitude=34&maxlatitude=72&minlongitude=-12'
          '&maxlongitude=40'),
];

class EreignisAussichten {
  const EreignisAussichten();

  Future<List<BebenAussicht>> beben() async {
    final tage = DateTime.now().difference(DateTime(bebenSeit)).inDays;
    return Future.wait([
      for (final f in _bebenFragen)
        () async {
          final data = await kbGetJson(
              Uri.parse('https://earthquake.usgs.gov/fdsnws/event/1/count'
                  '?format=geojson&starttime=$bebenSeit-01-01&${f.filter}'));
          final anzahl = data is Map ? kbInt(data['count']) : null;
          if (anzahl == null) throw const KbSourceException('USGS');
          return BebenAussicht(
            was: f.was,
            zeitraum: f.zeitraum,
            anzahl: anzahl,
            prozent:
                chanceInProzent(anzahl: anzahl, beobachtet: tage, tage: f.tage),
          );
        }(),
    ]);
  }

  Future<SonnenAussicht> sonne() async {
    final wert = parseSonne(await kbGetJson(Uri.parse(
        'https://services.swpc.noaa.gov/json/solar_probabilities.json')));
    if (wert == null) throw const KbSourceException('NOAA');
    return wert;
  }

  Future<SturmAussicht> sturm() async {
    final wert = parseSturm(
        await kbGetJson(Uri.parse('https://services.swpc.noaa.gov/products/'
            'noaa-planetary-k-index-forecast.json')));
    if (wert == null) throw const KbSourceException('NOAA');
    return wert;
  }
}

/// Newest entry of NOAA's flare probabilities, null when there is none.
SonnenAussicht? parseSonne(Object? data) {
  if (data is! List) return null;
  SonnenAussicht? neueste;
  for (final e in data.whereType<Map>()) {
    final datum = DateTime.tryParse(kbText(e['date']));
    if (datum == null) continue;
    if (neueste != null && !datum.isAfter(neueste.datum)) continue;
    final m = [for (var i = 1; i <= 3; i++) kbInt(e['m_class_${i}_day'])];
    final x = [for (var i = 1; i <= 3; i++) kbInt(e['x_class_${i}_day'])];
    if (m.contains(null) || x.contains(null)) continue;
    neueste = SonnenAussicht(
        datum, m.whereType<int>().toList(), x.whereType<int>().toList());
  }
  return neueste;
}

/// Highest forecast K-index, measured values are left out.
SturmAussicht? parseSturm(Object? data) {
  if (data is! List) return null;
  SturmAussicht? hoechster;
  for (final e in data.whereType<Map>()) {
    if (e['observed'] != 'predicted') continue;
    final wann = DateTime.tryParse('${e['time_tag']}Z');
    final kp = double.tryParse(kbText(e['kp']));
    if (wann == null || kp == null) continue;
    if (hoechster == null || kp > hoechster.kp) {
      hoechster = SturmAussicht(kp, wann);
    }
  }
  return hoechster;
}

enum FragenThema {
  natur('Natur'),
  weltraum('Weltraum'),
  politik('Politik'),
  wissenschaft('Wissenschaft');

  const FragenThema(this.label);
  final String label;
}

/// A question with a clear end and a clear way to decide it.
class OffeneFrage {
  const OffeneFrage({
    required this.id,
    required this.titel,
    required this.thema,
    required this.ende,
    required this.messung,
    required this.bisher,
    required this.quelle,
    required this.url,
    required this.suche,
  });

  /// Key of votes and outcomes, never change it.
  final String id;
  final String titel;
  final FragenThema thema;

  /// Last day, "2027-12-31".
  final String ende;
  final String messung;
  final String bisher;
  final String quelle;
  final String url;

  /// Words for "Tiefer graben".
  final String suche;

  DateTime get letzterTag => DateTime.parse(ende);

  bool laeuft(DateTime jetzt) =>
      jetzt.isBefore(letzterTag.add(const Duration(days: 1)));
}

const offeneFragen = <OffeneFrage>[
  OffeneFrage(
    id: 'beben-staerke-8-2027',
    titel: 'Gibt es 2027 ein Erdbeben der Stärke 8 oder mehr?',
    thema: FragenThema.natur,
    ende: '2027-12-31',
    messung: 'Der Katalog der US-Erdbebenwarte nennt für 2027 mindestens ein '
        'Beben ab Stärke 8,0.',
    bisher: 'Von 2000 bis 2026 gab es 28 solche Beben. In manchen Jahren '
        'waren es mehrere, in anderen keines.',
    quelle: 'USGS',
    url: 'https://earthquake.usgs.gov/earthquakes/search/',
    suche: 'Erdbeben Stärke 8',
  ),
  OffeneFrage(
    id: 'sonnensturm-g5-2027',
    titel: 'Trifft 2027 ein extremer Sonnensturm die Erde?',
    thema: FragenThema.weltraum,
    ende: '2027-12-31',
    messung: 'Das Weltraumwetter-Zentrum der USA meldet die höchste Stufe G5.',
    bisher: 'Diese Stufe gab es zum Beispiel im Mai 2024. Polarlichter waren '
        'damals weit im Süden zu sehen.',
    quelle: 'NOAA',
    url: 'https://www.spaceweather.gov/noaa-scales-explanation',
    suche: 'Geomagnetischer Sturm',
  ),
  OffeneFrage(
    id: 'waermstes-jahr-2027',
    titel: 'Wird 2027 das wärmste Jahr seit Beginn der Messungen?',
    thema: FragenThema.natur,
    ende: '2027-12-31',
    messung: 'Der EU-Dienst Copernicus nennt für 2027 eine höhere weltweite '
        'Mitteltemperatur als für jedes Jahr davor.',
    bisher: 'Der Dienst veröffentlicht die Werte jeden Monat. Das Ergebnis '
        'für ein Jahr kommt im Januar danach.',
    quelle: 'Copernicus',
    url: 'https://climate.copernicus.eu/climate-bulletins',
    suche: 'Globale Mitteltemperatur',
  ),
  OffeneFrage(
    id: 'arktis-eis-rekord-2027',
    titel: 'Gibt es 2027 so wenig Eis in der Arktis wie nie zuvor?',
    thema: FragenThema.natur,
    ende: '2027-10-31',
    messung: 'Der Tiefststand im September liegt unter dem Rekord von 2012.',
    bisher: 'Der Rekord von 2012 liegt bei rund 3,4 Millionen '
        'Quadratkilometern. 2026 waren es am tiefsten Punkt 4,6 Millionen.',
    quelle: 'NSIDC',
    url: 'https://nsidc.org/sea-ice-today',
    suche: 'Arktisches Meereis',
  ),
  OffeneFrage(
    id: 'inflation-euroraum-dezember-2027',
    titel: 'Liegt die Inflation im Euroraum Ende 2027 über 2 Prozent?',
    thema: FragenThema.politik,
    ende: '2027-12-31',
    messung: 'Die Jahresrate, die Eurostat für Dezember 2027 nennt, ist höher '
        'als 2,0 Prozent.',
    bisher: 'Die Europäische Zentralbank strebt auf mittlere Sicht 2 Prozent '
        'an.',
    quelle: 'Eurostat',
    url: 'https://ec.europa.eu/eurostat/web/hicp',
    suche: 'Inflation Euroraum',
  ),
  OffeneFrage(
    id: 'uno-mitglieder-2028',
    titel: 'Hat die UNO Ende 2028 mehr als 193 Mitglieder?',
    thema: FragenThema.politik,
    ende: '2028-12-31',
    messung: 'Die Liste der Vereinten Nationen zählt mindestens 194 Staaten.',
    bisher: 'Zuletzt kam 2011 der Südsudan dazu. Seitdem sind es 193.',
    quelle: 'Vereinte Nationen',
    url: 'https://www.un.org/en/about-us/member-states',
    suche: 'Mitgliedstaaten der Vereinten Nationen',
  ),
  OffeneFrage(
    id: 'mondlandung-menschen-2028',
    titel: 'Landen bis Ende 2028 wieder Menschen auf dem Mond?',
    thema: FragenThema.weltraum,
    ende: '2028-12-31',
    messung: 'Mindestens ein Mensch betritt den Mond, egal aus welchem Land.',
    bisher: 'Zuletzt waren im Dezember 1972 Menschen dort.',
    quelle: 'NASA',
    url: 'https://www.nasa.gov/humans-in-space/artemis/',
    suche: 'Bemannte Mondlandung Artemis',
  ),
  OffeneFrage(
    id: 'millennium-problem-2028',
    titel: 'Wird bis Ende 2028 ein weiteres Millennium-Problem gelöst?',
    thema: FragenThema.wissenschaft,
    ende: '2028-12-31',
    messung: 'Das Clay-Institut führt eine weitere der sieben großen Fragen '
        'der Mathematik als gelöst.',
    bisher: 'Gelöst ist bisher nur eine, die Poincaré-Vermutung.',
    quelle: 'Clay Mathematics Institute',
    url: 'https://www.claymath.org/millennium-problems/',
    suche: 'Millennium-Probleme der Mathematik',
  ),
];

/// Topics of the earlier version. They were too vague to decide clearly, so
/// nobody can tip on them any more. Their votes and outcomes keep a name:
/// id -> title, period.
const frueheresThema = <String, (String, String)>{
  'wirtschaftskrise-2025': ('Globale Wirtschaftskrise 2025', 'Frühjahr 2025'),
  'euro-krise-2': ('Zweite Euro-Krise', '2025 bis 2026'),
  'brics-currency': ('Gemeinsame Währung der BRICS-Staaten', '2024 bis 2025'),
  'geo-eskalation': ('Eskalation in Europa', '2024 bis 2025'),
  'eu-fragmentierung': ('Zerfall der EU', '2025 bis 2027'),
  'ki-arbeitsmarkt': ('KI ersetzt 30 Prozent der Bürojobs', '2025 bis 2027'),
  'zensur-infrastruktur': ('Weltweite Zensur', '2024 bis 2026'),
};

/// Name for an id of votes and outcomes.
String fragenTitel(String id) =>
    offeneFragen.where((f) => f.id == id).firstOrNull?.titel ??
    frueheresThema[id]?.$1 ??
    id;

/// "Yes" and "no" for one question.
class TippStand {
  const TippStand(this.ja, this.nein);
  final int ja;
  final int nein;
  int get alle => ja + nein;

  double get anteilJa => alle == 0 ? 0 : ja / alle;
}

/// Adds up the votes. 1 is yes, anything below is no.
Map<String, TippStand> zaehleTipps(Iterable<Map<String, dynamic>> zeilen) {
  final stand = <String, TippStand>{};
  for (final z in zeilen) {
    final id = kbText(z['prediction_id']);
    if (id.isEmpty) continue;
    final ja = (kbInt(z['vote']) ?? 0) > 0;
    final alt = stand[id] ?? const TippStand(0, 0);
    stand[id] = TippStand(alt.ja + (ja ? 1 : 0), alt.nein + (ja ? 0 : 1));
  }
  return stand;
}
