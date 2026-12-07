// "Ihr zwei": what the numbers, horoscopes and waves of two people say.

import 'dart:math' as math;

import '../models/energie_profile.dart';
import 'natal_astrology_service.dart';
import 'spirit_calculations/numerology_engine.dart';
import 'spirit_people.dart';
import 'timezone_helper.dart';

/// Biorhythm wave from -1 to 1. Calendar days in UTC, so that daylight saving
/// time never costs a day.
double biorhythmWave(DateTime birth, int period, DateTime day) {
  final days = DateTime.utc(day.year, day.month, day.day)
      .difference(DateTime.utc(birth.year, birth.month, birth.day))
      .inDays;
  return math.sin(2 * math.pi * (days % period) / period);
}

String biorhythmWord(double wave) => wave.abs() < 0.2
    ? 'im Wechsel'
    : wave > 0
        ? 'stark'
        : 'ruhig';

/// The user as one of two people, or null without a birth date.
SpiritPerson? spiritMe(EnergieProfile? profile) {
  final p = profile?.forCalculation;
  if (p == null) return null;
  final time = p.birthTimeUnknown ? null : p.birthTime?.split(':');
  final hour = time == null ? null : int.tryParse(time[0]);
  final minute = time == null || time.length < 2 ? null : int.tryParse(time[1]);
  return SpiritPerson(
    id: 'me',
    firstName: p.firstName,
    lastName: p.lastName,
    birthDate: p.birthDate,
    hour: minute == null ? null : hour,
    minute: minute,
    place: p.birthPlace,
    latitude: p.birthLatitude,
    longitude: p.birthLongitude,
  );
}

/// Chart of one person. The Moon moves about 13 degrees a day, so it is left
/// out when the birth time is unknown.
NatalChartResult pairChart(SpiritPerson p, {double? storedOffsetHours}) {
  final b = p.birthDate;
  final known = p.hour != null;
  final chart = NatalAstrology.compute(
    birthDateUtc: TimezoneHelper.birthMomentUtc(
      local: DateTime(b.year, b.month, b.day, p.hour ?? 12, p.minute ?? 0),
      latitude: p.latitude,
      longitude: p.longitude,
      storedOffsetHours: storedOffsetHours,
    ),
    latitude: known ? p.latitude : null,
    longitude: known ? p.longitude : null,
  );
  if (known) return chart;
  return NatalChartResult(
    planets: {...chart.planets}..remove('moon'),
    ascendant: null,
    mc: null,
    computation: chart.computation,
  );
}

const pairPlanetNames = {
  'sun': 'Sonne',
  'moon': 'Mond',
  'mercury': 'Merkur',
  'venus': 'Venus',
  'mars': 'Mars',
  'jupiter': 'Jupiter',
  'saturn': 'Saturn',
  'uranus': 'Uranus',
  'neptune': 'Neptun',
  'pluto': 'Pluto',
};

const _themes = {
  'sun': 'Selbstbild und Ziele',
  'moon': 'Gefühle und Geborgenheit',
  'mercury': 'Denken und Reden',
  'venus': 'Zuneigung und Geschmack',
  'mars': 'Tatkraft und Ärger',
  'jupiter': 'Zuversicht und Pläne',
  'saturn': 'Pflicht und Verlässlichkeit',
  'uranus': 'Freiheit und Überraschungen',
  'neptune': 'Träume und Vorstellungen',
  'pluto': 'Macht und tiefen Wandel',
};

