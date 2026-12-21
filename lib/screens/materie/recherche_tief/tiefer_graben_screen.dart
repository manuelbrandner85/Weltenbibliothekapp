// "Tiefer graben": one topic, followed to its sources. Original sources come
// before reports; contradictions stand side by side; the strongest counter
// argument, three next leads, owners and funders up to three levels, a watch
// switch and the Recherche-Akte as PDF. Every line names its source.
//
// Entry points: start page of Materie, Kaninchenbau ("Selbst nachprüfen" → "Tiefer graben") and the
// "Stimmt das?" card in the world chats ("Mehr dazu").

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/recherche_abo_service.dart';
import '../../../services/recherche_tief_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'akte_pdf.dart';
import 'beobachten_screen.dart';
import 'partner_screen.dart';
import 'rt_staerke.dart';

/// Results to show right away (survey pictures and tests).
class RtInitial {
  const RtInitial({
    required this.evidence,
    this.conflicts,
    this.counter,
    this.leads,
    this.chain,
  });

  final RtEvidence evidence;
  final List<RtConflict>? conflicts;
  final RtCounter? counter;
  final List<RtLead>? leads;
  final RtChain? chain;
}

class TieferGrabenScreen extends StatefulWidget {
  const TieferGrabenScreen({
    super.key,
    this.topic = '',
    this.initial,
    this.service,
    this.store,
  });

  final String topic;
  final RtInitial? initial;
  final RechercheTiefService? service;
  final RechercheAboStore? store;

  @override
  State<TieferGrabenScreen> createState() => _TieferGrabenScreenState();
}

class _TieferGrabenScreenState extends State<TieferGrabenScreen> {
  final _input = TextEditingController();
  late final RechercheTiefService _service =
      widget.service ?? RechercheTiefService();
  late final RechercheAboStore _store =
      widget.store ?? RechercheAboService.instance;

  String _topic = '';
  RtEvidence? _evidence;
  List<RtConflict>? _conflicts;
  RtCounter? _counter;
  List<RtLead>? _leads;
  RtChain? _chain;
  final Set<String> _busy = {};
  final Map<String, String> _errors = {};
  bool _showAllReports = false;

