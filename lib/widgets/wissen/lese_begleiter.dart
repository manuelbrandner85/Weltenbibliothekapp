// Reading companion and the shared building blocks of the library memory.
//
//   LeseBegleiter(...)       panel below a lesson, book or article:
//                            key points, terms to tap, questions to keep,
//                            and "Diese Idee taucht auch auf in ..."
//   BrueckenKarte(...)       only the cross references to other worlds
//   WissenTrefferZeile(...)  one "Fundstelle" with origin and evidence
//   zeigeErklaerung(...)     sheet: meaning, origin, evidence, cross references
//
// A page with text calls LeseBegleiter once; it also remembers the page for
// the personal start page and tells the mentor what is being read, until the
// page is closed.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../screens/wissen/begriff_screen.dart';
import '../../screens/wissen/lernkarten_screen.dart';
import '../../screens/wissen/wissen_ort.dart';
import '../../services/mein_wissen/lese_spur.dart';
import '../../services/mentor_kontext.dart';
import '../../services/wissen_service.dart';

const kWissenGold = Color(0xFFFFDE66);
const _quiet = TextStyle(color: Colors.white60, fontSize: 14, height: 1.4);
const _body = TextStyle(color: Colors.white, fontSize: 16, height: 1.45);
const _head = TextStyle(
    color: Colors.white,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.3);

String _fehlerText(Object e) => e is WissenFehler
    ? e.text
    : 'Das hat gerade nicht geklappt. Bitte versuche es noch einmal.';

/// One passage: title, where it lives, a short excerpt and how sure it is.
class WissenTrefferZeile extends StatelessWidget {
  const WissenTrefferZeile({super.key, required this.treffer, this.nummer});

  final WissenTreffer treffer;

  /// Shown as [n] when the passage is cited by number.
  final int? nummer;