/// Sun, Moon, Venus and Mars in this order: what is easy, what to talk about.
const _personal = {
  'sun-sun': (
    'Ihr versteht ohne viele Worte, worauf der andere stolz ist.',
    'Wann fühlt sich jeder von euch vom anderen wirklich gesehen?',
  ),
  'sun-moon': (
    'Ihr könnt beieinander auftanken. Einer gibt Richtung, einer Wärme.',
    'Was braucht ihr nach einem schweren Tag: Rat, Nähe oder Ruhe?',
  ),
  'sun-venus': (
    'Ihr mögt euch so, wie ihr seid, und sagt gern etwas Nettes.',
    'Woran merkt ihr, dass ihr dem anderen wichtig seid?',
  ),
  'sun-mars': (
    'Zusammen kommt ihr schnell in Gang und traut euch mehr zu.',
    'Wer entscheidet bei euch, und ist das für beide in Ordnung?',
  ),
  'moon-moon': (
    'Eure Stimmungen passen gut zusammen. Schweigen ist bei euch angenehm.',
    'Was tut euch gut, wenn ihr beide gleichzeitig empfindlich seid?',
  ),
  'moon-venus': (
    'Trösten und Verwöhnen fällt euch miteinander leicht.',
    'Wie viel Nähe ist für euch gerade richtig?',
  ),
  'moon-mars': (
    'Einer spürt, was los ist, und einer packt es an.',
    'Welcher Tonfall verletzt euch, auch wenn er nicht so gemeint ist?',
  ),
  'venus-venus': (
    'Ihr habt an ähnlichen Dingen Freude. Schöne Zeit braucht wenig Planung.',
    'Wofür gebt ihr gern Zeit und Geld aus, und wo seht ihr das anders?',
  ),
  'venus-mars': (
    'Zwischen euch ist Schwung. Ihr steckt euch mit Lust auf Neues an.',
    'Was wünscht ihr euch voneinander, sagt es aber nicht?',
  ),
  'mars-mars': (
    'Ihr habt ein ähnliches Tempo und arbeitet gut Seite an Seite.',
    'Wie könnt ihr streiten, ohne dass einer gewinnen muss?',
  ),
};

class PairAspect {
  const PairAspect(this.planetA, this.planetB, this.aspect, this.orb);

  final String planetA;
  final String planetB;

  /// "Konjunktion", "Sextil", "Quadrat", "Trigon" or "Opposition".
  final String aspect;
  final double orb;

  (String, String)? get _texts =>
      _personal['$planetA-$planetB'] ?? _personal['$planetB-$planetA'];

  /// Only Sun, Moon, Venus and Mars.
  bool get personal => _texts != null;

  /// Two strong forces in the same place rub, all other conjunctions help.
  bool get easy => switch (aspect) {
        'Sextil' || 'Trigon' => true,
        'Konjunktion' => !((planetA == 'mars' || planetB == 'mars') &&
            planetA != 'venus' &&
            planetB != 'venus'),
        _ => false,
      };

  /// A sentence if it is easy, otherwise a question for both.
  String get text {
    final t = _texts;
    if (t != null) return easy ? t.$1 : t.$2;
    final about = planetA == planetB
        ? _themes[planetA]
        : '${_themes[planetA]} sowie ${_themes[planetB]}';
    return easy
        ? 'Hier geht es um $about. Darin unterstützt ihr euch leicht.'
        : 'Hier geht es um $about. Was braucht jeder von euch dabei vom '
            'anderen?';
  }
}

const _slow = {'uranus', 'neptune', 'pluto'};

/// Aspects between two charts, the closest first. Two slow planets only show
/// the birth years, so they are left out.
List<PairAspect> pairAspects(NatalChartResult a, NatalChartResult b) {
  final hits = NatalAstrology.calculateSynastry(chartA: a, chartB: b)['aspects']
      as List<Map<String, dynamic>>;
  return [
    for (final h in hits)
      if (!_slow.contains(h['planetA']) || !_slow.contains(h['planetB']))
        PairAspect(
          h['planetA'] as String,
          h['planetB'] as String,
          h['aspect'] as String,
          h['orb'] as double,
        ),
  ]..sort((x, y) => x.orb.compareTo(y.orb));
}

