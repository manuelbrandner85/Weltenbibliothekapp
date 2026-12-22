// "Dein Überblick", the whole picture: every system that can be computed
// from the birth data or that the user has answered himself, side by side,
// and how often each theme comes up. Only real values are counted: a sign
// that is not sure without the birth time gets no theme.

import '../data/archetypes_12.dart';
import '../data/energie/ayurveda_fragen.dart';
import '../data/weltzeichen_texte.dart';
import '../models/energie_profile.dart';
import 'chinesischer_kalender.dart';
import 'feng_shui.dart';
import 'human_design_service.dart';
import 'maya_kalender.dart';
import 'natal_astrology_service.dart';
import 'selbst_ergebnisse.dart';
import 'spirit_calculations/numerology_engine.dart';
import 'spirit_muster.dart';
import 'spirit_self.dart';
import 'timezone_helper.dart';
import 'vedisch.dart';

/// One value of one system and the theme its tradition links to it.
class GesamtQuelle {
  const GesamtQuelle({
    required this.system,
    required this.label,
    required this.wert,
    required this.thema,
    required this.warum,
    this.werkzeug,
  });

  /// "Numerologie", "Maya", "Feng Shui" …
  final String system;

  /// "Lebenszahl", "Dein Tag" …
  final String label;
  final String wert;

  /// Empty when the value has no single theme (e.g. not sure).
  final String thema;

  /// One plain sentence: why this theme.
  final String warum;

  /// Title of the Spirit tool that shows it.
  final String? werkzeug;
}

/// A theme and every place it comes from.
class GesamtThema {
  const GesamtThema(this.thema, this.quellen);
  final String thema;
  final List<GesamtQuelle> quellen;
  int get anzahl => quellen.length;
}

/// What the whole picture is made from. [profil] is the profile for
/// calculations (EnergieProfile.forCalculation), null without birth date.
class GesamtEingaben {
  const GesamtEingaben({
    required this.jetzt,
    this.profil,
    this.chakra,
    this.archetyp,
    this.enneagramm,
    this.ayurveda,
    this.aura,
  });

  final DateTime jetzt;
  final EnergieProfile? profil;
  final ChakraScan? chakra;
  final ArchetypeResult? archetyp;
  final EnneagrammErgebnis? enneagramm;
  final DoshaErgebnis? ayurveda;
  final AuraErgebnis? aura;
}

/// "einmal", "zweimal" … "zwölfmal", then "13-mal".
String malWort(int n) {
  const words = [
    'keinmal',
    'einmal',
    'zweimal',
    'dreimal',
    'viermal',
    'fünfmal',
    'sechsmal',
    'siebenmal',
    'achtmal',
    'neunmal',
    'zehnmal',
    'elfmal',
    'zwölfmal',
  ];
  return n >= 0 && n < words.length ? words[n] : '$n-mal';
}

/// Time of birth from the profile: hour and minute, or null.
(int, int)? _zeit(EnergieProfile p) {
  if (p.birthTimeUnknown) return null;
  final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(p.birthTime ?? '');
  if (m == null) return null;
  return (int.parse(m.group(1)!), int.parse(m.group(2)!));
}

