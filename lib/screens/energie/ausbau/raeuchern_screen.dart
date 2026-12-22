// Incense: mixing helper, a guided ritual with a safety check, resins, woods
// and herbs, and the history.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_modell.dart' show AktenQuelle;
import '../../../data/energie/raeuchern_bilder.dart';
import '../../../data/energie/raeuchern_daten.dart';
import '../../../services/energie/raeuchern_ablage.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../utils/wb_toast.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/spirit/aufklapp_text.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_tabs.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import '../jahreslauf/jahreslauf_teile.dart';
import '../jahreslauf/raunaechte_screen.dart';
import 'raeuchern_ritual_screen.dart';
import 'raeuchern_stoff_screen.dart';
import 'reiki_sitzung_screen.dart';

String _datum(DateTime d) => '${d.day}.${d.month}.${d.year}';

String _teile(int n) => n == 1 ? '1 Teil' : '$n Teile';

/// Long text: two sentences on top, the rest opens on a tap.
Widget _abschnitt(String titel, String text, List<AktenQuelle> quellen) {
  final t = text.trim();
  var kurz = t;
  var lang = '';
  var n = 0;
  for (final m in RegExp(r'[.!?]\s+').allMatches(t)) {
    n++;
    if (n == 2 || m.end > 220) {
      kurz = t.substring(0, m.start + 1);
      lang = t.substring(m.end);
      break;
    }
  }
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      WissenTitel(titel),
      AufklappText(kurz: kurz, lang: lang),
      if (quellen.isNotEmpty) const SizedBox(height: 6),
      for (final q in quellen) QuelleLink(q.name, q.url),
    ],
  );
}

class RaeuchernScreen extends StatefulWidget {
  const RaeuchernScreen({super.key, this.reiter = 0});

  /// Opened tab, for previews.
  final int reiter;

  @override
  State<RaeuchernScreen> createState() => _RaeuchernScreenState();
}

