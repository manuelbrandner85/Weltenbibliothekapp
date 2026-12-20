// Spurensuche-Zeitleiste: a name in, a timeline out. Offices, companies,
// money, votes and articles from open sources, each point with its proof.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/spurensuche_service.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/restriction_gate.dart';

const _gold = Color(0xFFEBBE3A);
const _line = Color(0xFF6B5A33);

/// Photographed object for each kind (see wb_icon.dart).
const _kindIcon = {
  SpurKind.leben: Icons.person_rounded,
  SpurKind.amt: Icons.account_balance,
  SpurKind.firma: Icons.link_rounded,
  SpurKind.partei: Icons.groups,
  SpurKind.geld: Icons.payments,
  SpurKind.abstimmung: Icons.how_to_vote_outlined,
  SpurKind.artikel: Icons.newspaper,
  SpurKind.ereignis: Icons.event,
};

/// Names the "Beispiel" chips fill in.
const spurExamples = [
  'BlackRock',
  'Atlantik-Brücke',
  'Grünenthal',
  'Siemens',
  'Olaf Scholz',
];

/// More points than this in one year fold away behind a button.
const _yearFold = 6;

class SpurensucheScreen extends StatefulWidget {
  const SpurensucheScreen({super.key, this.initial, this.service});

  /// A result to show right away (used by the survey pictures).
  final SpurResult? initial;
  final SpurensucheService? service;

  @override
  State<SpurensucheScreen> createState() => _SpurensucheScreenState();
}

class _SpurensucheScreenState extends State<SpurensucheScreen> {
  final _input = TextEditingController();
  late final SpurensucheService _service =
      widget.service ?? SpurensucheService();
  SpurResult? _result;
  bool _busy = false;
  String? _message;
  SpurKind? _filter;
  bool _newestFirst = false;
  final Set<int> _openYears = {};
  bool _showUndated = false;