List<GesamtQuelle> _ausGeburt(EnergieProfile p, DateTime jetzt) {
  final out = <GesamtQuelle>[];
  final zeit = _zeit(p);
  final b = p.birthDate;
  // Clock at the birth place, held as UTC like GeburtDaten.local.
  final local =
      DateTime.utc(b.year, b.month, b.day, zeit?.$1 ?? 12, zeit?.$2 ?? 0);
  final utc = TimezoneHelper.birthMomentUtc(
    local: local,
    latitude: p.birthLatitude,
    longitude: p.birthLongitude,
    storedOffsetHours: p.timezoneOffsetHours,
  );

  // Numerology.
  final life = NumerologyEngine.calculateLifePath(b);
  final lifeTheme = zahlThemen[life] ?? '';
  out.add(GesamtQuelle(
    system: 'Numerologie',
    label: 'Lebenszahl',
    wert: '$life',
    thema: lifeTheme,
    warum: lifeTheme.isEmpty
        ? 'Für diese Zahl kennt die Zahlenlehre kein festes Thema.'
        : 'In der Zahlenlehre steht die $life für $lifeTheme.',
    werkzeug: 'Numerologie',
  ));

  // Western astrology: sun, moon and, with time and place, the ascendant.
  for (final (planet, label) in const [('sun', 'Sonne'), ('moon', 'Mond')]) {
    final signs = birthSigns(p, planet);
    final sure = signs.length == 1;
    out.add(GesamtQuelle(
      system: 'Geburtshoroskop',
      label: label,
      wert: signs.join(' oder '),
      thema: sure ? zeichenThemen[signs.first] ?? '' : '',
      warum: sure
          ? '${signs.first} gehört in der Astrologie zum Thema '
              '${zeichenThemen[signs.first]}.'
          : 'Ohne genaue Geburtszeit ist das Zeichen nicht sicher. Darum '
              'zählt es hier nicht mit.',
      werkzeug: 'Geburtshoroskop 360°',
    ));
  }
  if (zeit != null && p.birthLatitude != null && p.birthLongitude != null) {
    final asc = NatalAstrology.compute(
      birthDateUtc: utc,
      latitude: p.birthLatitude,
      longitude: p.birthLongitude,
    ).ascendant;
    if (asc != null) {
      final sign = kZodiacSigns[asc.sign];
      out.add(GesamtQuelle(
        system: 'Geburtshoroskop',
        label: 'Aszendent',
        wert: sign,
        thema: zeichenThemen[sign] ?? '',
        warum: '$sign gehört in der Astrologie zum Thema '
            '${zeichenThemen[sign]}.',
        werkzeug: 'Geburtshoroskop 360°',
      ));
    }
  }

  // China: the element of the day, the "day master".
  final tag = tagessaeule(local);
  out.add(GesamtQuelle(
    system: 'Ba Zi',
    label: 'Tagesmeister',
    wert: '${tag.element} (${tag.yang ? 'Yang' : 'Yin'})',
    thema: elementThemen[tag.element] ?? '',
    warum: elementTexte[tag.element] ?? '',
    werkzeug: 'Chinesisches Horoskop',
  ));

  // Maya: the sign of the birthday.
  final maya = mayaTag(local);
  out.add(GesamtQuelle(
    system: 'Maya',
    label: 'Dein Tag',
    wert: maya.name,
    thema: mayaThemen[maya.zeichen],
    warum: mayaTexte[maya.zeichen].sinn,
    werkzeug: 'Maya und Baumkreis',
  ));

  // Feng Shui: the year star, only when it is sure.
  final stern = neunSterne(utc, zeitBekannt: zeit != null);
  out.add(GesamtQuelle(
    system: 'Feng Shui',
    label: 'Dein Stern',
    wert: '${stern.jahr}, ${sternNamen[stern.jahr - 1]}',
    thema: stern.unsicher ? '' : sternThemen[stern.jahr - 1],
    warum: stern.unsicher
        ? 'Dein Geburtstag liegt auf einem Wechsel. Darum zählt der Stern '
            'hier nicht mit.'
        : sternTexte[stern.jahr - 1].sinn,
    werkzeug: 'Feng Shui',
  ));

  // India and Human Design need the birth time.
  if (zeit != null) {
    for (final phase in lebensphasen(utc)) {
      if (!phase.enthaelt(jetzt.toUtc())) continue;
      out.add(GesamtQuelle(
        system: 'Vedisch',
        label: 'Lebensphase jetzt',
        wert: 'Zeit von ${phase.name}',
        thema: planetThemen[phase.name] ?? '',
        warum: phasenTexte[phase.name]?.sinn ?? '',
        werkzeug: 'Vedisches Horoskop',
      ));
    }
    final hd = HumanDesign.compute(birthDateUtc: utc);
    final typ = kHdTypeLabels[hd.type] ?? hd.type;
    out.add(GesamtQuelle(
      system: 'Human Design',
      label: 'Typ',
      wert: typ,
      thema: hdTypThemen[hd.type] ?? '',
      warum: 'Dein Typ ergibt sich aus den gefärbten Zentren deiner Karte.',
      werkzeug: 'Human Design',
    ));
  }
  return out;
}

