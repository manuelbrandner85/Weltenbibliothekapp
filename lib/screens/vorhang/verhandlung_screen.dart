// Negotiation simulator: choose a situation, negotiate round by round against
// a side with its own tactic, see the result and the lessons that fit.
// The rules live in lib/services/verhandlung_engine.dart. Nothing is stored.
// An optional free mode lets an AI play the other side (only on tap). It can
// be started at once, no round of the prepared game is needed first.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/lehre/lehre.dart';
import '../../data/lehre/lehre_katalog.dart';
import '../../data/vorhang/verhandlungen.dart';
import '../../services/verhandlung_ai_service.dart';
import '../../services/verhandlung_engine.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../shared/lehre_screens.dart';

const _gold = Color(0xFFEBBE3A);
const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.45);
const _leise = TextStyle(color: Colors.white70, fontSize: 15, height: 1.45);
const _klein = TextStyle(color: Colors.white60, fontSize: 13, height: 1.35);
const _karte = Color(0x14FFFFFF);

class VerhandlungenScreen extends StatelessWidget {
  const VerhandlungenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Verhandeln üben',
        children: [
          const Text(
            'Such dir eine Lage aus. Du kennst dein Ziel, deine '
            'Schmerzgrenze und deinen Plan B. Das Gegenüber hat eine eigene '
            'Taktik. Es geht um eine faire Einigung, nicht ums Gewinnen um '
            'jeden Preis.',
            style: _leise,
          ),
          const SizedBox(height: 12),
          _KiKnopfRahmen(
            label: 'Gleich mit der KI verhandeln',
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const VerhandlungKiWahl()),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Oder Schritt für Schritt üben',
            style: TextStyle(color: Colors.white, fontSize: 17),
          ),
          const SizedBox(height: 4),
          for (final v in verhandlungen)
            WBLinkRow(
              accent: _gold,
              link: WBTodayLink(
                icon: Icons.handshake_outlined,
                label: v.titel,
                sub: '${v.lage} · Taktik: ${v.taktik}',
                onTap: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(builder: (_) => VerhandlungScreen(v)),
                ),
              ),
            ),
          const SizedBox(height: 16),
          _LektionKnopf(
            index: VerhandelnLektion.menschen,
            label: 'Zur Lektion „Verhandeln wie Profis“',
          ),
        ],
      );
}

/// Choose a situation and talk to the AI right away.
class VerhandlungKiWahl extends StatelessWidget {
  const VerhandlungKiWahl({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Mit der KI verhandeln',
        children: [
          const Text('Worüber willst du verhandeln? $_kiHinweis',
              style: _leise),
          const SizedBox(height: 10),
          for (final v in verhandlungen)
            WBLinkRow(
              accent: _gold,
              link: WBTodayLink(
                icon: Icons.chat_bubble_outline,
                label: v.titel,
                sub: 'Die KI spielt: ${v.gegenueber}',
                onTap: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(builder: (_) => VerhandlungKiScreen(v)),
                ),
              ),
            ),
        ],
      );
}

const _kiHinweis =
    'Du schreibst eigene Sätze, die KI spielt das Gegenüber. Dein Text geht '
    'dafür an unseren Server und wird nicht gespeichert.';

/// Straight into the free mode with this situation.
class _KiKnopf extends StatelessWidget {
  const _KiKnopf(this.verhandlung);
  final Verhandlung verhandlung;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _KiKnopfRahmen(
            label: 'Frei mit der KI verhandeln',
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => VerhandlungKiScreen(verhandlung),
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Text(_kiHinweis, style: _klein),
        ],
      );
}

class _KiKnopfRahmen extends StatelessWidget {
  const _KiKnopfRahmen({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: _gold,
          side: const BorderSide(color: _gold),
          minimumSize: const Size.fromHeight(52),
        ),
        onPressed: onTap,
        icon: const Icon(Icons.chat_bubble_outline),
        label: Text(label),
      );
}

/// Opens a lesson of 'Verhandeln wie Profis'.
void oeffneVerhandelnLektion(BuildContext context, int index) {
  final Lehre lehre = alleLehren.firstWhere((x) => x.id == verhandelnLehreId);
  Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (_) =>
          LektionScreen(world: WBWorld.vorhang, lehre: lehre, index: index),
    ),
  );
}