  @override
  Widget build(BuildContext context) {
    final t = treffer;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () =>
            oeffneWissenOrt(context, t.ort, titel: t.titel, welt: t.welt),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (nummer != null)
                SizedBox(
                  width: 34,
                  child: Text('[$nummer]',
                      style: const TextStyle(
                          color: kWissenGold,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.titel,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(t.herkunft,
                        style:
                            const TextStyle(color: kWissenGold, fontSize: 13)),
                    if (t.auszug.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(t.auszug,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: _quiet),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Diese Idee taucht auch auf in ...": the same idea in other worlds.
class BrueckenKarte extends StatefulWidget {
  const BrueckenKarte({
    super.key,
    required this.welt,
    this.quelleTabelle,
    this.quelleId,
    this.text = '',
    this.laden,
  });

  final String welt;
  final String? quelleTabelle;
  final String? quelleId;

  /// Used when the content is not in the index (local texts).
  final String text;

  /// For tests: replaces the call to the worker.
  final Future<List<WissenTreffer>> Function()? laden;

  @override
  State<BrueckenKarte> createState() => _BrueckenKarteState();
}

class _BrueckenKarteState extends State<BrueckenKarte> {
  late final Future<List<WissenTreffer>> _future = _hole();

  Future<List<WissenTreffer>> _hole() async {
    try {
      if (widget.laden != null) return await widget.laden!();
      final s = WissenService.instance;
      if (widget.quelleTabelle != null && widget.quelleId != null) {
        final t = await s.bruecken(widget.quelleTabelle!, widget.quelleId!);
        if (t.isNotEmpty || widget.text.length < 40) return t;
      }
      if (widget.text.length < 40) return const [];
      return await s.brueckenText(widget.text, widget.welt);
    } catch (_) {
      // Cross references are extra; without connection the card stays away.
      return const [];
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<WissenTreffer>>(
        future: _future,
        builder: (context, snap) {
          final t = snap.data ?? const <WissenTreffer>[];
          if (t.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 18),
              const Text('Diese Idee taucht auch auf in …', style: _head),
              for (final x in t) ...[
                const Divider(height: 1, color: Color(0x14FFFFFF)),
                WissenTrefferZeile(treffer: x),
              ],
            ],
          );
        },
      );
}

class LeseBegleiter extends StatefulWidget {
  const LeseBegleiter({
    super.key,
    required this.welt,
    required this.titel,
    required this.text,
    required this.ort,
    this.quelleTabelle,
    this.quelleId,
  });

  final String welt;
  final String titel;
  final String text;
  final WissenOrt ort;
  final String? quelleTabelle;
  final String? quelleId;

  @override
  State<LeseBegleiter> createState() => _LeseBegleiterState();
}

class _LeseBegleiterState extends State<LeseBegleiter> {
  List<WissenBegriff> _begriffe = const [];

  @override
  void initState() {
    super.initState();
    WissenVerlauf.merken(widget.welt, widget.titel, widget.ort);
    // Private reading trace for "Mein Wissen"; on this phone only.
    LeseSpur.merke(
        quelle: 'ort',
        id:
            '${widget.ort.art}:${widget.ort.id ?? widget.ort.code ?? widget.titel}',
        titel: widget.titel,
        welt: widget.welt,
        text: widget.text.length > 1500
            ? widget.text.substring(0, 1500)
            : widget.text,
        ort: widget.ort.toJson());
    MentorKontext.setzen(
        welt: widget.welt, titel: widget.titel, text: widget.text);
    _ladeBegriffe();
  }

  ModalRoute<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void dispose() {
    // Scrolled out of view the page is still open; only a closed page ends
    // the mentor's context.
    if (_route?.isActive != true) MentorKontext.loesen(widget.titel);
    super.dispose();
  }

  Future<void> _ladeBegriffe() async {
    if (widget.quelleTabelle == null || widget.quelleId == null) return;
    try {
      final b = await WissenService.instance
          .begriffeVon(widget.quelleTabelle!, widget.quelleId!);
      if (mounted) setState(() => _begriffe = b);
    } catch (_) {
      // Terms can still be typed in by hand.
    }
  }

  Future<void> _begriffEingeben() async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF15161A),
        title: const Text('Welches Wort soll ich erklären?',
            style: TextStyle(color: Colors.white, fontSize: 18)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(hintText: 'Zum Beispiel Hermetik'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text),
              child: const Text('Erklären')),
        ],
      ),
    );
    if (!mounted || name == null || name.trim().length < 2) return;
    await zeigeErklaerung(context,
        begriff: name.trim(), kontext: widget.text, welt: widget.welt);
  }

  Future<void> _fragenMerken() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(
        const SnackBar(content: Text('Ich schreibe Fragen zu diesem Text …')));
    try {
      final fragen = await WissenService.instance.lernfragen(
          widget.titel, widget.text,
          tabelle: widget.quelleTabelle, id: widget.quelleId);
      final n = await Lernkarten.hinzufuegen(fragen,
          titel: widget.titel, welt: widget.welt, ort: widget.ort);
      messenger?.hideCurrentSnackBar();
      messenger?.showSnackBar(SnackBar(
        content: Text(n == 0
            ? 'Diese Fragen hast du schon.'
            : '$n Fragen gespeichert. Sie kommen in Abständen wieder.'),
        action: SnackBarAction(
          label: 'Ansehen',
          onPressed: () => Navigator.of(context).push<void>(MaterialPageRoute(
              builder: (_) => LernkartenScreen(welt: widget.welt))),
        ),
      ));
    } catch (e) {
      messenger?.hideCurrentSnackBar();
      messenger?.showSnackBar(SnackBar(content: Text(_fehlerText(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final kurz = widget.text.trim().length < 80;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF15161A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x22FFDE66)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Lesebegleiter', style: _head),
            const SizedBox(height: 4),
            const Text(
                'Kernaussagen, Wörter erklären und Fragen zum Wiederholen.',
                style: _quiet),
            const SizedBox(height: 8),
            if (!kurz)
              _Knopf(
                icon: Icons.notes_rounded,
                text: 'Kernaussagen mit Fundstellen',
                onTap: () => zeigeKernaussagen(context,
                    titel: widget.titel,
                    text: widget.text,
                    tabelle: widget.quelleTabelle,
                    id: widget.quelleId),
              ),
            _Knopf(
              icon: Icons.translate,
              text: 'Ein Wort erklären lassen',
              onTap: _begriffEingeben,
            ),
            if (!kurz)
              _Knopf(
                icon: Icons.quiz_outlined,
                text: 'Fragen zum Wiederholen speichern',
                onTap: _fragenMerken,
              ),
            if (_begriffe.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text('Wörter in diesem Text', style: _quiet),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final b in _begriffe)
                    ActionChip(
                      label: Text(b.name),
                      onPressed: () => zeigeErklaerung(context,
                          begriff: b.name,
                          kontext: widget.text,
                          welt: widget.welt),
                    ),
                ],
              ),
            ],
            BrueckenKarte(
              welt: widget.welt,
              quelleTabelle: widget.quelleTabelle,
              quelleId: widget.quelleId,
              text: widget.text,
            ),
          ],
        ),
      ),
    );
  }
}

class _Knopf extends StatelessWidget {
  const _Knopf({required this.icon, required this.text, required this.onTap});
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Icon(icon, color: kWissenGold, size: 22),
                const SizedBox(width: 14),
                Expanded(child: Text(text, style: _body)),
                const Icon(Icons.chevron_right_rounded, color: Colors.white38),
              ],
            ),
          ),
        ),
      );
}

Future<T?> _blatt<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF111215),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (_, sc) => SingleChildScrollView(
          controller: sc,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
          child: child,
        ),
      ),
    );