List<GesamtQuelle> _ausAntworten(GesamtEingaben e) {
  final out = <GesamtQuelle>[];
  final enne = e.enneagramm;
  if (enne != null) {
    final sure = enne.gleichauf.length == 1;
    out.add(GesamtQuelle(
      system: 'Enneagramm',
      label: 'Dein Typ',
      wert: enne.name,
      thema: sure ? enneagrammThemen[enne.typ] ?? '' : '',
      warum: sure
          ? 'Aus deinen Antworten: Typ ${enne.typ}, ${enne.text.name}.'
          : 'Mehrere Typen liegen bei dir gleichauf. Darum zählt hier keiner '
              'allein.',
      werkzeug: 'Enneagramm',
    ));
  }
  final arch = e.archetyp;
  if (arch != null) {
    final sure = arch.tied.length == 1;
    out.add(GesamtQuelle(
      system: 'Archetyp',
      label: 'Aus deinem Quiz',
      wert: arch.name,
      thema: sure ? archetypThemen[arch.index] : '',
      warum: sure
          ? archetypes12[arch.index].subtitle
          : 'Mehrere Archetypen liegen gleichauf. Darum zählt hier keiner '
              'allein.',
      werkzeug: 'Archetypen',
    ));
  }
  final scan = e.chakra;
  if (scan != null && scan.scores.length == 7) {
    final top = scan.scores[scan.strongest]!;
    final sure = scan.scores.values.where((v) => v == top).length == 1;
    final help = ChakraHelp(scan.strongest);
    out.add(GesamtQuelle(
      system: 'Chakren',
      label: 'Am stärksten',
      wert: help.name,
      thema: sure ? namensThema(help.name) : '',
      warum: sure
          ? 'In deinem letzten Scan am stärksten. Dort geht es um '
              '${help.theme}.'
          : 'Mehrere Chakren sind bei dir gleich stark. Darum zählt hier '
              'keines allein.',
      werkzeug: 'Chakren',
    ));
  }
  final ayur = e.ayurveda;
  if (ayur != null && ayur.summe > 0) {
    final single = ayur.art == TypArt.einzel;
    out.add(GesamtQuelle(
      system: 'Ayurveda',
      label: 'Dein Typ',
      wert: ayur.titel,
      thema: single ? doshaThemen[ayur.folge.first.label] ?? '' : '',
      warum: single
          ? '${ayur.folge.first.label} heißt: ${ayur.folge.first.worte}.'
          : 'Du bist ein Mischtyp. Darum zählt hier keine Kraft allein.',
      werkzeug: 'Ayurveda-Typ',
    ));
  }
  final aura = e.aura;
  if (aura != null) {
    final sure = aura.farben.length == 1;
    final farbe = aura.farben.first;
    final i = auraThemen.keys.toList().indexOf(farbe);
    out.add(GesamtQuelle(
      system: 'Aura',
      label: 'Deine Farbe',
      wert: aura.farben.join(' und '),
      thema: sure ? auraThemen[farbe] ?? '' : '',
      warum: !sure
          ? 'Mehrere Farben sind gleich stark. Darum zählt hier keine allein.'
          : i < 0
              ? ''
              : 'Die Farbe gehört zum ${ChakraHelp(i + 1).name}. Dort geht es '
                  'um ${ChakraHelp(i + 1).theme}.',
      werkzeug: 'Aura-Quiz',
    ));
  }
  return out;
}

/// Every value that is known, birth data first, then the answers.
List<GesamtQuelle> gesamtQuellen(GesamtEingaben e) => [
      if (e.profil case final p?) ..._ausGeburt(p, e.jetzt),
      ..._ausAntworten(e),
    ];

/// Themes that come up, the most frequent first; the same count keeps the
/// order in which they first appear.
List<GesamtThema> themenZaehlen(List<GesamtQuelle> quellen) {
  final byTheme = <String, List<GesamtQuelle>>{};
  for (final q in quellen) {
    if (q.thema.isEmpty) continue;
    byTheme.putIfAbsent(q.thema, () => []).add(q);
  }
  final out = [for (final e in byTheme.entries) GesamtThema(e.key, e.value)];
  final order = byTheme.keys.toList();
  out.sort((a, b) {
    final c = b.anzahl.compareTo(a.anzahl);
    return c != 0
        ? c
        : order.indexOf(a.thema).compareTo(order.indexOf(b.thema));
  });
  return out;
}

/// "Dieses Thema taucht bei dir fünfmal auf: …".
String themaSatz(GesamtThema t) =>
    '${t.thema} taucht bei dir ${malWort(t.anzahl)} auf: ${[
      for (final q in t.quellen) '${q.system} (${q.label} ${q.wert})',
    ].join(', ')}.';
