// Planetary hours of a whole day, and good days for a plan.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/guter_tag.dart';
import '../../services/spirit_erinnerungen.dart';
import '../../services/tag_himmel.dart';
import '../../widgets/energie/geburt_seite.dart';
import '../../widgets/energie/rechenweg_box.dart';
import '../../widgets/restriction_gate.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_world_home.dart';

const _ohneOrt = 'Dein Handy teilt gerade keinen Standort. Darum rechnen wir '
    'mit der Mitte Deutschlands. Je weiter weg du bist, desto mehr weichen '
    'die Zeiten ab.';

const _wofuer = {
  'Sonne': 'Zeigen, was du kannst',
  'Mond': 'Fühlen, Zuhause, Ruhe',
  'Mars': 'Anpacken und Sport',
  'Merkur': 'Schreiben, reden, lernen',
  'Jupiter': 'Planen und Großes wagen',
  'Venus': 'Liebe, Schönes, Freunde',
  'Saturn': 'Ordnen und dranbleiben',
};

const _schritt = {
  'Sonne': 'Sag heute einem Menschen, worauf du stolz bist.',
  'Mond': 'Mach dir heute einen Tee und setz dich ans Fenster.',
  'Mars': 'Bring heute deinen Körper zehn Minuten in Schwung.',
  'Merkur': 'Schreib heute die Nachricht, die schon länger wartet.',
  'Jupiter': 'Schreib heute einen großen Wunsch auf.',
  'Venus': 'Mach heute jemandem eine ehrliche Freude.',
  'Saturn': 'Räum heute eine kleine Sache ganz fertig auf.',
};

String _spanne(Planetenstunde s) =>
    '${uhrzeit(s.start)} bis ${uhrzeit(s.ende)}';

// ── Planetary hours ──────────────────────────────────────────────────────

class PlanetenstundenScreen extends StatefulWidget {
  const PlanetenstundenScreen({super.key, this.jetzt, this.lat, this.lng});

  /// Fixed values for pictures and tests.
  final DateTime? jetzt;
  final double? lat;
  final double? lng;

  @override
  State<PlanetenstundenScreen> createState() => _PlanetenstundenScreenState();
}

class _PlanetenstundenScreenState extends State<PlanetenstundenScreen> {
  late double? _lat = widget.lat;
  late double? _lng = widget.lng;
  bool _gesucht = false;
  Timer? _takt;

  @override
  void initState() {
    super.initState();
    if (widget.jetzt != null) {
      _gesucht = true;
      return;
    }
    _takt = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
    _ort();
  }

  Future<void> _ort() async {
    final o = await handyOrt();
    if (!mounted) return;
    setState(() {
      _lat = o?.lat ?? _lat;
      _lng = o?.lng ?? _lng;
      _gesucht = true;
    });
  }

  @override
  void dispose() {
    _takt?.cancel();
    super.dispose();
  }

  Widget _liste(String titel, Iterable<Planetenstunde> stunden,
          Planetenstunde? jetzt) =>
      ZeichenKarte(
        titel: titel,
        wert: _spanneVon(stunden),
        children: [
          Column(children: [
            for (final s in stunden)
              ZeichenZeile(
                _spanne(s),
                '${s.planet}${s == jetzt ? ', jetzt' : ''}'
                '\n${_wofuer[s.planet]}',
                stark: s == jetzt,
              ),
          ]),
        ],
      );

  String _spanneVon(Iterable<Planetenstunde> s) =>
      '${uhrzeit(s.first.start)} bis ${uhrzeit(s.last.ende)} Uhr';