  @override
  void initState() {
    super.initState();
    _result = widget.initial;
    if (_result != null) _input.text = _result!.topic;
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _search([String? name]) async {
    final q = (name ?? _input.text).trim();
    if (name != null) _input.text = name;
    FocusScope.of(context).unfocus();
    if (q.length < 3) {
      setState(() =>
          _message = 'Bitte gib einen Namen mit mindestens drei Zeichen ein.');
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final r = await _service.load(q);
      if (!mounted) return;
      setState(() {
        _result = r;
        _filter = null;
        _openYears.clear();
        _showUndated = false;
        if (r.isEmpty) {
          _message = 'Zu „$q“ haben die Quellen nichts mit Datum. '
              'Versuch den vollen Namen, zum Beispiel „Olaf Scholz“ statt „Scholz“.';
        }
      });
    } on SpurNetError catch (e) {
      if (mounted) setState(() => _message = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final r = _result;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Spurensuche',
      children: [
        const Text(
          'Gib eine Person oder Firma ein. Die Spurensuche legt alles mit '
          'Datum auf eine Zeitleiste: Ämter, Firmen, Geld, Abstimmungen und '
          'Artikel. Jeder Punkt zeigt, woher er stammt.',
          style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.45),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _input,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _search(),
          style: const TextStyle(color: Colors.white, fontSize: 17),
          decoration: InputDecoration(
            hintText: 'Name, z. B. Olaf Scholz',
            hintStyle: const TextStyle(color: Colors.white60),
            prefixIcon: const Icon(Icons.person_search_rounded,
                color: Colors.white54, size: 18),
            filled: true,
            fillColor: const Color(0xFF15161A),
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
              borderSide: const BorderSide(color: _gold),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final n in spurExamples)
              ActionChip(
                label: Text(n),
                labelStyle: const TextStyle(color: Colors.white70),
                backgroundColor: const Color(0xFF1B1C21),
                side: const BorderSide(color: Colors.white12),
                onPressed: _busy ? null : () => _search(n),
              ),
          ],
        ),
        const SizedBox(height: 14),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _gold,
            foregroundColor: Colors.black,
            minimumSize: const Size.fromHeight(52),
          ),
          onPressed: _busy ? null : _search,
          child: Text(_busy ? 'Suche in den Quellen …' : 'Spuren suchen',
              style: const TextStyle(fontSize: 17)),
        ),
        if (_busy) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(),
          const SizedBox(height: 8),
          const Text(
            'Wikidata, abgeordnetenwatch.de, tagesschau.de und die '
            'EU-Auftragsdatenbank werden gefragt. Das dauert bis zu 20 Sekunden.',
            style: TextStyle(color: Colors.white54, fontSize: 13, height: 1.4),
          ),
        ],
        if (_message != null) ...[
          const SizedBox(height: 12),
          Text(_message!,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 15, height: 1.4)),
        ],
        if (r != null && !r.isEmpty) ..._resultView(r),
      ],
    );
  }

  List<Widget> _resultView(SpurResult r) {
    final counts = <SpurKind, int>{};
    for (final e in r.events) {
      counts[e.kind] = (counts[e.kind] ?? 0) + 1;
    }
    var shown = _filter == null
        ? r.events
        : r.events.where((e) => e.kind == _filter).toList();
    if (_newestFirst) shown = shown.reversed.toList();
    final years = spurByYear(shown);
    return [
      const SizedBox(height: 20),
      if (r.entity != null) _EntityCard(entity: r.entity!, onOpen: _open),
      const SizedBox(height: 14),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _FilterChip(
              label: 'Alle ${r.events.length}',
              selected: _filter == null,
              onTap: () => setState(() => _filter = null),
            ),
            for (final k in SpurKind.values)
              if ((counts[k] ?? 0) > 0)
                _FilterChip(
                  label: '${spurKindLabel[k]} ${counts[k]}',
                  selected: _filter == k,
                  onTap: () =>
                      setState(() => _filter = _filter == k ? null : k),
                ),
          ],
        ),
      ),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: () => setState(() => _newestFirst = !_newestFirst),
          icon: const Icon(Icons.swap_vert_rounded, size: 18),
          label: Text(_newestFirst ? 'Neueste zuerst' : 'Älteste zuerst'),
          style: TextButton.styleFrom(foregroundColor: Colors.white70),
        ),
      ),
      for (final y in years) ..._yearBlock(y.key, y.value),
      if (r.undated.isNotEmpty) ...[
        const SizedBox(height: 18),
        TextButton(
          onPressed: () => setState(() => _showUndated = !_showUndated),
          style: TextButton.styleFrom(foregroundColor: _gold),
          child: Text(_showUndated
              ? 'Ohne Datum ausblenden'
              : '${r.undated.length} Verbindungen ohne Datum zeigen'),
        ),
        if (_showUndated)
          for (final e in r.undated)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _EventCard(event: e, onOpen: _open),
            ),
      ],
      const SizedBox(height: 18),
      _SourcesNote(sources: r.sources),
    ];
  }

  List<Widget> _yearBlock(int year, List<SpurEvent> events) {
    final open = _openYears.contains(year) || events.length <= _yearFold + 1;
    final visible = open ? events : events.take(_yearFold).toList();
    return [
      Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Row(
          children: [
            Text('$year',
                style: const TextStyle(
                    color: _gold,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5)),
            const SizedBox(width: 10),
            Expanded(child: Container(height: 1, color: _line)),
          ],
        ),
      ),
      for (var i = 0; i < visible.length; i++)
        _TimelineRow(
          event: visible[i],
          last: i == visible.length - 1 && open,
          onOpen: _open,
        ),
      if (!open)
        Padding(
          padding: const EdgeInsets.only(left: 44),
          child: TextButton(
            onPressed: () => setState(() => _openYears.add(year)),
            style: TextButton.styleFrom(foregroundColor: _gold),
            child:
                Text('${events.length - _yearFold} weitere aus $year zeigen'),
          ),
        ),
    ];
  }
}

