// "Macht-Netz": well known companies, banks, authorities, alliances and
// foundations, and what connects them according to Wikidata. As a net or as a
// list, with search and groups. Leadership and founders load live.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/macht_netz.dart';
import '../../services/macht_netz_service.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_turntable.dart';
import '../../widgets/restriction_gate.dart';
import '../../widgets/visualisierung/wb_photo_network.dart';
import '../../widgets/wb/wb_photo_tile.dart';
import '../../widgets/welten/wissen_bausteine.dart';

const _hell = Color(0xFF8FB8FF);
const _grau = TextStyle(color: Colors.white70, fontSize: 14, height: 1.45);

const _farben = <MachtArt, Color>{
  MachtArt.geld: Color(0xFFD9A93F),
  MachtArt.technik: Color(0xFF5C9DFF),
  MachtArt.medien: Color(0xFFE07A5F),
  MachtArt.medizin: Color(0xFF63B78B),
  MachtArt.ruestung: Color(0xFF9AA5B1),
  MachtArt.energie: Color(0xFFC9743B),
  MachtArt.staat: Color(0xFF8C9EFF),
  MachtArt.runden: Color(0xFFB48EAD),
  MachtArt.menschen: Color(0xFFE6D5B8),
};

const _fotos = <MachtArt, String>{
  MachtArt.geld: 'materie_wirtschaft',
  MachtArt.technik: 'materie_ki_detektor',
  MachtArt.medien: 'materie_medien',
  MachtArt.medizin: 'materie_studien',
  MachtArt.ruestung: 'materie_konflikte',
  MachtArt.energie: 'materie_geo',
  MachtArt.staat: 'materie_laender',
  MachtArt.runden: 'materie_netz',
  MachtArt.menschen: 'materie_personen',
};

final _nachId = {for (final o in machtOrte) o.id: o};

class PowerNetworkMapperScreen extends StatefulWidget {
  const PowerNetworkMapperScreen({
    super.key,
    this.service = const MachtNetzService(),
  });

  final MachtNetzService service;

  @override
  State<PowerNetworkMapperScreen> createState() =>
      _PowerNetworkMapperScreenState();
}

class _PowerNetworkMapperScreenState extends State<PowerNetworkMapperScreen> {
  final _suche = TextEditingController();

  /// One group to start with: the whole net is too small to read on a phone.
  MachtArt? _art = MachtArt.medien;

  /// Only this entry and what it is connected with.
  MachtOrt? _umfeld;
  bool _alsListe = false;

  @override
  void dispose() {
    _suche.dispose();
    super.dispose();
  }

  String get _q => _suche.text.trim().toLowerCase();

  List<MachtLink> get _links => [
        for (final l in machtLinks)
          if (_umfeld != null
              ? l.von == _umfeld!.id || l.zu == _umfeld!.id
              : _art == null ||
                  _nachId[l.von]!.art == _art ||
                  _nachId[l.zu]!.art == _art)
            l,
      ];

  List<MachtOrt> get _liste => [
        for (final o in machtOrte)
          if (_q.isNotEmpty
              ? '${o.name} ${o.was}'.toLowerCase().contains(_q)
              : _art == null || o.art == _art)
            o,
      ];

  void _waehle(MachtArt? art) => setState(() {
        _art = art;
        _umfeld = null;
      });