  List<Widget> _ergebnis() {
    final now = (widget.jetzt ?? DateTime.now()).toLocal();
    final lat = _lat ?? ersatzLat;
    final lng = _lng ?? ersatzLng;
    var stunden = planetenstundenAm(now, lat, lng);
    if (stunden.isNotEmpty && now.isBefore(stunden.first.start)) {
      // Before sunrise the night of yesterday still runs.
      stunden = planetenstundenAm(
          DateTime(now.year, now.month, now.day - 1), lat, lng);
    }
    if (stunden.isEmpty) {
      return const [
        OffenHinweis(
            'An deinem Ort geht die Sonne heute nicht auf oder nicht unter. '
            'Dann gibt es keine Planetenstunden.'),
      ];
    }
    Planetenstunde? jetzt;
    for (final s in stunden) {
      if (!now.isBefore(s.start) && now.isBefore(s.ende)) jetzt = s;
    }
    final herrscher = stunden.first.tagesHerrscher;
    final laenge = stunden.first.ende.difference(stunden.first.start).inMinutes;
    final planet = jetzt?.planet ?? herrscher;
    final tag = wochentage[(jetzt?.nacht ?? false) && now.hour < 12
        ? (now.weekday + 5) % 7
        : now.weekday - 1];
    return [
      if (jetzt != null)
        ZeichenKarte(
          titel: 'Gerade läuft',
          wert: 'Die Stunde ${herrscherGenitiv[planet]}',
          children: [
            Text('Von ${_spanne(jetzt)} Uhr. Gut für: ${_wofuer[planet]}.',
                style: geburtText),
            Text('Der ganze $tag gehört ${herrscherDativ[herrscher]}.',
                style: geburtText),
          ],
        ),
      _liste('Am Tag', stunden.take(12), jetzt),
      _liste('In der Nacht', stunden.skip(12), jetzt),
      SpiritForYou(
        meaning: 'Nach alter Vorstellung passt jetzt gut: ${_wofuer[planet]}. '
            'Nimm es als kleine Anregung. Dein Tag darf auch anders laufen.',
        today: _schritt[planet]!,
        question: 'Wozu hast du gerade wirklich Lust?',
        source: 'Planetenstunden',
      ),
      const SizedBox(height: 6),
      RechenwegBox(
        tool: 'Planetenstunden',
        ueberlieferung: 'planetenstunden',
        accent: geburtAkzent,
        schritte: [
          RechenSchritt('Eine Stunde am Tag', '$laenge Minuten',
              merken: false,
              rechnung: 'Wir teilen die Zeit von Sonnenaufgang bis '
                  'Sonnenuntergang durch zwölf. Nachts rechnen wir genauso. '
                  'Darum sind die Stunden im Sommer am Tag länger.'),
          RechenSchritt('Erste Stunde', stunden.first.planet,
              merken: false,
              rechnung: 'Sie gehört dem Planeten des Wochentags. Danach geht '
                  'es immer in der Reihe Saturn, Jupiter, Mars, Sonne, Venus, '
                  'Merkur, Mond weiter.'),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Planetenstunden',
          children: [
            const WerkzeugFoto('Planetenstunden'),
            const SizedBox(height: 14),
            const Text(
                'Früher gehörte jede Stunde einem der sieben Wandelsterne. '
                'Hier siehst du, welcher gerade dran ist und wann der nächste '
                'kommt.',
                style: geburtText),
            const SizedBox(height: 14),
            if (_gesucht && _lat == null)
              const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: OffenHinweis(_ohneOrt),
              ),
            ..._ergebnis(),
          ],
        ),
      );
}

// ── Good day ─────────────────────────────────────────────────────────────

class GuterTagScreen extends StatefulWidget {
  const GuterTagScreen({super.key, this.jetzt, this.lat, this.lng});

  /// Fixed values for pictures and tests.
  final DateTime? jetzt;
  final double? lat;
  final double? lng;

  @override
  State<GuterTagScreen> createState() => _GuterTagScreenState();
}

class _GuterTagScreenState extends State<GuterTagScreen> {
  late final DateTime _jetzt = widget.jetzt ?? DateTime.now();
  late double? _lat = widget.lat;
  late double? _lng = widget.lng;
  bool _gesucht = false;
  Vorhaben _wahl = vorhaben.first;
  late List<GuterTag> _tage = guteTage(_wahl, _jetzt);

  @override
  void initState() {
    super.initState();
    if (widget.jetzt != null) {
      _gesucht = true;
    } else {
      _ort();
    }
  }

  Future<void> _ort() async {
    final o = await handyOrt();
    if (!mounted) return;
    setState(() {
      _lat = o?.lat ?? _lat;
      _lng = o?.lng ?? _lng;
      _gesucht = true;
    });
  }

  String _wann(DateTime d) {
    final heute = DateTime.utc(_jetzt.year, _jetzt.month, _jetzt.day);
    final weit = DateTime.utc(d.year, d.month, d.day).difference(heute).inDays;
    final name = '${wochentage[d.weekday - 1]}, ${d.day}. '
        '${monatsnamen[d.month - 1]}';
    if (weit == 0) return 'Heute, $name';
    if (weit == 1) return 'Morgen, $name';
    return name;
  }

