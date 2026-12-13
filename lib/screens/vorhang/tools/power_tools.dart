import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/intel/intel_list_screen.dart';
import '../../../widgets/materie/osint_source_banner.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Tools for Materie and Vorhang. Lobby radar & leaks search (open feeds,
// key-free) plus curated knowledge about power networks.
// ─────────────────────────────────────────────────────────────────────────────

const Color _kGold = Color(0xFFFFDE66);
const Color _kVoSurface = Color(0xFF1A0E10);
const Color _kVoBg = Color(0xFF0B0607);
const Color _kBlue = Color(0xFF7FB0FF);
const Color _kMaSurface = Color(0xFF0F1011);
const Color _kMaBg = Color(0xFF070808);

/// Lobby-Radar — Einfluss von Konzernen/Lobbys auf Politik.
class LobbyRadarScreen extends StatelessWidget {
  const LobbyRadarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return IntelListScreen(
      title: 'Lobby-Radar',
      icon: Icons.account_balance_rounded,
      accent: _kBlue,
      world: WBWorld.materie,
      surface: _kMaSurface,
      background: _kMaBg,
      endpoint: '/api/intel/lobby',
      sourceText: 'Aktuelle Berichte zu Lobbyismus, Parteispenden und '
          'Interessenkonflikten aus offenen Feeds von Redaktionen und Vereinen.',
      sources: const [
        OsintSource('LobbyControl', 'https://www.lobbycontrol.de'),
        OsintSource('netzpolitik.org', 'https://netzpolitik.org'),
        OsintSource('CORRECTIV', 'https://correctiv.org'),
        OsintSource('FragDenStaat', 'https://fragdenstaat.de'),
      ],
      mapper: (e) => IntelRow(
        title: (e['title'] ?? '').toString(),
        subtitle: [
          (e['domain'] ?? '').toString(),
          (e['date'] ?? '').toString(),
        ].where((s) => s.isNotEmpty).join('  -  '),
        icon: Icons.account_balance_rounded,
        badgeColor: _kBlue,
        url: (e['url'] ?? '').toString(),
      ),
    );
  }
}

/// Leaks-Suche — Enthuellungen & Whistleblower in Medien.
class LeaksSearchScreen extends StatelessWidget {
  const LeaksSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return IntelListScreen(
      title: 'Leaks-Suche',
      icon: Icons.lock_open_rounded,
      accent: _kBlue,
      world: WBWorld.materie,
      surface: _kMaSurface,
      background: _kMaBg,
      endpoint: '/api/intel/leaks',
      sourceText: 'Aktuelle Berichte zu Leaks, Hinweisgebern und enthüllten '
          'Dokumenten. ICIJ schreibt auf Englisch. Zum Aktualisieren nach '
          'unten ziehen.',
      sources: const [
        OsintSource('ICIJ', 'https://www.icij.org'),
        OsintSource('Whistleblower-Netzwerk', 'https://whistleblower-net.de'),
        OsintSource('netzpolitik.org', 'https://netzpolitik.org'),
        OsintSource('CORRECTIV', 'https://correctiv.org'),
        OsintSource('FragDenStaat', 'https://fragdenstaat.de'),
      ],
      mapper: (e) => IntelRow(
        title: (e['title'] ?? '').toString(),
        subtitle: [
          (e['domain'] ?? '').toString(),
          (e['date'] ?? '').toString(),
        ].where((s) => s.isNotEmpty).join('  -  '),
        icon: Icons.lock_open_rounded,
        badgeColor: _kBlue,
        url: (e['url'] ?? '').toString(),
      ),
    );
  }
}

// ── Curated knowledge data ───────────────────────────────────────────────────

class _Entry {
  final String title;
  final String tag;
  final String body;
  const _Entry(this.title, this.tag, this.body);
}

