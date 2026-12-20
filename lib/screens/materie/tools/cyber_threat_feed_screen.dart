import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:xml/xml.dart' as xml;
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/materie/osint_source_banner.dart';
import '../kaninchenbau/services/kb_result.dart';
import '../kaninchenbau/widgets/kb_result_list.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/restriction_gate.dart';
// ─────────────────────────────────────────────────────────────────────────────
// R-X4 — Cyber-Bedrohungs-Feed
// Aktuelle Ransomware-Opfer (ransomware.live) und C2-/Botnet-Server
// (abuse.ch Feodo Tracker). Beide Quellen kostenlos, ohne API-Key.
// ─────────────────────────────────────────────────────────────────────────────

const _kSurface = Color(0xFF0D0D0F);
const _kAccent = Color(0xFF1970FF);
const _kText = Colors.white;
const _kMuted = Color(0xFFB0A0A0);
const _kBorder = Color(0x331970FF);

/// Liest die Opferliste aus dem Feed von ransomware.live.
@visibleForTesting
List<Map<String, dynamic>> parseRansomwareFeed(String body) {
  final title =
      RegExp(r'^\W*(.+?) has just published a new victim\s*:\s*(.+)$');
  Map<String, dynamic> read(xml.XmlElement item) {
    String text(String name) => item.getElement(name)?.innerText.trim() ?? '';
    final m = title.firstMatch(text('title'));
    return {
      'victim': m?[2] ?? text('title'),
      'group': m?[1] ?? '',
      'country': text('category'),
      'published': kbDay(kbFeedDate(text('pubDate'))),
      'description': text('description')
          .replaceAll(RegExp(r'<[^>]*>'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim(),
    };
  }

  return xml.XmlDocument.parse(body).findAllElements('item').map(read).toList();
}

class CyberThreatFeedScreen extends StatefulWidget {
  const CyberThreatFeedScreen({super.key});

  @override
  State<CyberThreatFeedScreen> createState() => _CyberThreatFeedScreenState();
}

class _CyberThreatFeedScreenState extends State<CyberThreatFeedScreen> {
  bool _loading = false;
  int _tab = 0; // 0 = Ransomware, 1 = C2-Server

  List<Map<String, dynamic>> _victims = const [];
  List<Map<String, dynamic>> _c2 = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final results = await Future.wait([
      guardKb(() async => KbResult(parseRansomwareFeed(await kbGetText(
          kbSourceUri('https://www.ransomware.live/rss.xml', always: true),
          seconds: 30)))),
      guardKb(() async => KbResult((await kbGetJson(
              kbSourceUri(
                  'https://feodotracker.abuse.ch/downloads/ipblocklist.json'),
              seconds: 25) as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e)))),
    ]);
    if (!mounted) return;
    setState(() {
      _victims = results[0];
      _c2 = results[1];
      _loading = false;
    });
  }

  String _str(Map<String, dynamic> m, List<String> keys) {
    for (final k in keys) {
      final v = m[k];
      if (v != null && v.toString().trim().isNotEmpty) return v.toString();
    }
    return '';
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.materie,
      backgroundColor: const Color(0xFF070808),
      appBar: WBGlassAppBar(
        world: WBWorld.materie,
        titleWidget: Row(children: const [
          Icon(Icons.gpp_maybe_rounded,
              color: const Color(0xFF1970FF), size: 22),
          SizedBox(width: 8),
          Text('Cyber-Bedrohungen',
              style: TextStyle(color: _kText, fontWeight: FontWeight.bold)),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF1970FF)),
            tooltip: 'Aktualisieren',
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const OsintSourceBanner(
            source: 'Aktuelle Ransomware-Opfer (von den Erpresser-Leak-Seiten '
                'gesammelt) und Command-and-Control-Server bekannter '
                'Botnetze mit Status. Die Opferliste beruht auf Angaben der '
                'Erpresser. Reine Beobachtungsdaten, keine Handlungsempfehlung.',
            accent: _kAccent,
            sources: [
              OsintSource('ransomware.live', 'https://www.ransomware.live'),
              OsintSource('abuse.ch Feodo', 'https://feodotracker.abuse.ch'),
            ],
          ),
          _tabs(),
          const SizedBox(height: 12),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: WBLoading(world: WBWorld.materie),
            )
          else
            KbResultList<Map<String, dynamic>>(
              key: ValueKey(_tab),
              items: _tab == 0 ? _victims : _c2,
              first: 30,
              builder: _tab == 0 ? _victimCard : _c2Card,
              empty: _card(const Text('Keine aktuellen Einträge.',
                  style: TextStyle(color: _kMuted, fontSize: 14))),
            ),
        ]),
      ),
    );
  }

  /// Eine ausgefallene Quelle zählt nicht als 0.
  String _count(List<Object?> items) =>
      _loading || (items is KbResult && items.failed) ? '–' : kbCount(items);

  Widget _tabs() {
    final labels = [
      'Ransomware-Opfer (${_count(_victims)})',
      'C2-Server (${_count(_c2)})'
    ];
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == 0 ? 8 : 0),
              child: GestureDetector(
                onTap: () => setState(() => _tab = i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: WBBoxDecoration(
                    world: WBWorld.materie,
                    color: _tab == i
                        ? _kAccent.withValues(alpha: 0.18)
                        : _kSurface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _tab == i ? _kAccent : _kBorder),
                  ),
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _tab == i ? _kText : _kMuted,
                      fontSize: 14,
                      fontWeight:
                          _tab == i ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _card(Widget child) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          color: _kSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorder),
        ),
        child: child,
      );

  Widget _victimCard(Map<String, dynamic> v) {
    final victim = _str(v, ['victim', 'post_title', 'title']);
    final group = _str(v, ['group', 'group_name']);
    final country = _str(v, ['country']);
    final date = _str(v, ['attackdate', 'discovered', 'published']);
    final activity = _str(v, ['activity', 'sector']);
    final about = _str(v, ['description']);
    return _card(
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
          child: Text(victim.isEmpty ? '(unbenannt)' : victim,
              style: const TextStyle(
                  color: _kText, fontSize: 14, fontWeight: FontWeight.w600)),
        ),
        if (group.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              color: _kAccent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(group,
                style: const TextStyle(
                    color: Color(0xFF1970FF),
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
          ),
      ]),
      const SizedBox(height: 6),
      Text(
        [activity, country, date].where((e) => e.isNotEmpty).join(' · '),
        style: const TextStyle(color: _kMuted, fontSize: 14),
      ),
      if (about.isNotEmpty) ...[
        const SizedBox(height: 6),
        KbExpandableText(about,
            style: const TextStyle(color: _kMuted, fontSize: 14, height: 1.4)),
      ],
    ]));
  }

  Widget _c2Card(Map<String, dynamic> c) {
    final ip = _str(c, ['ip_address', 'ip']);
    final malware = _str(c, ['malware', 'malware_printable']);
    final country = _str(c, ['country']);
    final asName = _str(c, ['as_name']);
    final port = _str(c, ['port']);
    final status = _str(c, ['status']);
    final last = kbDay(DateTime.tryParse(_str(c, ['last_online'])));
    return _card(
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.dns_rounded, color: Color(0xFF1970FF), size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(port.isEmpty ? ip : '$ip:$port',
              style: const TextStyle(
                  color: _kText,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace')),
        ),
        if (malware.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              color: const Color(0xFFFF9800).withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(malware,
                style: const TextStyle(
                    color: Color(0xFFFF9800),
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
          ),
      ]),
      const SizedBox(height: 6),
      Text(
        [
          status,
          if (last.isNotEmpty) 'zuletzt online $last',
          asName,
          country,
        ].where((e) => e.isNotEmpty).join(' · '),
        style: const TextStyle(color: _kMuted, fontSize: 14),
      ),
    ]));
  }
}
