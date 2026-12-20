// "Meine Beobachtungen": every person or topic the member follows, with what
// is new right now, and a delete button for each. Opened from "Tiefer graben"
// and from a research_watch push.

import 'package:weltenbibliothek/widgets/loeschen.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/recherche_abo_service.dart';
import '../../../services/recherche_tief_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'rt_staerke.dart';

class BeobachtenScreen extends StatefulWidget {
  const BeobachtenScreen({super.key, this.store, this.service, this.initial});

  final RechercheAboStore? store;
  final RechercheTiefService? service;

  /// Watches to show right away (survey pictures and tests).
  final List<RtWatch>? initial;

  @override
  State<BeobachtenScreen> createState() => _BeobachtenScreenState();
}

class _BeobachtenScreenState extends State<BeobachtenScreen> {
  late final RechercheAboStore _store =
      widget.store ?? RechercheAboService.instance;
  late final RechercheTiefService _service =
      widget.service ?? RechercheTiefService();
  final _input = TextEditingController();
  List<RtWatch>? _watches;
  String? _message;
  bool _busy = false;
  bool _person = false;
  final Map<String, List<RtNewsItem>> _news = {};
  final Set<String> _loadingNews = {};

  @override
  void initState() {
    super.initState();
    _watches = widget.initial;
    // After the first frame: _load may call setState right away.
    if (_watches == null)
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    if (!_store.signedIn) {
      setState(() {
        _watches = const [];
        _message = 'Zum Beobachten musst du angemeldet sein.';
      });
      return;
    }
    try {
      final w = await _store.watches();
      if (mounted) setState(() => _watches = w);
    } catch (_) {
      if (mounted) {
        setState(() {
          _watches ??= const [];
          _message =
              'Deine Beobachtungen ließen sich nicht laden. Zieh nach unten, um es noch einmal zu versuchen.';
        });
      }
    }
  }

  Future<void> _add() async {
    final t = _input.text.trim();
    if (t.length < 3) {
      setState(() => _message = 'Bitte mindestens drei Zeichen eingeben.');
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await _store.addWatch(t, person: _person);
      _input.clear();
      await _load();
    } catch (_) {
      if (mounted) {
        setState(() => _message =
            'Das ging nicht. Vielleicht beobachtest du das schon, oder es sind schon 20 Einträge.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(RtWatch w) async {
    if (!await fragLoeschen(context,
        titel: 'Nicht mehr beobachten?',
        text: 'Du bekommst dann keine neuen Funde mehr zu diesem Thema.',
        ja: 'Beenden')) {
      return;
    }
    try {
      await _store.removeWatch(w.id);
      if (mounted)
        setState(
            () => _watches = [...?_watches]..removeWhere((x) => x.id == w.id));
    } catch (_) {
      if (mounted)
        setState(() => _message =
            'Löschen ging gerade nicht. Bitte noch einmal versuchen.');
    }
  }

  Future<void> _showNews(RtWatch w) async {
    setState(() => _loadingNews.add(w.id));
    try {
      final n = await _service.neu(w.topic, person: w.person);
      if (mounted) setState(() => _news[w.id] = n);
    } on RtNetError catch (e) {
      if (mounted) setState(() => _message = e.message);
    } finally {
      if (mounted) setState(() => _loadingNews.remove(w.id));
    }
  }

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  @override
  Widget build(BuildContext context) {
    final list = _watches;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Meine Beobachtungen',
      onRefresh: _load,
      children: [
        const Text(
          'Kommt etwas Neues dazu, bekommst du eine Nachricht: neue Abstimmungen, '
          'Urteile, Dokumente und Artikel. Höchstens alle sechs Stunden.',
          style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.45),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _input,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _add(),
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: const InputDecoration(
            labelText: 'Person oder Thema',
            labelStyle: TextStyle(color: Colors.white70),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Thema'),
              selected: !_person,
              onSelected: (_) => setState(() => _person = false),
            ),
            ChoiceChip(
              label: const Text('Person (mit Abstimmungen)'),
              selected: _person,
              onSelected: (_) => setState(() => _person = true),
            ),
          ],
        ),
        const SizedBox(height: 10),
        RtLoadButton(label: 'Beobachten', busy: _busy, onPressed: _add),
        if (_message != null) ...[
          const SizedBox(height: 10),
          Text(_message!, style: rtGrey),
        ],
        const SizedBox(height: 18),
        if (list == null)
          const LinearProgressIndicator()
        else if (list.isEmpty)
          const Text('Du beobachtest noch nichts.', style: rtGrey)
        else
          for (final w in list) _watchCard(w),
      ],
    );
  }

  Widget _watchCard(RtWatch w) {
    final news = _news[w.id];
    return RtCardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(w.person ? Icons.person_outline : Icons.source,
                  color: rtGold, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlainText(w.topic,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    Text(
                      [
                        w.person ? 'Person' : 'Thema',
                        'seit ${_date(w.since)}',
                        if (w.lastHit != null)
                          'zuletzt neu am ${_date(w.lastHit!)}',
                      ].join(' · '),
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 13),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Nicht mehr beobachten',
                icon: const Icon(Icons.delete_outline, color: Colors.white70),
                onPressed: () => _remove(w),
              ),
            ],
          ),
          if (news == null)
            TextButton(
              onPressed:
                  _loadingNews.contains(w.id) ? null : () => _showNews(w),
              child: Text(_loadingNews.contains(w.id)
                  ? 'Einen Moment …'
                  : 'Neueste Einträge zeigen'),
            )
          else if (news.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Gerade nichts gefunden.', style: rtGrey),
            )
          else
            for (final n in news.take(8))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlainText(n.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: rtBody),
                    RtSourceLine(n.source, n.url,
                        extra: [rtKindLabel[n.kind] ?? '', n.date]
                            .where((s) => s.isNotEmpty)
                            .join(' · ')),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