class _EntityCard extends StatelessWidget {
  const _EntityCard({required this.entity, required this.onOpen});
  final SpurEntity entity;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: const Color(0xFF22242A),
      alignment: Alignment.center,
      child: Icon(
          entity.isPerson ? Icons.person_rounded : Icons.account_balance,
          size: 48),
    );
    return WBPanel(
      world: WBWorld.materie,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 96,
              height: 120,
              child: entity.image == null
                  ? placeholder
                  : CachedNetworkImage(
                      imageUrl: entity.image!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => placeholder,
                      errorWidget: (_, __, ___) => placeholder,
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entity.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600)),
                if (entity.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(entity.description,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 14, height: 1.4)),
                ],
                const SizedBox(height: 8),
                const Text(
                  'Prüf, ob das die gemeinte Person oder Firma ist. '
                  'Gleicher Name heißt nicht gleiche Person.',
                  style: TextStyle(
                      color: Colors.white54, fontSize: 12.5, height: 1.4),
                ),
                if (entity.imagePage != null)
                  TextButton(
                    onPressed: () => onOpen(entity.imagePage!),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white54,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 36),
                    ),
                    child: const Text('Bild: Wikimedia Commons',
                        style: TextStyle(fontSize: 12.5)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        labelStyle: TextStyle(
            color: selected ? Colors.black : Colors.white70, fontSize: 14),
        selectedColor: _gold,
        backgroundColor: const Color(0xFF1B1C21),
        side: BorderSide(color: selected ? _gold : Colors.white12),
      ),
    );
  }
}

/// One point: the photographed object on the line, the card beside it.
class _TimelineRow extends StatelessWidget {
  const _TimelineRow(
      {required this.event, required this.last, required this.onOpen});
  final SpurEvent event;
  final bool last;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 44,
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF1B1C21),
                    border: Border.all(color: _line),
                  ),
                  alignment: Alignment.center,
                  child: Icon(_kindIcon[event.kind],
                      size: 28, semanticLabel: spurKindLabel[event.kind]),
                ),
                if (!last) Expanded(child: Container(width: 2, color: _line)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _EventCard(event: event, onOpen: onOpen),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event, required this.onOpen});
  final SpurEvent event;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final span = spurSpan(event);
    return WBPanel(
      world: WBWorld.materie,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [if (span.isNotEmpty) span, spurKindLabel[event.kind]!].join(' · '),
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(event.title,
              style: const TextStyle(
                  color: Colors.white, fontSize: 16, height: 1.35)),
          if (event.detail.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(event.detail,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 14, height: 1.4)),
          ],
          if (event.source.url.isNotEmpty)
            TextButton.icon(
              onPressed: () => onOpen(event.source.url),
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: Text('Beleg: ${event.source.name}'),
              style: TextButton.styleFrom(
                foregroundColor: _gold,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 40),
              ),
            ),
        ],
      ),
    );
  }
}

class _SourcesNote extends StatelessWidget {
  const _SourcesNote({required this.sources});
  final List<SpurSourceState> sources;

  @override
  Widget build(BuildContext context) {
    final failed = sources.where((s) => !s.ok).map((s) => s.name).toList();
    final used = sources
        .where((s) => s.ok && s.count > 0)
        .map((s) => '${s.name} (${s.count})')
        .join(', ');
    return Text(
      [
        if (used.isNotEmpty) 'Quellen: $used.',
        if (failed.isNotEmpty)
          'Gerade nicht erreichbar: ${failed.join(', ')}. Dort kann mehr stehen.',
        'Die Zeitleiste zeigt, was offene Quellen mit Datum führen. Was dort '
            'fehlt, fehlt auch hier. Ein Eintrag ist ein Hinweis, prüf ihn über den Beleg.',
      ].join(' '),
      style: const TextStyle(color: Colors.white54, fontSize: 13, height: 1.45),
    );
  }
}