const List<_Entry> _powerNetworks = [
  _Entry(
      'Bilderberg-Konferenz',
      'gegr. 1954',
      'Jährliches informelles Treffen von rund 130 Personen aus Politik, '
          'Wirtschaft, Hochfinanz und Medien. Tagungen unterliegen der Chatham-House-Regel '
          '(keine Zitate, keine Beschlüsse öffentlich). Kritiker sehen darin eine '
          'intransparente Einfluss-Plattform, Befürworter ein offenes Diskussionsforum.'),
  _Entry(
      'Trilaterale Kommission',
      'gegr. 1973',
      'Von David Rockefeller mitgegründet. Verbindet Eliten aus Nordamerika, '
          'Europa und Asien-Pazifik zur Förderung enger Zusammenarbeit. '
          'Rund 400 Mitglieder aus Wirtschaft, Politik und Wissenschaft.'),
  _Entry(
      'Council on Foreign Relations',
      'gegr. 1921',
      'Einflussreicher US-Thinktank für Aussenpolitik mit Sitz in New York. '
          'Gibt die Zeitschrift "Foreign Affairs" heraus. Mitglieder sind viele '
          'führende US-Diplomaten, Minister und Konzernchefs.'),
  _Entry(
      'World Economic Forum',
      'gegr. 1971',
      'Stiftung von Klaus Schwab, jährliches Treffen in Davos. Bringt '
          'Staats- und Konzernführung zusammen ("Public-Private-Partnership"). '
          'Prägt Begriffe wie "Great Reset" und "Stakeholder-Kapitalismus".'),
  _Entry(
      'Chatham House (RIIA)',
      'gegr. 1920',
      'Britisches Royal Institute of International Affairs. Namensgeber der '
          '"Chatham-House-Regel" für vertrauliche Gespräche. Eng mit dem '
          'US-CFR verbunden.'),
  _Entry(
      'Atlantik-Brücke',
      'gegr. 1952',
      'Privater deutscher Verein zur Förderung der deutsch-amerikanischen '
          'Beziehungen. Vernetzt Politik, Wirtschaft und Medien transatlantisch.'),
  _Entry(
      'Bohemian Club / Grove',
      'gegr. 1872',
      'Exklusiver US-Männerclub mit jährlichem Treffen im "Bohemian Grove" '
          '(Kalifornien). Teilnehmer aus Politik, Wirtschaft und Kultur. '
          'Bekannt für das ritualisierte "Cremation of Care".'),
];

/// Macht-Netzwerke — kuratierte Wissens-Datenbank einflussreicher Netzwerke.
class PowerNetworksScreen extends StatelessWidget {
  const PowerNetworksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _CuratedListScreen(
      world: WBWorld.materie,
      title: 'Macht-Netzwerke',
      icon: Icons.hub_rounded,
      entries: _powerNetworks,
      banner:
          'Kuratierte Wissens-Datenbank zu real existierenden, einflussreichen '
          'Netzwerken und Organisationen. Sachliche Darstellung - keine '
          'Verschwörungs-Behauptungen. Bilde dir deine eigene Meinung.',
    );
  }
}

/// Shared expandable curated-knowledge list for Vorhang.
class _CuratedListScreen extends StatelessWidget {
  const _CuratedListScreen({
    required this.world,
    required this.title,
    required this.icon,
    required this.entries,
    required this.banner,
  });

  final WBWorld world;
  final String title;
  final IconData icon;
  final List<_Entry> entries;
  final String banner;

  bool get _materie => world == WBWorld.materie;
  Color get _accent => _materie ? _kBlue : _kGold;

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: world,
      backgroundColor: _materie ? _kMaBg : _kVoBg,
      appBar: WBGlassAppBar(
        world: world,
        titleWidget: Row(children: [
          Icon(icon, color: _accent, size: 22),
          const SizedBox(width: 8),
          Text(title,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
        ]),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          OsintSourceBanner(source: banner, accent: _accent, isDemo: true),
          ...entries.map(_card),
        ],
      ),
    );
  }

  Widget _card(_Entry e) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: WBBoxDecoration(
        world: world,
        color: _materie ? _kMaSurface : _kVoSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _accent.withValues(alpha: 0.25)),
      ),
      child: Theme(
        data: ThemeData.dark().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: _accent,
          collapsedIconColor: _accent,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Text(e.title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(e.tag,
                style: TextStyle(
                    color: _accent.withValues(alpha: 0.8), fontSize: 14)),
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(e.body,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 14,
                      height: 1.5)),
            ),
          ],
        ),
      ),
    );
  }
}