class _LektionKnopf extends StatelessWidget {
  const _LektionKnopf({required this.index, this.label});
  final int index;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final lehre = alleLehren.firstWhere((x) => x.id == verhandelnLehreId);
    final titel = label ?? 'Lektion: ${lehre.lessons[index].title}';
    return InkWell(
      onTap: () => oeffneVerhandelnLektion(context, index),
      borderRadius: BorderRadius.circular(10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            const Icon(Icons.menu_book_rounded, color: _gold, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                titel,
                style: const TextStyle(color: _gold, fontSize: 15),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white38),
          ],
        ),
      ),
    );
  }
}

class VerhandlungScreen extends StatefulWidget {
  const VerhandlungScreen(this.verhandlung, {super.key, this.engine});
  final Verhandlung verhandlung;

  /// Prepared state, for previews and tests.
  final VerhandlungEngine? engine;

  @override
  State<VerhandlungScreen> createState() => _VerhandlungScreenState();
}

class _VerhandlungScreenState extends State<VerhandlungScreen> {
  late VerhandlungEngine _e =
      widget.engine ?? VerhandlungEngine(widget.verhandlung);

  Verhandlung get _v => widget.verhandlung;

  void _zug(ZugArt a) => setState(() => _e.zug(a));

  void _neu() => setState(() => _e = VerhandlungEngine(_v));

  @override
  Widget build(BuildContext context) {
    return WBSubPage(
      world: WBWorld.vorhang,
      title: _v.titel,
      children: _e.vorbei ? _auswertung(context) : _spiel(context),
    );
  }

  Widget _fakt(String name, String wert) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 118, child: Text(name, style: _klein)),
            Expanded(child: Text(wert, style: _text)),
          ],
        ),
      );

  List<Widget> _spiel(BuildContext context) {
    final e = _e;
    return [
      Text(_v.rolle, style: _leise),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _karte,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _fakt('Gegenüber', _v.gegenueber),
            _fakt('Dein Ziel', e.zahl(_v.ziel)),
            _fakt('Schmerzgrenze', e.zahl(_v.grenze)),
            _fakt('Plan B', _v.planB),
          ],
        ),
      ),
      const SizedBox(height: 14),
      // Before the first move: no need to play a round to talk freely.
      if (e.verlauf.isEmpty) ...[
        _KiKnopf(_v),
        const SizedBox(height: 16),
      ],
      AngebotsLeiste(engine: e),
      const SizedBox(height: 16),
      _Sprechblase(wer: _v.gegenueber, text: _v.eroeffnung),
      for (final r in e.verlauf) ...[
        _Sprechblase(wer: 'Du', text: r.gesagt, du: true),
        _Sprechblase(wer: _v.gegenueber, text: r.antwort),
        _Erklaerung(r, e),
      ],
      const SizedBox(height: 10),
      if (e.letzteRunde)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            e.letzteRundeHinweis,
            style: const TextStyle(color: _gold, fontSize: 15, height: 1.4),
          ),
        )
      else
        Text(
          'Runde ${e.runde + 1} von ${_v.maxRunden}: Was tust du?',
          style: _klein,
        ),
      const SizedBox(height: 6),
      for (final a in e.erlaubteZuege) _ZugKnopf(art: a, onTap: () => _zug(a)),
    ];
  }

  List<Widget> _auswertung(BuildContext context) {
    final e = _e;
    final a = e.auswertung();
    final einig = a.ende == VerhandlungsEnde.einigung;
    return [
      Text(
        a.urteil,
        style: const TextStyle(
          color: _gold,
          fontSize: 20,
          height: 1.3,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        einig
            ? 'Einigung bei ${e.zahl(a.wert)} nach ${e.runde} Runden.'
            : 'Keine Einigung. Plan B: ${_v.planB}',
        style: _text,
      ),
      const SizedBox(height: 14),
      _Wertung('Ergebnis', a.ergebnis, 'Wie nah am Ziel, gemessen ab Plan B'),
      _Wertung('Beziehung', a.beziehung, 'Vertrauen am Ende'),
      _Wertung('Werkzeuge', a.taktiken, 'Fragen, Maßstab, Anker, Stille'),
      const SizedBox(height: 14),
      const Text(
        'So hat das Gegenüber gearbeitet',
        style: TextStyle(color: Colors.white, fontSize: 17),
      ),
      const SizedBox(height: 4),
      Text('${_v.taktik}: ${_v.taktikErklaerung}', style: _leise),
      if (a.tipps.isNotEmpty) ...[
        const SizedBox(height: 14),
        const Text(
          'Beim nächsten Mal',
          style: TextStyle(color: Colors.white, fontSize: 17),
        ),
        for (final t in a.tipps)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('• $t', style: _leise),
          ),
      ],
      const SizedBox(height: 10),
      for (final l in a.lektionen) _LektionKnopf(index: l),
      const SizedBox(height: 16),
      FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: _gold,
          foregroundColor: Colors.black,
          minimumSize: const Size.fromHeight(52),
        ),
        onPressed: _neu,
        icon: const Icon(Icons.replay_rounded),
        label: const Text('Noch einmal'),
      ),
      const SizedBox(height: 10),
      _KiKnopf(_v),
      const SizedBox(height: 20),
      const Text(
        'Herkunft',
        style: TextStyle(color: Colors.white, fontSize: 17),
      ),
      const SizedBox(height: 4),
      const Text(
        'Die Regeln der Übung folgen dem Harvard-Konzept und dem '
        'Anker-Effekt. Die Zahlen sind ausgedacht.',
        style: _klein,
      ),
      for (final q in verhandlungQuellen) QuelleLink(q.text, q.link),
    ];
  }
}