class _RaeuchernScreenState extends State<RaeuchernScreen> {
  late int _reiter = widget.reiter;
  Absicht _absicht = Absicht.klaeren;
  bool _kohle = false;
  RaeucherArt _art = RaeucherArt.harz;
  Set<String> _vorrat = {};
  List<GemerkteMischung> _gemerkt = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final vorrat = await RaeuchernAblage.vorrat();
    final gemerkt = await RaeuchernAblage.mischungen();
    if (!mounted) return;
    setState(() {
      _vorrat = vorrat;
      _gemerkt = gemerkt;
    });
  }

  Future<void> _merke(List<MischungsTeil> teile) async {
    final ok = await RaeuchernAblage.merke(
        GemerkteMischung(DateTime.now(), _absicht, teile));
    if (!mounted) return;
    if (ok) {
      WBToast.success(context, 'Mischung gemerkt.');
    } else {
      WBToast.error(context, 'Die Mischung konnte nicht gespeichert werden.');
    }
    await _lade();
  }

  Future<void> _loesche(GemerkteMischung m) async {
    final ok = await RaeuchernAblage.loesche(m);
    if (!mounted) return;
    if (!ok) WBToast.error(context, 'Das hat nicht geklappt.');
    await _lade();
  }

  Future<void> _geh(Widget seite) async {
    await Navigator.push<void>(
        context, MaterialPageRoute(builder: (_) => seite));
    await _lade();
  }

  void _ritual(Absicht absicht, List<MischungsTeil> teile) =>
      unawaited(_geh(RaeucherRitualScreen(absicht: absicht, mischung: teile)));

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Räuchern',
          children: [
            const UebungsBild('energie/raeuchern/kopf.webp',
                label: 'Feiner Rauch steigt aus einer Räucherschale auf.'),
            const SizedBox(height: 16),
            WBTabs(
              world: WBWorld.energie,
              labels: const ['Mischen', 'Stoffe', 'Sicherheit', 'Wissen'],
              selected: _reiter,
              onSelected: (i) => setState(() => _reiter = i),
            ),
            const SizedBox(height: 16),
            ...switch (_reiter) {
              0 => _mischen(),
              1 => _stoffe(),
              2 => _sicherheit(),
              _ => _wissen(),
            },
            const SizedBox(height: 16),
            SpiritForYou(
              meaning: 'Du räucherst für: ${_absicht.label}. Der Rauch ist '
                  'ein Zeichen, das dir hilft, innerlich einen Schritt zu '
                  'machen.',
              today: 'Sprich beim Räuchern den Satz „${_absicht.satz}“ und '
                  'lüfte danach zehn Minuten weit offen.',
              question: 'Was soll in deinem Raum heute leichter werden?',
              source: 'Räuchern',
            ),
          ],
        ),
      );

  List<Widget> _mischen() {
    final teile = mischeFuer(_absicht, vorrat: _vorrat, kohle: _kohle);
    final fehlt = [
      for (final t in teile)
        if (!_vorrat.contains(t.stoff.id)) t.stoff.name,
    ];
    return [
      UebungsWahl<Absicht>(
        frage: 'Wofür möchtest du räuchern?',
        antworten: {for (final a in Absicht.values) a: a.label},
        gewaehlt: _absicht,
        onWahl: (v) => setState(() => _absicht = v),
      ),
      UebungsWahl<bool>(
        frage: 'Hast du Räucherkohle?',
        antworten: const {false: 'Nein', true: 'Ja'},
        gewaehlt: _kohle,
        onWahl: (v) => setState(() => _kohle = v),
      ),
      JlKarte(children: [
        const Text('Deine Mischung', style: uebungFett),
        const SizedBox(height: 8),
        for (final t in teile)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${_teile(t.teile)} ${t.stoff.name}: ${t.stoff.duft}',
              style: jlText,
            ),
          ),
        const Text(
          'Mörser alles grob. Für einen Raum reicht zusammen ein halber '
          'Teelöffel.',
          style: jlSub,
        ),
        const SizedBox(height: 8),
        Text(
          _vorrat.isEmpty
              ? 'Hak im Reiter „Stoffe“ an, was du zu Hause hast. Dann nehmen '
                  'wir das zuerst.'
              : fehlt.isEmpty
                  ? 'Du hast alles zu Hause.'
                  : 'Dir fehlt noch: ${fehlt.join(', ')}.',
          style: jlSub,
        ),
      ]),
      const SizedBox(height: 14),
      UebungsKnopf(
        'Ritual vorbereiten',
        icon: Icons.local_fire_department,
        onTap: () => _ritual(_absicht, teile),
      ),
      const SizedBox(height: 4),
      TextButton.icon(
        style: TextButton.styleFrom(
            foregroundColor: jlGold, minimumSize: const Size(0, 48)),
        onPressed: () => unawaited(_merke(teile)),
        icon: const Icon(Icons.favorite_border, size: 20),
        label: const Text('Mischung merken'),
      ),
      if (_gemerkt.isNotEmpty) const WissenTitel('Deine Mischungen'),
      for (final m in _gemerkt)
        Row(
          children: [
            Expanded(
              child: WBLinkRow(
                accent: jlGold,
                link: WBTodayLink(
                  icon: Icons.local_fire_department,
                  label: m.absicht.label,
                  sub: '${m.teile.map((t) => t.stoff.name).join(', ')}. '
                      '${_datum(m.am)}',
                  onTap: () => _ritual(m.absicht, m.teile),
                ),
              ),
            ),
            IconButton(
              tooltip: '${m.absicht.label} vom ${_datum(m.am)} löschen',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: const Icon(Icons.delete_outline, color: Colors.white70),
              onPressed: () => unawaited(_loesche(m)),
            ),
          ],
        ),
      const SizedBox(height: 8),
      const Text(
        'Welcher Stoff zu welcher Absicht passt, haben wir aus den '
        'Überlieferungen zusammengestellt. Es gibt dafür keine festen '
        'Regeln.',
        style: jlSub,
      ),
    ];
  }

  List<Widget> _stoffe() => [
        UebungsWahl<RaeucherArt>(
          frage: '${raeucherStoffe.length} Stoffe zum Kennenlernen',
          antworten: {for (final a in RaeucherArt.values) a: a.label},
          gewaehlt: _art,
          onWahl: (v) => setState(() => _art = v),
        ),
        for (final s in raeucherStoffe)
          if (s.art == _art)
            if (raeucherBild(s) case final b?)
              JlBildZeile(
                bild: b,
                titel: s.name,
                text: _vorrat.contains(s.id) ? 'Zu Hause. ${s.duft}' : s.duft,
                onTap: () => unawaited(_geh(RaeucherStoffScreen(stoff: s))),
              ),
      ];

  List<Widget> _sicherheit() => [
        const Text(
          'Räuchern heißt: Du hast Glut und Rauch in der Wohnung. Mit ein paar '
          'Handgriffen bleibt es sicher.',
          style: jlText,
        ),
        const WissenTitel('Vor jedem Räuchern'),
        for (final (i, p) in raeucherPruefung.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('${i + 1}. $p', style: jlText),
          ),
        const WissenTitel('Rauchmelder'),
        const Text(raeucherMelder, style: jlText),
        const WissenTitel('Danach'),
        const Text(
          'Lüfte mindestens zehn Minuten mit weit offenen Fenstern. Geh nie '
          'aus dem Haus und nie ins Bett, solange etwas glüht. Kohle glüht '
          'innen weiter, auch wenn sie grau aussieht.',
          style: jlText,
        ),
        const WissenTitel('Lieber ganz ohne Rauch'),
        const Text(
          'Bei Asthma, einer Lungenkrankheit, in der Schwangerschaft und mit '
          'kleinen Kindern räucherst du nicht. Gleich schön ist ein Topf mit '
          'warmem Wasser und einem Zweig Rosmarin. Auch frische Luft klärt '
          'einen Raum.',
          style: jlText,
        ),
        _abschnitt(raeucherWissen.last.titel, raeucherWissen.last.text,
            raeucherWissen.last.quellen),
      ];

  List<Widget> _wissen() => [
        for (final k in raeucherWissen) ...[
          if (raeuchernBilder[k.bild] case final b?)
            AktenBildKarte(WBWorld.energie, b),
          _abschnitt(k.titel, k.text, k.quellen),
        ],
        const WissenTitel('Passt dazu'),
        WBLinkRow(
          accent: jlGold,
          link: WBTodayLink(
            icon: Icons.ac_unit,
            label: 'Raunächte',
            sub: 'Zwölf Nächte mit Fragen und Bräuchen',
            onTap: () => unawaited(_geh(const RaunaechteScreen())),
          ),
        ),
      ];
}