/// Key points of a chapter; every point shows the paragraphs it comes from.
Future<void> zeigeKernaussagen(BuildContext context,
    {required String titel,
    required String text,
    String? tabelle,
    String? id}) {
  // Asked once; the sheet rebuilds while it is dragged.
  final future = WissenService.instance
      .zusammenfassung(titel, text, tabelle: tabelle, id: id);
  // Shown in the sheet, also when it fails before the sheet is built.
  future.ignore();
  return _blatt<void>(
    context,
    FutureBuilder<WissenZusammenfassung>(
      future: future,
      builder: (context, snap) {
        if (snap.hasError) {
          return Text(_fehlerText(snap.error!), style: _body);
        }
        final z = snap.data;
        if (z == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Kernaussagen: $titel', style: _head),
            const SizedBox(height: 4),
            const Text(
                'Von der KI aus diesem Text gezogen. Tippe auf einen Absatz, um die Stelle zu lesen.',
                style: _quiet),
            for (var i = 0; i < z.kernaussagen.length; i++) ...[
              const SizedBox(height: 14),
              Text('${i + 1}. ${z.kernaussagen[i].text}', style: _body),
              Wrap(
                spacing: 6,
                children: [
                  for (final n in z.kernaussagen[i].absaetze)
                    if (n >= 1 && n <= z.absaetze.length)
                      TextButton(
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: const Color(0xFF15161A),
                            title: Text('Absatz $n',
                                style: const TextStyle(
                                    color: kWissenGold, fontSize: 16)),
                            content: Text(z.absaetze[n - 1], style: _body),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Schließen')),
                            ],
                          ),
                        ),
                        child: Text('Absatz $n'),
                      ),
                ],
              ),
            ],
          ],
        );
      },
    ),
  );
}

/// Meaning, origin, evidence and where else the term appears in the app.
Future<void> zeigeErklaerung(
  BuildContext context, {
  required String begriff,
  String kontext = '',
  String? welt,
}) {
  final future =
      WissenService.instance.erklaeren(begriff, kontext: kontext, welt: welt);
  // Shown in the sheet, also when it fails before the sheet is built.
  future.ignore();
  return _blatt<void>(
    context,
    FutureBuilder<WissenErklaerung>(
      future: future,
      builder: (context, snap) {
        if (snap.hasError) {
          return Text(_fehlerText(snap.error!), style: _body);
        }
        final e = snap.data;
        if (e == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(e.begriff,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Text(e.erklaerung, style: _body),
            if (e.herkunft.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Herkunft', style: _quiet),
              Text(e.herkunft, style: _body),
            ],
            const SizedBox(height: 6),
            const Text('Erklärung von der KI, aus den Texten der Bibliothek.',
                style: _quiet),
            if (e.querverweise.isNotEmpty) ...[
              const SizedBox(height: 18),
              const Text('In der Bibliothek', style: _head),
              for (final t in e.querverweise) ...[
                const Divider(height: 1, color: Color(0x14FFFFFF)),
                WissenTrefferZeile(treffer: t),
              ],
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.hub_outlined, color: kWissenGold),
              label: const Text('Alles dazu in der Bibliothek'),
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) =>
                      BegriffScreen(name: e.begriff, welt: welt ?? ''),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

/// Asks the worker once, on tap, what is known about a statement and who says
/// so. Shows sentences only, never a level: the reader decides.
class AussageEinordnen extends StatefulWidget {
  const AussageEinordnen({super.key, required this.aussage, this.quelle = ''});

  final String aussage;
  final String quelle;

  @override
  State<AussageEinordnen> createState() => _AussageEinordnenState();
}

class _AussageEinordnenState extends State<AussageEinordnen> {
  String _text = '';
  bool _laeuft = false;
  String? _fehler;

  Future<void> _fragen() async {
    setState(() {
      _laeuft = true;
      _fehler = null;
    });
    try {
      final text = await WissenService.instance
          .einordnung(widget.aussage, quelle: widget.quelle);
      if (!mounted) return;
      setState(() {
        _text = text;
        _laeuft = false;
        _fehler = text.isEmpty ? 'Dazu ließ sich nichts finden.' : null;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _laeuft = false;
          _fehler = _fehlerText(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_text.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_text, style: _body),
          const SizedBox(height: 4),
          const Text('Zusammengefasst von der KI.', style: _quiet),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: _laeuft ? null : _fragen,
          icon: const Icon(Icons.balance, color: kWissenGold, size: 20),
          label: Text(_laeuft ? 'Ich sehe nach …' : 'Was ist dazu bekannt?',
              style: const TextStyle(color: kWissenGold, fontSize: 15)),
        ),
        if (_fehler != null) Text(_fehler!, style: _quiet),
      ],
    );
  }
}