/// Where the current offer stands between start, your limit and your goal,
/// plus the trust of the other side.
class AngebotsLeiste extends StatelessWidget {
  const AngebotsLeiste({super.key, required this.engine});
  final VerhandlungEngine engine;

  @override
  Widget build(BuildContext context) {
    final e = engine;
    final v = e.v;
    final von = e.nutzen(v.start);
    final bis = e.nutzen(v.ziel);
    double pos(int x) =>
        ((e.nutzen(x) - von) / (bis - von)).clamp(0.0, 1.0).toDouble();
    final gut = e.angebotUeberGrenze;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Angebot jetzt', style: _klein),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                e.zahl(e.angebot),
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: gut ? _gold : Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            return SizedBox(
              height: 22,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 8,
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 8,
                    child: Container(
                      width: w * pos(e.angebot),
                      height: 6,
                      decoration: BoxDecoration(
                        color: gut ? _gold : Colors.white54,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  Positioned(
                    left: (w * pos(v.grenze) - 1).clamp(0.0, w - 2).toDouble(),
                    top: 2,
                    child: Container(
                      width: 2,
                      height: 18,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(child: Text('Start ${e.zahl(v.start)}', style: _klein)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Ziel ${e.zahl(v.ziel)}',
                textAlign: TextAlign.right,
                style: _klein,
              ),
            ),
          ],
        ),
        Text('Strich: deine Schmerzgrenze', style: _klein),
        const SizedBox(height: 10),
        Row(
          children: [
            const SizedBox(width: 92, child: Text('Vertrauen', style: _klein)),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: e.vertrauen / 100,
                  minHeight: 6,
                  backgroundColor: Colors.white12,
                  color: Colors.white54,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text('${e.vertrauen}', style: _klein),
          ],
        ),
      ],
    );
  }
}

class _Sprechblase extends StatelessWidget {
  const _Sprechblase({required this.wer, required this.text, this.du = false});
  final String wer;
  final String text;
  final bool du;

  @override
  Widget build(BuildContext context) => Align(
        alignment: du ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin:
              EdgeInsets.only(top: 8, left: du ? 40 : 0, right: du ? 0 : 40),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: du ? const Color(0x22EBBE3A) : _karte,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(wer, style: _klein),
              const SizedBox(height: 2),
              Text(text, style: _text),
            ],
          ),
        ),
      );
}

class _Erklaerung extends StatelessWidget {
  const _Erklaerung(this.r, this.e);
  final Runde r;
  final VerhandlungEngine e;

  @override
  Widget build(BuildContext context) {
    final d = e.nutzen(r.angebotNachher) - e.nutzen(r.angebotVorher);
    final dv = r.vertrauenNachher - r.vertrauenVorher;
    final teile = <String>[
      if (d != 0)
        'Angebot ${d > 0 ? 'besser' : 'schlechter'} um '
            '${e.zahl(d.abs())}',
      if (dv != 0) 'Vertrauen ${dv > 0 ? '+' : ''}$dv',
    ];
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      padding: const EdgeInsets.only(left: 10),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: _gold, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(r.erklaerung, style: _leise),
          if (teile.isNotEmpty)
            Text(
              teile.join(' · '),
              style: const TextStyle(color: _gold, fontSize: 13),
            ),
        ],
      ),
    );
  }
}

