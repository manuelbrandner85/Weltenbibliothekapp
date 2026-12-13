// "Neu in diesem Update": shown once after an update is installed, and any
// time from Einstellungen › Neuigkeiten.

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/neuigkeiten.dart';
import '../../widgets/news/news_item_card.dart';
import '../../widgets/global_search_sheet.dart';
import '../../widgets/wb/wb_box_decoration.dart' show WBScaffold;
import '../../widgets/wb/wb_remote_picture.dart';
import '../energie/jahreslauf/jahreslauf_screen.dart';
import '../energie/mudras_screen.dart';
import '../materie/spurensuche_screen.dart';
import '../shared/notification_center_screen.dart';
import '../ursprung/heilkunde/heilkunde_screen.dart';
import '../vorhang/manipulation_detector_screen.dart';
import '../vorhang/vorhang_symbol_decoder_screen.dart';

const _gold = Color(0xFFEBBE3A);
const newsSeenKey = 'news_seen_id';

/// Screens an item can open with "Ausprobieren".
Widget? newsTargetScreen(String? target) => switch (target) {
      'spurensuche' => const SpurensucheScreen(),
      'detektor' => const ManipulationDetectorScreen(),
      'suche' => WBScaffold(body: const GlobalSearchView()),
      'symbole' => const VorhangSymbolDecoderScreen(),
      'raunaechte' => const JahreslaufScreen(),
      'heilkunde' => const HeilkundeScreen(),
      'mudras' => const MudrasScreen(),
      'nachrichten' => const NotificationCenterScreen(),
      _ => null,
    };

/// True when this build has news the reader has not seen yet.
Future<bool> hasUnseenNews() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(newsSeenKey) != currentNews.id;
  } catch (_) {
    return false;
  }
}

Future<void> markNewsSeen() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(newsSeenKey, currentNews.id);
  } catch (_) {/* shown again next time, no harm */}
}

class WhatsNewScreen extends StatelessWidget {
  const WhatsNewScreen({super.key, this.news, this.onDone});

  /// Defaults to the newest entry of this build.
  final NewsUpdate? news;

  /// Called by "Weiter zur App"; without it the button just closes.
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final n = news ?? currentNews;
    void done() {
      markNewsSeen();
      if (onDone != null) {
        onDone!();
      } else {
        Navigator.of(context).maybePop();
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0C0B0A),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 260,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  WBRemotePicture(
                    'assets/images/tools/intro_neu.webp',
                    width: double.infinity,
                    height: 260,
                    fit: BoxFit.cover,
                    fallback: Container(color: const Color(0xFF1B1A18)),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x330C0B0A), Color(0xFF0C0B0A)],
                        stops: [0.35, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('NEU IN DIESEM UPDATE',
                            style: TextStyle(
                                color: _gold,
                                fontSize: 13,
                                letterSpacing: 1.6,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        Text(n.title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                height: 1.25,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverList.list(
              children: [
                for (final item in n.items)
                  NewsItemCard(
                    item: item,
                    onTry: newsTargetScreen(item.target) == null
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                                builder: (_) =>
                                    newsTargetScreen(item.target)!)),
                  ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _gold,
                  foregroundColor: Colors.black,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: done,
                child: Text(onDone == null ? 'Schließen' : 'Weiter zur App',
                    style: const TextStyle(fontSize: 17)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
