import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/intel/intel_list_screen.dart';
import '../../../widgets/materie/osint_source_banner.dart' show OsintSource;

// ─────────────────────────────────────────────────────────────────────────────
// Lobby radar & leaks search (open feeds, key-free). Despite the folder
// these are Materie tools: every entry point (Materie home "Verflechtungen",
// Materie app search, research timeline) lives in Materie, so they keep the
// Materie world and palette on purpose.
// ─────────────────────────────────────────────────────────────────────────────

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