/// The three closest aspects of Sun, Moon, Venus and Mars.
List<PairAspect> closestPairAspects(NatalChartResult a, NatalChartResult b) =>
    pairAspects(a, b).where((x) => x.personal).take(3).toList();

/// What is easy for two numbers, and the question for both. Master numbers
/// count as their base number. Null if a name gave no number.
(String, String)? pairNumberTexts(int a, int b) {
  final x = NumerologyEngine.reduceMaster(a);
  final y = NumerologyEngine.reduceMaster(b);
  return _numbers[x <= y ? '$x-$y' : '$y-$x'];
}

const _numbers = {
  '1-1': (
    'Ihr fangt beide gern an und wartet nicht lange.',
    'In welchen Dingen darf jeder von euch allein bestimmen?',
  ),
  '1-2': (
    'Einer gibt den Anstoß, der andere achtet darauf, dass alle mitkommen.',
    'Wessen Wünsche kommen bei euch öfter zu kurz?',
  ),
  '1-3': (
    'Ihr bringt euch gegenseitig auf Ideen und traut euch, sie zu zeigen.',
    'Hört ihr euch zu, oder wartet jeder auf seinen Einsatz?',
  ),
  '1-4': (
    'Mut und Plan ergänzen sich. Zusammen wird aus einer Idee etwas Fertiges.',
    'Wie viel Planung braucht ihr, bevor es losgehen darf?',
  ),
  '1-5': (
    'Ihr seid schnell dabei, wenn es etwas Neues zu erleben gibt.',
    'Was soll bei euch bleiben, auch wenn sich alles andere ändert?',
  ),
  '1-6': (
    'Einer zieht los, der andere sorgt für ein gutes Nachhausekommen.',
    'Wie viel Zeit gehört euch beiden und wie viel den eigenen Zielen?',
  ),
  '1-7': (
    'Handeln und Nachdenken treffen sich. Das führt zu guten Entscheidungen.',
    'Woran erkennt ihr, ob der andere Ruhe braucht oder sich zurückzieht?',
  ),
  '1-8': (
    'Ihr wollt beide etwas erreichen und versteht den Ehrgeiz des anderen.',
    'Wo arbeitet ihr gerade gegeneinander, obwohl ihr dasselbe wollt?',
  ),
  '1-9': (
    'Eigener Antrieb und der Blick für andere ergeben ein starkes Paar.',
    'Wofür wollt ihr euch gemeinsam einsetzen?',
  ),
  '2-2': (
    'Ihr nehmt Rücksicht und merkt schnell, wie es dem anderen geht.',
    'Was habt ihr aus Rücksicht schon lange nicht gesagt?',
  ),
  '2-3': (
    'Einer erzählt, einer hört zu. So wird es bei euch selten langweilig.',
    'Wann braucht ihr ein ernstes Gespräch statt eines Scherzes?',
  ),
  '2-4': (
    'Auf euch ist Verlass. Absprachen halten bei euch lange.',
    'Welche Gewohnheit tut nur noch einem von euch gut?',
  ),
  '2-5': (
    'Nähe und frischer Wind: Ihr zeigt euch, was dem anderen fehlt.',
    'Wie viel Sicherheit und wie viel Freiheit braucht jeder von euch?',
  ),
  '2-6': (
    'Füreinander sorgen fällt euch leicht.',
    'Wer sorgt bei euch für den, der immer sorgt?',
  ),
  '2-7': (
    'Bei euch sind leise Töne erlaubt. Gespräche gehen schnell in die Tiefe.',
    'Wie sagt ihr einander, dass ihr Nähe oder Zeit allein braucht?',
  ),
  '2-8': (
    'Feingefühl und Tatkraft ergänzen sich gut.',
    'Wird bei euch gesehen, was im Hintergrund getan wird?',
  ),
  '2-9': (
    'Ihr habt beide ein offenes Herz für andere Menschen.',
    'Was bleibt für euch zwei übrig, wenn alle anderen versorgt sind?',
  ),
  '3-3': (
    'Ihr lacht viel und habt ständig neue Einfälle.',
    'Welche Idee wollt ihr wirklich zu Ende bringen?',
  ),
  '3-4': (
    'Einfall und Ordnung: Einer macht es bunt, einer macht es haltbar.',
    'Was darf bei euch spontan sein, und was muss feststehen?',
  ),
  '3-5': (
    'Mit euch wird ein normaler Tag schnell zum Ausflug.',
    'Worüber redet ihr nicht, weil es die gute Stimmung stören könnte?',
  ),
  '3-6': (
    'Bei euch fühlen sich Gäste wohl. Wärme und Humor gehören zusammen.',
    'Wie sagt ihr Kritik so, dass sie beim anderen gut ankommt?',
  ),
  '3-7': (
    'Leichtigkeit trifft Tiefe. Ihr zeigt euch neue Seiten der Welt.',
    'Wie viel Trubel und wie viel Stille passt in eure gemeinsame Zeit?',
  ),
  '3-8': (
    'Ideen und Durchsetzungskraft: Zusammen könnt ihr andere überzeugen.',
    'Wann ist bei euch Feierabend, und wann darf einfach gespielt werden?',
  ),
  '3-9': (
    'Ihr begeistert euch für Menschen, Geschichten und schöne Dinge.',
    'Welcher Traum von euch braucht jetzt einen ersten echten Schritt?',
  ),
  '4-4': (
    'Ihr haltet Wort und baut Dinge, die lange halten.',
    'Was würdet ihr gern einmal ganz anders machen als sonst?',
  ),
  '4-5': (
    'Halt und Bewegung: Einer erdet, einer lüftet durch.',
    'Welche eine Sache soll fest bleiben, und wo ist Platz für Neues?',
  ),
  '4-6': (
    'Zuhause, Familie und Alltag sind bei euch in guten Händen.',
    'Ist die Arbeit bei euch so verteilt, dass es sich für beide fair anfühlt?',
  ),
  '4-7': (
    'Ihr arbeitet beide gründlich und müsst nicht ständig reden.',
    'Was wisst ihr gerade nicht voneinander, weil keiner fragt?',
  ),
  '4-8': (
    'Wenn ihr euch etwas vornehmt, wird es fertig.',
    'Was macht ihr zusammen, das keinen Zweck haben muss?',
  ),
  '4-9': (
    'Der eine sieht das Ganze, der andere den nächsten Schritt.',
    'Was ist euch wichtiger: dass es klappt oder dass es sich richtig anfühlt?',
  ),
  '5-5': (
    'Ihr lasst euch Luft und habt gemeinsam viel zu erzählen.',
    'Was verbindet euch, wenn gerade nichts Neues passiert?',
  ),
  '5-6': (
    'Fernweh und Heimatgefühl: Ihr könnt beides voneinander lernen.',
    'Wann ist Alleinsein für euch Freiheit, und wann fühlt es sich wie '
        'Weggehen an?',
  ),
  '5-7': (
    'Ihr lasst einander in Ruhe und seid trotzdem neugierig aufeinander.',
    'Wie oft wollt ihr euch wirklich Zeit füreinander nehmen?',
  ),
  '5-8': (
    'Ihr habt beide Energie und nutzt gute Gelegenheiten.',
    'Wie viel Risiko bei Geld und Plänen ist für beide in Ordnung?',
  ),
  '5-9': (
    'Ihr seid offen für fremde Menschen, Orte und Gedanken.',
    'Wo ist euer gemeinsamer Ruhepunkt?',
  ),
  '6-6': (
    'Ihr kümmert euch gern und seid füreinander da.',
    'Wobei helft ihr, obwohl niemand darum gebeten hat?',
  ),
  '6-7': (
    'Wärme und Ruhe: Bei euch darf einer reden und einer nachdenken.',
    'Wie zeigt jeder von euch Zuneigung, und kommt sie beim anderen an?',
  ),
  '6-8': (
    'Fürsorge und Tatkraft tragen zusammen viel.',
    'Was hat bei euch Vorrang, wenn Arbeit und Zuhause gleichzeitig rufen?',
  ),
  '6-9': (
    'Ihr habt beide ein großes Herz und verzeiht leicht.',
    'Wo dürft ihr beide öfter Nein sagen?',
  ),
  '7-7': (
    'Ihr versteht, dass der andere Zeit für sich braucht.',
    'Wer macht den ersten Schritt, wenn ihr beide schweigt?',
  ),
  '7-8': (
    'Einer denkt weit nach innen, einer handelt draußen. Das ergänzt sich.',
    'Was bedeutet Erfolg für jeden von euch?',
  ),
  '7-9': (
    'Über die großen Fragen könnt ihr stundenlang reden.',
    'Welche kleine Alltagssache bleibt bei euch immer liegen?',
  ),
  '8-8': (
    'Ihr nehmt euch ernst und traut euch Großes zu.',
    'Wer führt bei welchem Thema?',
  ),
  '8-9': (
    'Durchsetzungskraft und Mitgefühl: So erreicht ihr etwas Gutes.',
    'Wofür soll euer Geld und eure Kraft da sein?',
  ),
  '9-9': (
    'Ihr habt ähnliche Werte und helft gern.',
    'Was dürft ihr gemeinsam loslassen?',
  ),
};

