// Stages of the hidden area. Each stage opens at a points total (counted by
// the server, see PointsService) and brings its own content; a stage that
// is reached plays its reveal once. World secrets open with the points of
// one world.
import 'package:shared_preferences/shared_preferences.dart';

class GeheimnisStufe {
  const GeheimnisStufe({
    required this.id,
    required this.name,
    required this.ab,
    required this.bild,
    required this.kurz,
    required this.enthuellung,
  });

  final String id;
  final String name;

  /// Points total from which the stage is open.
  final int ab;

  /// Photo of the stage (made locally, see tools note in the commit).
  final String bild;

  /// What the stage holds, in one line.
  final String kurz;

  /// Text of the reveal.
  final String enthuellung;
}

const geheimnisStufen = <GeheimnisStufe>[
  GeheimnisStufe(
    id: 'fluestern',
    name: 'Die flüsternde Bibliothek',
    ab: 500,
    bild: 'assets/images/geheim/fluestern.jpg',
    kurz:
        'Wahre Kurzgeschichten, das Symbol des Tages und deine Zahlen von heute.',
    enthuellung: 'Zwischen den Regalen flüstert es. Kurze wahre Geschichten '
        'und jeden Tag ein Symbol aus dem Lexikon warten auf dich.',
  ),
  GeheimnisStufe(
    id: 'portal',
    name: 'Das geheime Portal',
    ab: 1500,
    bild: 'assets/images/geheim/portal.jpg',
    kurz: 'Zeitkapsel, Tagebuch der Zufälle, Welt-Quiz und Portal-Spiel.',
    enthuellung: 'Das steinerne Tor hat sich geöffnet. Dahinter liegen deine '
        'Zeitkapsel, dein Tagebuch der Zufälle und das Welt-Quiz.',
  ),
  GeheimnisStufe(
    id: 'karte',
    name: 'Die geheime Karte',
    ab: 3000,
    bild: 'assets/images/geheim/karte.jpg',
    kurz: '24 rätselhafte Orte mit Originalfotos und ein Rätselpfad.',
    enthuellung: 'Eine alte Karte liegt vor dir. Folge dem Rätselpfad von Ort '
        'zu Ort, und jeder Ort zeigt dir, was man heute über ihn weiß.',
  ),
  GeheimnisStufe(
    id: 'archiv',
    name: 'Das verborgene Archiv',
    ab: 6000,
    bild: 'assets/images/geheim/archiv.jpg',
    kurz: 'Seltene gemeinfreie Originalschriften zum Durchblättern.',
    enthuellung:
        'Im Archiv liegen Originale aus vier Jahrhunderten: Weltkarten '
        'von 1121, alchemistische Bildbücher und Kirchers Hieroglyphen.',
  ),
  GeheimnisStufe(
    id: 'hueter',
    name: 'Hüter der Weltenbibliothek',
    ab: 10000,
    bild: 'assets/images/geheim/hueter.jpg',
    kurz: 'Goldenes Hüter-Abzeichen in der Bestenliste und im Profil.',
    enthuellung: 'Du trägst jetzt den goldenen Schlüssel. Alle sehen in der '
        'Bestenliste, dass du ein Hüter der Weltenbibliothek bist.',
  ),
  GeheimnisStufe(
    id: 'sterne',
    name: 'Die Sternenkammer',
    ab: 20000,
    bild: 'assets/images/geheim/sterne.jpg',
    kurz: 'Deine Erfolge als eigener Sternenhimmel.',
    enthuellung: 'Unter der offenen Kuppel leuchtet dein eigener Himmel: jeder '
        'Erfolg, den du errungen hast, ist ein Stern darin.',
  ),
];

/// Points in one world that open its secret.
const weltGeheimnisPunkte = 1000;

/// Points total from which the guardian badge shows (stage "hueter").
int get hueterPunkte => geheimnisStufen.firstWhere((s) => s.id == 'hueter').ab;

/// True if [total] has reached the stage.
bool stufeOffen(GeheimnisStufe s, int total) => total >= s.ab;

/// The next stage not yet reached, or null when all are open.
GeheimnisStufe? naechsteStufe(int total) {
  for (final s in geheimnisStufen) {
    if (total < s.ab) return s;
  }
  return null;
}

/// Progress from the last reached stage to the next one, 0 to 1.
double fortschrittZurNaechsten(int total) {
  final next = naechsteStufe(total);
  if (next == null) return 1;
  final i = geheimnisStufen.indexOf(next);
  final from = i == 0 ? 0 : geheimnisStufen[i - 1].ab;
  return ((total - from) / (next.ab - from)).clamp(0.0, 1.0);
}

const _kGezeigt = 'geheimnis_enthuellt_';
const _kAlt = 'easter_egg_auto_unlocked';

/// The highest reached stage whose reveal has not played yet, or null.
/// Stages below it count as shown too, so one big jump plays one reveal.
Future<GeheimnisStufe?> naechsteEnthuellung(int total) async {
  final prefs = await SharedPreferences.getInstance();
  // The first version had one reveal at 1500 points.
  if (prefs.getBool(_kAlt) ?? false) {
    await prefs.setBool('${_kGezeigt}fluestern', true);
    await prefs.setBool('${_kGezeigt}portal', true);
    await prefs.remove(_kAlt);
  }
  GeheimnisStufe? due;
  for (final s in geheimnisStufen) {
    if (total >= s.ab && !(prefs.getBool('$_kGezeigt${s.id}') ?? false)) {
      due = s;
    }
  }
  if (due == null) return null;
  for (final s in geheimnisStufen) {
    if (s.ab <= due.ab) await prefs.setBool('$_kGezeigt${s.id}', true);
  }
  return due;
}