class _ZugKnopf extends StatelessWidget {
  const _ZugKnopf({required this.art, required this.onTap});
  final ZugArt art;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final z = zugFuer(art);
    final haupt = art == ZugArt.annehmen;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: haupt ? _gold : _karte,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      z.label,
                      style: TextStyle(
                        color: haupt ? Colors.black : Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: haupt ? Colors.black54 : Colors.white38,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Wertung extends StatelessWidget {
  const _Wertung(this.name, this.wert, this.sub);
  final String name;
  final int wert;
  final String sub;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                Text(
                  '$wert von 100',
                  style: const TextStyle(color: _gold, fontSize: 15),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: wert / 100,
                minHeight: 6,
                backgroundColor: Colors.white12,
                color: _gold,
              ),
            ),
            const SizedBox(height: 2),
            Text(sub, style: _klein),
          ],
        ),
      );
}

/// Free mode: the reader writes, the AI answers as the other side.
class VerhandlungKiScreen extends StatefulWidget {
  const VerhandlungKiScreen(this.verhandlung, {super.key, this.service});
  final Verhandlung verhandlung;
  final VerhandlungAiService? service;

  @override
  State<VerhandlungKiScreen> createState() => _VerhandlungKiScreenState();
}

class _VerhandlungKiScreenState extends State<VerhandlungKiScreen> {
  late final VerhandlungAiService _ai =
      widget.service ?? VerhandlungAiService();
  final _input = TextEditingController();
  late final List<VerhandlungZeile> _zeilen = [
    VerhandlungZeile(vonDir: false, text: widget.verhandlung.eroeffnung),
  ];
  final Map<int, String> _erkannt = {};
  late int _angebot = widget.verhandlung.start;
  bool _busy = false;
  String? _fehler;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _senden() async {
    final text = _input.text.trim();
    if (text.isEmpty || _busy) return;
    final verlauf = List<VerhandlungZeile>.of(_zeilen);
    setState(() {
      _busy = true;
      _fehler = null;
      _zeilen.add(VerhandlungZeile(vonDir: true, text: text));
      _input.clear();
    });
    try {
      final a = await _ai.antworte(widget.verhandlung, _angebot, verlauf, text);
      if (!mounted) return;
      setState(() {
        final t = a.taktikErkannt;
        if (t != null) {
          final art = ZugArt.values.where((z) => z.name == t);
          if (art.isNotEmpty) {
            _erkannt[_zeilen.length - 1] = zugFuer(art.first).label;
          }
        }
        _zeilen.add(VerhandlungZeile(vonDir: false, text: a.antwort));
        if (a.angebot != null) _angebot = a.angebot!;
      });
    } on VerhandlungNetError catch (e) {
      if (mounted) {
        setState(() {
          _fehler = e.message;
          // Back into the field, else the text stands there twice.
          _zeilen.removeLast();
          _input.text = text;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.verhandlung;
    final e = VerhandlungEngine(v)..angebot = _angebot;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Frei verhandeln',
      children: [
        Text('${v.rolle} Die KI spielt ${v.gegenueber}.', style: _leise),
        const SizedBox(height: 6),
        Text(
          'Dein Ziel: ${e.zahl(v.ziel)} · Schmerzgrenze: '
          '${e.zahl(v.grenze)}',
          style: _klein,
        ),
        const SizedBox(height: 10),
        AngebotsLeiste(engine: e),
        for (var i = 0; i < _zeilen.length; i++) ...[
          _Sprechblase(
            wer: _zeilen[i].vonDir ? 'Du' : v.gegenueber,
            text: _zeilen[i].text,
            du: _zeilen[i].vonDir,
          ),
          if (_erkannt[i] != null)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Erkannt: ${_erkannt[i]}',
                  style: const TextStyle(color: _gold, fontSize: 13),
                ),
              ),
            ),
        ],
        const SizedBox(height: 14),
        if (_fehler != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _fehler!,
              style: const TextStyle(color: _gold, fontSize: 15),
            ),
          ),
        TextField(
          controller: _input,
          minLines: 1,
          maxLines: 4,
          maxLength: maxVerhandlungText,
          enabled: !_busy,
          style: _text,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _senden(),
          decoration: InputDecoration(
            hintText: 'Was sagst du?',
            hintStyle: const TextStyle(color: Colors.white60),
            filled: true,
            fillColor: _karte,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: _gold,
            foregroundColor: Colors.black,
            minimumSize: const Size.fromHeight(52),
          ),
          onPressed: _busy ? null : _senden,
          icon: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.black,
                  ),
                )
              : const Icon(Icons.send_rounded),
          label: Text(_busy ? 'Das Gegenüber denkt nach ...' : 'Senden'),
        ),
        const SizedBox(height: 8),
        const Text(
          'Dein Text geht nur für diese Antwort an unseren Server und wird '
          'nicht gespeichert. Die KI kann sich irren; es ist eine Übung.',
          style: _klein,
        ),
      ],
    );
  }
}