  RtWatch? _watch;
  bool _watchKnown = false;
  bool _person = false;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _topic = widget.topic.trim();
    if (i != null) {
      _topic = _topic.isEmpty ? i.evidence.query : _topic;
      _evidence = i.evidence;
      _conflicts = i.conflicts;
      _counter = i.counter;
      _leads = i.leads;
      _chain = i.chain;
      _watchKnown = true;
    }
    _input.text = _topic;
    if (i == null && _topic.length >= 3) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _dig());
    }
    if (i == null)
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadWatch());
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _loadWatch() async {
    if (!_store.signedIn || _topic.length < 3) {
      if (mounted) setState(() => _watchKnown = true);
      return;
    }
    final topic = _topic;
    try {
      final all = await _store.watches();
      if (!_current(topic)) return;
      setState(() {
        _watch = all
            .where((w) => w.topic.toLowerCase() == _topic.toLowerCase())
            .firstOrNull;
        _person = _watch?.person ?? _person;
        _watchKnown = true;
      });
    } catch (_) {
      if (_current(topic)) setState(() => _watchKnown = true);
    }
  }

  /// Answers of an earlier topic are dropped once a new one is searched.
  bool _current(String topic) =>
      mounted && topic.toLowerCase() == _topic.toLowerCase();

  Future<void> _run(String part, Future<void> Function() job) async {
    final topic = _topic;
    setState(() {
      _busy.add(part);
      _errors.remove(part);
    });
    try {
      await job();
    } on RtNetError catch (e) {
      if (_current(topic)) setState(() => _errors[part] = e.message);
    } catch (_) {
      if (_current(topic)) {
        setState(() => _errors[part] =
            'Das ging gerade nicht. Bitte versuch es noch einmal.');
      }
    } finally {
      if (_current(topic)) setState(() => _busy.remove(part));
    }
  }

  Future<void> _dig() async {
    final q = _input.text.trim();
    FocusScope.of(context).unfocus();
    if (q.length < 3) {
      setState(() => _errors['belege'] =
          'Bitte gib ein Thema mit mindestens drei Zeichen ein.');
      return;
    }
    final changed = q.toLowerCase() != _topic.toLowerCase();
    setState(() {
      _topic = q;
      if (changed) {
        _evidence = null;
        _showAllReports = false;
        _busy.clear();
        _errors.clear();
        _conflicts = null;
        _counter = null;
        _leads = null;
        _chain = null;
        _watch = null;
        _watchKnown = false;
      }
    });
    if (changed) _loadWatch();
    await _run('belege', () async {
      final ev = await _service.belege(q);
      if (_current(q)) setState(() => _evidence = ev);
    });
  }

  Future<void> _toggleWatch(bool on) async {
    if (!_store.signedIn) {
      setState(
          () => _errors['watch'] = 'Zum Beobachten musst du angemeldet sein.');
      return;
    }
    final topic = _topic;
    await _run('watch', () async {
      if (on) {
        await _store.addWatch(topic, person: _person);
      } else if (_watch != null) {
        await _store.removeWatch(_watch!.id);
      }
      final all = await _store.watches();
      if (!_current(topic)) return;
      setState(() => _watch = all
          .where((w) => w.topic.toLowerCase() == _topic.toLowerCase())
          .firstOrNull);
    });
  }

  void _openLead(RtLead l) => Navigator.push<void>(
        context,
        MaterialPageRoute(builder: (_) => TieferGrabenScreen(topic: l.query)),
      );

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final ev = _evidence;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Tiefer graben',
      children: [
        const Text(
          'Ein Thema bis zu den Quellen verfolgen: zuerst Gesetze, Urteile, '
          'Studien und Archivdokumente, danach die Berichte darüber. '
          'Jede Zeile zeigt, woher sie stammt.',
          style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.45),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _input,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _dig(),
          style: const TextStyle(color: Colors.white, fontSize: 17),
          decoration: InputDecoration(
            hintText: 'Thema, Person oder Behauptung',
            hintStyle: const TextStyle(color: Colors.white60),
            prefixIcon: const Icon(Icons.travel_explore,
                color: Colors.white54, size: 18),
            filled: true,
            fillColor: rtCard,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.white12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.white12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: rtGold),
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: rtGold,
            foregroundColor: Colors.black,
            minimumSize: const Size.fromHeight(52),
          ),
          onPressed: _busy.contains('belege') ? null : _dig,
          child: Text(
              _busy.contains('belege')
                  ? 'Suche in den Quellen …'
                  : 'Quellen suchen',
              style: const TextStyle(fontSize: 17)),
        ),
        if (_busy.contains('belege')) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(),
          const SizedBox(height: 8),
          const Text(
            'Rechtsinformationsportal des Bundes, Europe PMC, Internet Archive, '
            'tagesschau.de und Wikipedia werden gefragt.',
            style: TextStyle(color: Colors.white54, fontSize: 13, height: 1.4),
          ),
        ],
        _error('belege'),
        if (ev != null) ..._evidenceView(ev),
        if (ev != null) ..._deeper(),
        const SizedBox(height: 18),
        WBLinkRow(
          accent: rtGold,
          link: WBTodayLink(
            icon: Icons.notifications_none,
            label: 'Meine Beobachtungen',
            sub: 'Alles, was du beobachtest, und löschen',
            onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) => BeobachtenScreen(store: _store))),
          ),
        ),
        WBLinkRow(
          accent: rtGold,
          link: WBTodayLink(
            icon: Icons.people_outline,
            label: 'Gesprächspartner finden',
            sub: 'Nur wenn beide zustimmen',
            onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) => PartnerScreen(store: _store))),
          ),
        ),
      ],
    );
  }

  Widget _error(String part) {
    final e = _errors[part];
    if (e == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text(e,
          style: const TextStyle(
              color: Colors.white70, fontSize: 15, height: 1.4)),
    );
  }

  List<Widget> _evidenceView(RtEvidence ev) {
    final primary = ev.primary;
    final reports = ev.reports;
    final failed = ev.sources.where((s) => !s.ok).map((s) => s.name).toList();
    final shown = _showAllReports ? reports : reports.take(4).toList();
    return [
      const SizedBox(height: 18),
      RtHeading(Icons.gavel, 'Originalquellen',
          sub: primary.isEmpty
              ? 'Keine Originalquelle gefunden. Unten stehen nur Berichte.'
              : '${primary.length} Stellen aus Gesetzen, Urteilen, Studien und Archiven.'),
      for (final i in primary) _itemCard(i, highlight: true),
      RtHeading(Icons.article, 'Berichte darüber',
          sub: reports.isEmpty ? 'Keine Berichte gefunden.' : ''),
      for (final i in shown) _itemCard(i),
      if (reports.length > shown.length)
        TextButton(
          onPressed: () => setState(() => _showAllReports = true),
          child: Text('Alle ${reports.length} Berichte zeigen'),
        ),
      if (failed.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('Gerade nicht erreichbar: ${failed.join(', ')}.',
              style: rtGrey),
        ),
    ];
  }

  Widget _itemCard(RtItem i, {bool highlight = false}) => RtCardBox(
        highlight: highlight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                i.kindLabel,
                if (i.date.isNotEmpty) i.date,
                if (i.note.isNotEmpty) i.note
              ].join(' · '),
              style: const TextStyle(color: rtGold, fontSize: 13),
            ),
            const SizedBox(height: 4),
            PlainText(i.title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            if (i.excerpt.isNotEmpty) ...[
              const SizedBox(height: 6),
              PlainText(i.excerpt,
                  maxLines: 6, overflow: TextOverflow.ellipsis, style: rtBody),
            ],
            RtSourceLine(i.source, i.url),
          ],
        ),
      );

  List<Widget> _deeper() => [
        // Contradictions.
        const RtHeading(Icons.compare_arrows, 'Widersprüche',
            sub:
                'Wo Quellen bei Zahlen, Daten oder Aussagen nicht übereinstimmen.'),
        if (_conflicts == null)
          RtLoadButton(
            label: 'Widersprüche suchen',
            busy: _busy.contains('widersprueche'),
            onPressed: () => _run('widersprueche', () async {
              final topic = _topic;
              final c = await _service.widersprueche(topic);
              if (_current(topic)) setState(() => _conflicts = c);
            }),
          )
        else if (_conflicts!.isEmpty)
          const Text('Die gefundenen Quellen widersprechen sich nicht.',
              style: rtGrey)
        else
          for (final c in _conflicts!) _conflictCard(c),
        _error('widersprueche'),

        // Counter side.
        const RtHeading(Icons.balance, 'Die andere Seite',
            sub: 'Was am stärksten dagegen vorgebracht wird, nur aus den '
                'Quellen.'),
        if (_counter == null)
          RtLoadButton(
            label: 'Die andere Seite zeigen',
            busy: _busy.contains('gegenseite'),
            onPressed: () => _run('gegenseite', () async {
              final topic = _topic;
              final c = await _service.gegenseite(topic);
              if (_current(topic)) setState(() => _counter = c);
            }),
          )
        else
          _counterView(_counter!),
        _error('gegenseite'),

        // Next leads.
        const RtHeading(Icons.lightbulb_outline, 'Nächste Spuren',
            sub: 'Drei Spuren, die sich lohnen, mit Begründung.'),
        if (_leads == null)
          RtLoadButton(
            label: 'Nächste Spuren zeigen',
            busy: _busy.contains('naechste'),
            onPressed: () => _run('naechste', () async {
              final topic = _topic;
              final l = await _service.naechste(topic);
              if (_current(topic)) setState(() => _leads = l);
            }),
          )
        else if (_leads!.isEmpty)
          const Text('Gerade keine neue Spur gefunden.', style: rtGrey)
        else
          for (final l in _leads!) _leadCard(l),
        _error('naechste'),

        // Owners and funders.
        const RtHeading(Icons.account_tree, 'Eigentümer und Geldgeber',
            sub:
                'Wem gehört es, wer finanziert es? Bis zu drei Ebenen, jede Verbindung mit Beleg.'),
        if (_chain == null)
          RtLoadButton(
            label: 'Kette verfolgen',
            busy: _busy.contains('geldgeber'),
            onPressed: () => _run('geldgeber', () async {
              final topic = _topic;
              final c = await _service.geldgeber(topic);
              if (_current(topic)) setState(() => _chain = c);
            }),
          )
        else
          _chainView(_chain!),
        _error('geldgeber'),

        // Watch.
        const RtHeading(Icons.notifications_active, 'Beobachten',
            sub:
                'Bei neuen Abstimmungen, Urteilen, Dokumenten und Artikeln kommt eine Nachricht.'),
        _watchView(),
        _error('watch'),

        // File.
        const RtHeading(Icons.picture_as_pdf, 'Recherche-Akte',
            sub:
                'Kurzfassung, Zeitleiste, Netz, offene Fragen und alle Quellen als PDF.'),
        Builder(
          builder: (ctx) => RtLoadButton(
            label: 'Als PDF teilen',
            busy: _busy.contains('akte'),
            onPressed: () => _run(
                'akte',
                () => rtShareAkte(
                    ctx,
                    RtAkte(
                      topic: _topic,
                      created: DateTime.now(),
                      evidence: _evidence,
                      conflicts: _conflicts ?? const [],
                      counter: _counter,
                      leads: _leads ?? const [],
                      chain: _chain,
                    ))),
          ),
        ),
        _error('akte'),
      ];

  Widget _quoteSide(String label, RtQuote q) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
            if (q.figure.isNotEmpty)
              PlainText(q.figure,
                  style: const TextStyle(
                      color: rtGold,
                      fontSize: 17,
                      fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            PlainText('„${q.quote}“',
                maxLines: 8,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white, fontSize: 14, height: 1.4)),
            RtSourceLine(q.source, q.url),
          ],
        ),
      );

  Widget _conflictCard(RtConflict c) => RtCardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: PlainText('${c.kindLabel}: ${c.about}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _quoteSide('Quelle 1', c.a),
                  const VerticalDivider(color: Colors.white12, width: 20),
                  _quoteSide('Quelle 2', c.b),
                ],
              ),
            ),
            if (c.checkedByMachine)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                    'Von der KI gefunden, beide Zitate stehen wörtlich in den Quellen.',
                    style: TextStyle(color: Colors.white54, fontSize: 13)),
              ),
          ],
        ),
      );

  Widget _counterView(RtCounter c) {
    if (c.isEmpty) {
      return Text(
          c.note.isEmpty
              ? 'In den gefundenen Quellen steht keine andere Seite.'
              : c.note,
          style: rtGrey);
    }
    return RtCardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (c.argument.isNotEmpty) PlainText(c.argument, style: rtBody),
          if (c.argument.isEmpty && c.note.isNotEmpty)
            Text(c.note, style: rtGrey),
          for (final p in c.points) ...[
            const SizedBox(height: 10),
            PlainText('„${p.quote}“',
                style: const TextStyle(
                    color: Colors.white70, fontSize: 14, height: 1.4)),
            RtSourceLine(p.source, p.url),
          ],
        ],
      ),
    );
  }

  Widget _leadCard(RtLead l) => RtCardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => _openLead(l),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: PlainText(l.label,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                    ),
                    const Icon(Icons.arrow_forward, color: rtGold, size: 18),
                  ],
                ),
              ),
            ),
            if (l.why.isNotEmpty) PlainText(l.why, style: rtGrey),
            for (final s in l.sources.take(2)) RtSourceLine(s.source, s.url),
          ],
        ),
      );

  Widget _chainView(RtChain c) {
    if (c.error.isNotEmpty) return Text(c.error, style: rtGrey);
    if (c.edges.isEmpty) {
      return const Text(
        'In Wikidata und GLEIF steht dazu kein Eigentümer und kein Geldgeber. '
        'Das kann an fehlenden Einträgen liegen.',
        style: rtGrey,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var level = 1; level <= 3; level++)
          if (c.onLevel(level).isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.only(top: level == 1 ? 0 : 10, bottom: 6),
              child: Text('Ebene $level',
                  style: const TextStyle(
                      color: rtGold,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ),
            for (final e in c.onLevel(level))
              Padding(
                padding: EdgeInsets.only(left: (level - 1) * 14.0),
                child: RtCardBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PlainText(e.from,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                      PlainText(
                        [
                          '${e.relation} ${e.to}',
                          if (e.share != null)
                            '${e.share!.toStringAsFixed(1).replaceAll('.', ',')} %',
                          if (e.ended != null) 'bis ${e.ended}',
                        ].join(' · '),
                        style: rtGrey,
                      ),
                      RtSourceLine('Beleg: ${e.proofName}', e.proofUrl),
                    ],
                  ),
                ),
              ),
          ],
        const Text(
          'Quellen: Wikidata (mit den dort hinterlegten Belegen) und GLEIF. '
          'Sanktionslisten prüft der Kaninchenbau unter „Sanktionen“.',
          style: TextStyle(color: Colors.white54, fontSize: 13, height: 1.4),
        ),
      ],
    );
  }

  Widget _watchView() {
    if (!_watchKnown && _store.signedIn) {
      return const Text('Prüfe, ob du das schon beobachtest …', style: rtGrey);
    }
    final on = _watch != null;
    return RtCardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: on,
            onChanged: _busy.contains('watch') ? null : _toggleWatch,
            title: PlainText('„$_topic“ beobachten',
                style: const TextStyle(color: Colors.white, fontSize: 15)),
            subtitle: Text(
                on ? 'Höchstens eine Nachricht alle sechs Stunden.' : 'Aus',
                style: rtGrey),
          ),
          if (!on)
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
        ],
      ),
    );
  }
}