  Future<void> _zeige(MachtOrt ort) async {
    FocusScope.of(context).unfocus();
    final umfeld = await showModalBottomSheet<MachtOrt>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF15161A),
      shape: const WBSlabShape(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => _OrtBlatt(ort: ort, service: widget.service),
    );
    if (umfeld == null || !mounted) return;
    setState(() {
      _umfeld = umfeld;
      _alsListe = false;
      _suche.clear();
    });
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final liste = _alsListe || _q.isNotEmpty;
    return WBScaffold(
      world: WBWorld.materie,
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.materie,
        title: 'Macht-Netz',
        actions: [
          IconButton(
            tooltip: '3D-Globus',
            icon: const Icon(Icons.public_rounded, color: _hell),
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const _GlobeScreen())),
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
          child: Row(children: [
            Expanded(child: _suchfeld()),
            IconButton(
              tooltip: _alsListe ? 'Als Netz zeigen' : 'Als Liste zeigen',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: Icon(_alsListe ? Icons.hub_rounded : Icons.list,
                  color: _hell),
              onPressed: () => setState(() => _alsListe = !_alsListe),
            ),
          ]),
        ),
        if (_q.isEmpty) _gruppen(),
        if (_umfeld != null && !liste) _umfeldZeile(_umfeld!),
        Expanded(child: liste ? _alsText() : _netz()),
        if (!liste)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                'Antippen zeigt mehr. Verbindungen laut Wikidata, Stand '
                '$machtNetzStand. Fehlt eine Linie, steht sie dort nicht.',
                textAlign: TextAlign.center,
                style: _grau.copyWith(fontSize: 13),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _suchfeld() => TextField(
        controller: _suche,
        textInputAction: TextInputAction.search,
        style: const TextStyle(color: Colors.white),
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Firma, Amt oder Mensch',
          hintStyle: const TextStyle(color: Colors.white60),
          prefixIcon: const Icon(Icons.search, color: Colors.white54),
          suffixIcon: _suche.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Suche leeren',
                  icon: const Icon(Icons.close, color: Colors.white54),
                  onPressed: () => setState(_suche.clear),
                ),
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.05),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white12),
          ),
        ),
      );

  Widget _gruppen() {
    Widget chip(String label, MachtArt? art) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            avatar: art == null
                ? null
                : DecoratedBox(
                    decoration: BoxDecoration(
                        color: _farben[art], shape: BoxShape.circle),
                    child: const SizedBox(width: 12, height: 12),
                  ),
            label: Text(label),
            selected: _umfeld == null && _art == art,
            materialTapTargetSize: MaterialTapTargetSize.padded,
            onSelected: (_) => _waehle(art),
          ),
        );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(children: [
        for (final a in MachtArt.values) chip(a.label, a),
        chip('Alle', null),
      ]),
    );
  }

  Widget _umfeldZeile(MachtOrt ort) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
        child: Row(children: [
          Expanded(
            child: Text('Umfeld von ${ort.name}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
          ),
          TextButton(
            style: TextButton.styleFrom(
                foregroundColor: _hell, minimumSize: const Size(48, 48)),
            onPressed: () => setState(() => _umfeld = null),
            child: const Text('Zurück zur Gruppe'),
          ),
        ]),
      );

  Widget _netz() {
    final links = _links;
    final grad = <String, int>{};
    for (final l in links) {
      grad[l.von] = (grad[l.von] ?? 0) + 1;
      grad[l.zu] = (grad[l.zu] ?? 0) + 1;
    }
    final hoechster = grad.values.fold(1, (a, b) => a > b ? a : b);
    return WBPhotoNetwork(
      selectedId: _umfeld?.id,
      nodes: [
        for (final o in machtOrte)
          if (grad[o.id] case final int anzahl)
            WBNetNode(
              id: o.id,
              label: o.name,
              color: _farben[o.art]!,
              fallbackPhoto: wbToolPhoto(_fotos[o.art]!),
              weight: anzahl / hoechster,
            ),
      ],
      edges: [for (final l in links) WBNetEdge(l.von, l.zu)],
      onTap: (id) => _zeige(_nachId[id]!),
    );
  }

  Widget _alsText() {
    final liste = _liste;
    if (liste.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Dazu steht hier nichts. Unter „Tiefer graben“ kannst du zu jedem '
          'Namen weitersuchen.',
          style: _grau,
        ),
      );
    }
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
          16, 4, 16, 24 + MediaQuery.paddingOf(context).bottom),
      itemCount: liste.length,
      separatorBuilder: (_, __) =>
          const Divider(height: 1, color: Colors.white12),
      itemBuilder: (_, i) {
        final o = liste[i];
        final n = linksVon(o.id).length;
        final verbindungen = switch (n) {
          0 => 'keine Verbindung in den Daten',
          1 => '1 Verbindung',
          _ => '$n Verbindungen',
        };
        return InkWell(
          onTap: () => _zeige(o),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(o.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('${o.was} · $verbindungen', style: _grau),
                ]),
          ),
        );
      },
    );
  }
}

