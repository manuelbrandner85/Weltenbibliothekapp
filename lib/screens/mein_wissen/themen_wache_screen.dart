// "Themen beobachten" (point 40, Intelligente Themenbeobachtung): follow a
// topic inside the library itself. When new lessons, book passages, files
// or articles about it come into the library memory, a calm message comes:
// checked at most every six hours, at most three watch messages a day.
// Persons and outside sources (votes, rulings, documents) stay in
// "Tiefer graben > Meine Beobachtungen"; this screen links there.

import 'package:weltenbibliothek/widgets/loeschen.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/mein_wissen/themen_wache.dart';
import '../../services/wissen_service.dart' show WissenFehler, WissenTreffer;
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/wissen/lese_begleiter.dart' show WissenTrefferZeile;
import '../materie/recherche_tief/beobachten_screen.dart';
import 'mw_teile.dart';

class ThemenWacheScreen extends StatefulWidget {
  const ThemenWacheScreen({super.key, this.speicher, this.start});

  final ThemenWachenSpeicher? speicher;

  /// Shown right away (tests and pictures).
  final List<ThemenWache>? start;

  @override
  State<ThemenWacheScreen> createState() => _ThemenWacheScreenState();
}

class _ThemenWacheScreenState extends State<ThemenWacheScreen> {
  late final ThemenWachenSpeicher _s = widget.speicher ?? ThemenWachen.instance;
  final _eingabe = TextEditingController();
  List<ThemenWache>? _liste;
  String? _meldung;
  bool _busy = false;
  final Map<String, List<WissenTreffer>> _funde = {};
  final Set<String> _laedt = {};

  @override
  void initState() {
    super.initState();
    _liste = widget.start;
    if (_liste == null)
      WidgetsBinding.instance.addPostFrameCallback((_) => _laden());
  }

  @override
  void dispose() {
    _eingabe.dispose();
    super.dispose();
  }

  Future<void> _laden() async {
    if (!mounted) return;
    if (!_s.angemeldet) {
      setState(() {
        _liste = const [];
        _meldung =
            'Zum Beobachten musst du angemeldet sein. Die Nachricht kommt dann auf dein Handy.';
      });
      return;
    }
    try {
      final l = await _s.alle();
      if (mounted) setState(() => _liste = l);
    } catch (_) {
      if (mounted) {
        setState(() {
          _liste ??= const [];
          _meldung =
              'Deine Themen ließen sich nicht laden. Zieh nach unten, um es noch einmal zu versuchen.';
        });
      }
    }
  }

  Future<void> _neu() async {
    final t = _eingabe.text.trim();
    if (t.length < 3 || t.length > 120) {
      setState(
          () => _meldung = 'Bitte ein Thema mit 3 bis 120 Zeichen eingeben.');
      return;
    }
    setState(() {
      _busy = true;
      _meldung = null;
    });
    try {
      await _s.neu(t);
      _eingabe.clear();
      await _laden();
    } catch (_) {
      if (mounted) {
        setState(() => _meldung =
            'Das ging nicht. Vielleicht beobachtest du das schon, oder es sind schon 20 Einträge.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _weg(ThemenWache w) async {
    if (!await fragLoeschen(context,
        titel: 'Thema löschen?',
        text: 'Du bekommst dann nichts Neues mehr zu diesem Thema.')) {
      return;
    }
    try {
      await _s.entferne(w.id);
      if (mounted)
        setState(() => _liste = [...?_liste]..removeWhere((x) => x.id == w.id));
    } catch (_) {
      if (mounted)
        setState(() => _meldung =
            'Löschen ging gerade nicht. Bitte noch einmal versuchen.');
    }
  }

  Future<void> _zeige(ThemenWache w) async {
    setState(() => _laedt.add(w.id));
    try {
      final f = await _s.funde(w.thema);
      if (mounted) setState(() => _funde[w.id] = f);
    } on WissenFehler catch (e) {
      if (mounted) setState(() => _meldung = e.text);
    } catch (_) {
      if (mounted)
        setState(() => _meldung = 'Die Bibliothek antwortet gerade nicht.');
    } finally {
      if (mounted) setState(() => _laedt.remove(w.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = _liste;
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Themen beobachten',
      onRefresh: _laden,
      children: [
        const Text(
          'Kommt Neues zu deinem Thema in die Bibliothek, bekommst du eine '
          'ruhige Nachricht: neue Lektionen, Buchstellen, Akten und Artikel. '
          'Höchstens alle sechs Stunden, höchstens dreimal am Tag.',
          style: mwGrau,
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _eingabe,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _neu(),
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: const InputDecoration(
            labelText: 'Thema, zum Beispiel Templer oder Heilpflanzen',
            labelStyle: TextStyle(color: Colors.white70),
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: MwKnopf('Beobachten',
              icon: Icons.visibility_rounded, busy: _busy, onPressed: _neu),
        ),
        if (_meldung != null) MwHinweis(_meldung!),
        const SizedBox(height: 14),
        if (l == null)
          const LinearProgressIndicator()
        else if (l.isEmpty)
          const Text('Du beobachtest noch kein Thema in der Bibliothek.',
              style: mwGrau)
        else
          for (final w in l) _karte(w),
        const SizedBox(height: 8),
        WBLinkRow(
          link: WBTodayLink(
            icon: Icons.travel_explore_rounded,
            label: 'Personen und Quellen von außen',
            sub: 'Abstimmungen, Urteile, Dokumente: in „Meine Beobachtungen“.',
            onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BeobachtenScreen())),
          ),
          accent: mwGold,
        ),
      ],
    );
  }

  Widget _karte(ThemenWache w) {
    final f = _funde[w.id];
    return MwKarte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.visibility_rounded, color: mwGold, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlainText(w.thema,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    Text(
                      [
                        'seit ${mwDatum(w.seit)}',
                        if (w.zuletzt != null)
                          'zuletzt neu am ${mwDatum(w.zuletzt!)}',
                      ].join(' · '),
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 13),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Nicht mehr beobachten',
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Colors.white70),
                onPressed: () => _weg(w),
              ),
            ],
          ),
          if (f == null)
            TextButton(
              onPressed: _laedt.contains(w.id) ? null : () => _zeige(w),
              child: Text(_laedt.contains(w.id)
                  ? 'Einen Moment …'
                  : 'Was die Bibliothek dazu hat'),
            )
          else if (f.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Noch nichts dazu in der Bibliothek.', style: mwGrau),
            )
          else
            for (final t in f.take(6)) WissenTrefferZeile(treffer: t),
        ],
      ),
    );
  }
}