  /// Reminder on the morning of the best day, at 8 o'clock.
  Future<void> _erinnern(GuterTag t) async {
    final messenger = ScaffoldMessenger.of(context);
    final wann = DateTime(t.tag.year, t.tag.month, t.tag.day, 8);
    try {
      await SpiritErinnerungen.planen(
        id: 'guter_tag_${vorhaben.indexOf(_wahl)}',
        titel: 'Guter Tag: ${_wahl.name}',
        text: 'Heute passt es nach alten Regeln gut für „${_wahl.name}“. '
            '${_wahl.heute}',
        wann: wann,
      );
      messenger.showSnackBar(SnackBar(
          content: Text('Wir erinnern dich am ${t.tag.day}. '
              '${monatsnamen[t.tag.month - 1]} um 8 Uhr.')));
    } on SpiritErinnerungFehler catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.meldung)));
    }
  }

  String _guete(int punkte) => punkte >= 7
      ? 'Passt sehr gut'
      : punkte >= 5
          ? 'Passt gut'
          : 'Passt etwas';

  /// First suitable hour of daylight that is not over yet.
  Planetenstunde? _stunde(DateTime tag) {
    final hours = planetenstundenAm(tag, _lat ?? ersatzLat, _lng ?? ersatzLng);
    for (final s in hours.take(12)) {
      if (_wahl.planeten.contains(s.planet) && s.ende.isAfter(_jetzt)) return s;
    }
    return null;
  }

  Widget _karte(GuterTag t) {
    final s = _stunde(t.tag);
    return ZeichenKarte(
      titel: _guete(t.punkte),
      wert: _wann(t.tag),
      children: [
        for (final g in t.gruende) Text(g, style: geburtText),
        if (s != null)
          Text('Schöne Stunde dafür: ${_spanne(s)} Uhr (${s.planet}).',
              style: geburtText),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final bester = _tage.first;
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Guter Tag',
      children: [
        const WerkzeugFoto('Guter Tag'),
        const SizedBox(height: 14),
        const Text(
            'Was hast du vor? Wir schauen die nächsten 30 Tage durch und '
            'zeigen dir die drei, die nach alten Regeln am besten passen.',
            style: geburtText),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 4, children: [
          for (final v in vorhaben)
            ChoiceChip(
              label: Text(v.name),
              selected: v == _wahl,
              onSelected: (_) => setState(() {
                _wahl = v;
                _tage = guteTage(v, _jetzt);
              }),
            ),
        ]),
        const SizedBox(height: 16),
        for (final t in _tage) _karte(t),
        if (DateTime(bester.tag.year, bester.tag.month, bester.tag.day, 8)
            .isAfter(_jetzt))
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                  foregroundColor: geburtAkzent,
                  minimumSize: const Size(0, 48)),
              onPressed: () => _erinnern(bester),
              icon: const Icon(Icons.notifications_active, size: 20),
              label: Text('Erinnere mich am ${bester.tag.day}. '
                  '${monatsnamen[bester.tag.month - 1]} um 8 Uhr'),
            ),
          ),
        const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: OffenHinweis(
              'Das ist ein alter Brauch und kein Beweis. Arzttermine, Fristen '
              'und alles Dringende verschiebst du bitte nie deswegen.'),
        ),
        if (_gesucht && _lat == null)
          const Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: OffenHinweis(_ohneOrt),
          ),
        SpiritForYou(
          meaning: 'Für „${_wahl.name}“ passt am besten: ${_wann(bester.tag)}. '
              'Geht es da nicht, ist jeder andere Tag auch in Ordnung.',
          today: _wahl.heute,
          question: 'Was brauchst du noch, damit es gut wird?',
          source: 'Guter Tag',
        ),
        const SizedBox(height: 6),
        RechenwegBox(
          tool: 'Guter Tag',
          ueberlieferung: 'guter_tag',
          accent: geburtAkzent,
          schritte: [
            RechenSchritt('Bester Tag', _wann(bester.tag),
                merken: false,
                rechnung: 'Für jeden Tag zählen wir: passende Mondphase 3 '
                    'Punkte, passendes Mondzeichen 2, passender Wochentag 2. '
                    'Dieser Tag hat ${bester.punkte} von 7. Die Gewichte haben '
                    'wir selbst festgelegt, denn alte Bücher sind sich nicht '
                    'einig.'),
          ],
        ),
      ],
    );
  }
}