enum PairDay { talk, act, rest, mixed }

/// What a day suits. Two lows mean rest, not harmony.
PairDay pairDay(DateTime a, DateTime b, DateTime day) {
  double low(int p) =>
      math.min(biorhythmWave(a, p, day), biorhythmWave(b, p, day));
  double high(int p) =>
      math.max(biorhythmWave(a, p, day), biorhythmWave(b, p, day));
  final scores = {
    PairDay.act: low(23),
    PairDay.talk: (low(28) + low(33)) / 2,
    PairDay.rest: -(high(23) + high(28)) / 2,
  };
  final best = scores.entries.reduce((x, y) => y.value > x.value ? y : x);
  return best.value > 0.1 ? best.key : PairDay.mixed;
}

/// Line of the week, meaning today, step for today, question.
const pairDayTexts = {
  PairDay.talk: (
    'Gut zum Reden',
    'Heute sind Gefühl und Kopf bei euch beiden wach. Ein guter Tag '
        'für ein Gespräch, das ihr vor euch herschiebt.',
    'Schreib diesem Menschen: „Hast du heute zehn Minuten? Ich möchte dich '
        'etwas fragen.“',
    'Was möchtest du diesem Menschen schon länger sagen?',
  ),
  PairDay.act: (
    'Gut, um etwas zu unternehmen',
    'Heute habt ihr beide Kraft. Zusammen etwas tun bringt euch mehr als '
        'lange Gespräche.',
    'Schlag eine kleine Sache für heute vor: spazieren, kochen oder etwas '
        'reparieren.',
    'Was habt ihr früher gern zusammen gemacht?',
  ),
  PairDay.rest: (
    'Lieber ruhig angehen',
    'Heute seid ihr beide eher müde. Wenn es knirscht, liegt es vielleicht '
        'nur daran.',
    'Lass Strittiges heute liegen und sag stattdessen etwas Freundliches.',
    'Was entspannt euch, wenn ihr beide wenig Kraft habt?',
  ),
  PairDay.mixed: (
    'Gemischt: Fragt, wer mehr Kraft hat',
    'Heute zeigen eure Wellen keine gemeinsame Richtung. Das ist normal und '
        'kein schlechtes Zeichen.',
    'Frag diesen Menschen: „Was kann ich dir heute abnehmen?“',
    'Wobei wünschst du dir selbst gerade Hilfe von diesem Menschen?',
  ),
};