/// Everything about one entry. Pops with the entry whose surroundings the
/// net should show.
class _OrtBlatt extends StatefulWidget {
  const _OrtBlatt({required this.ort, required this.service});
  final MachtOrt ort;
  final MachtNetzService service;

  @override
  State<_OrtBlatt> createState() => _OrtBlattState();
}

class _OrtBlattState extends State<_OrtBlatt> {
  late MachtOrt _ort = widget.ort;
  Future<List<MachtDetail>>? _details;

  @override
  void initState() {
    super.initState();
    _lade();
  }

  void _lade() {
    _details = _ort.art == MachtArt.menschen
        ? null
        : (widget.service.details(_ort.id)..ignore());
  }

  void _wechsle(MachtOrt ort) => setState(() {
        _ort = ort;
        _lade();
      });

  Widget _titel(String text) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 4),
        child: Semantics(
          header: true,
          child: Text(text,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700)),
        ),
      );

  Widget _zeile(MachtLink l) {
    final andere = _nachId[l.von == _ort.id ? l.zu : l.von]!;
    return InkWell(
      onTap: () => _wechsle(andere),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(andere.name,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 15, height: 1.35)),
                    Text(bezugText(l, _ort.id), style: _grau),
                  ]),
            ),
            const Icon(Icons.chevron_right, color: Colors.white38, size: 20),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final links = linksVon(_ort.id);
    final details = _details;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85),
        child: SingleChildScrollView(
          key: ValueKey(_ort.id),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Semantics(
              header: true,
              child: Text(_ort.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      height: 1.25,
                      fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 4),
            Text(_ort.was, style: _grau),
            _titel('Verbindungen'),
            if (links.isEmpty)
              const Text(
                'In Wikidata steht keine heutige Verbindung zu einem anderen '
                'Eintrag aus diesem Netz. Das heißt nicht, dass es keine gibt.',
                style: _grau,
              )
            else ...[
              for (final l in links) _zeile(l),
              if (links.any((l) => l.bezug == MachtBezug.anteil)) ...[
                const SizedBox(height: 8),
                const Text(
                  'Fondsgesellschaften wie BlackRock und Vanguard halten '
                  'Anteile meist im Auftrag ihrer Kunden. Anteile ändern '
                  'sich laufend; es zählt das Jahr dahinter.',
                  style: _grau,
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                    foregroundColor: _hell,
                    side: const BorderSide(color: Colors.white24),
                    minimumSize: const Size(48, 48)),
                onPressed: () => Navigator.of(context).pop(_ort),
                child: const Text('Nur dieses Umfeld im Netz zeigen'),
              ),
            ],
            if (details != null) ...[
              _titel('Leitung und Eigentum'),
              FutureBuilder<List<MachtDetail>>(
                key: ValueKey(details),
                future: details,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const WissenLaden('Wird bei Wikidata gesucht …');
                  }
                  final liste = snap.data;
                  if (snap.hasError || liste == null) {
                    return WissenFehler('Wikidata antwortet gerade nicht.',
                        onRetry: () => setState(_lade));
                  }
                  if (liste.isEmpty) {
                    return const Text(
                        'Dazu steht in Wikidata gerade nichts.',
                        style: _grau);
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final d in liste) ...[
                        const SizedBox(height: 8),
                        Text(d.titel, style: _grau),
                        Text(
                          d.namen.join(', ') +
                              (d.weitere > 0
                                  ? ' und ${d.weitere} weitere'
                                  : ''),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 15, height: 1.4),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],
            const SizedBox(height: 12),
            QuelleLink('Wikidata', _ort.quelle),
          ]),
        ),
      ),
    );
  }
}

/// The turning globe, full page.
class _GlobeScreen extends StatelessWidget {
  const _GlobeScreen();

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.materie,
      backgroundColor: const Color(0xFF000004),
      appBar: const WBGlassAppBar(world: WBWorld.materie, title: '3D-Globus'),
      body: const WBTurntableStage(
        atlas: 'assets/models/turntables/globe_materie.webp',
        semanticLabel: '3D-Erdglobus',
        accent: _hell,
      ),
    );
  }
}
