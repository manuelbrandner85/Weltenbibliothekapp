// Welcome tour on the very first start: four photographed pages, then the app.

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/intro_content.dart';
import '../../widgets/wb/wb_remote_picture.dart';
import 'whats_new_screen.dart';

const _gold = Color(0xFFDDB43C);
const welcomeSeenKey = 'welcome_tour_v1';

/// Keys the older intros left behind: whoever has one is not new.
const _olderIntroKeys = [
  'coachmarks_seen',
  'onboarding_completed_vorhang',
  'onboarding_completed_ursprung',
];

/// True only for people who have never opened the app before.
Future<bool> shouldShowWelcome() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(welcomeSeenKey) ?? false) return false;
    if (_olderIntroKeys.any((k) => prefs.getBool(k) ?? false)) {
      await prefs.setBool(welcomeSeenKey, true);
      return false;
    }
    return true;
  } catch (_) {
    return false;
  }
}

Future<void> _markWelcomeSeen() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(welcomeSeenKey, true);
  } catch (_) {/* shown again next start, no harm */}
  // New readers get the news inside the tour, not again afterwards.
  await markNewsSeen();
}

class WelcomeTourScreen extends StatefulWidget {
  const WelcomeTourScreen(
      {super.key, required this.onDone, this.startPage = 0});

  final VoidCallback onDone;

  /// Page to open on (used by the survey pictures).
  final int startPage;

  @override
  State<WelcomeTourScreen> createState() => _WelcomeTourScreenState();
}

class _WelcomeTourScreenState extends State<WelcomeTourScreen> {
  late final PageController _pages =
      PageController(initialPage: widget.startPage);
  late int _page = widget.startPage;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _finish() {
    _markWelcomeSeen();
    widget.onDone();
  }

  void _next() {
    if (_page == tourPages.length - 1) {
      _finish();
    } else {
      _pages.nextPage(
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == tourPages.length - 1;
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: const Color(0xFF0B0A09),
      body: Stack(
        children: [
          PageView.builder(
            controller: _pages,
            itemCount: tourPages.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => _TourPageView(page: tourPages[i], index: i),
          ),
          Positioned(
            top: pad.top + 6,
            right: 8,
            child: AnimatedOpacity(
              opacity: last ? 0 : 1,
              duration: const Duration(milliseconds: 200),
              child: TextButton(
                onPressed: last ? null : _finish,
                style: TextButton.styleFrom(foregroundColor: Colors.white70),
                child: const Text('Überspringen'),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: pad.bottom + 20,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < tourPages.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _page ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page ? _gold : Colors.white24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Semantics(
                  label: 'Seite ${_page + 1} von ${tourPages.length}',
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: Colors.black,
                      minimumSize: const Size.fromHeight(54),
                    ),
                    onPressed: _next,
                    child: Text(last ? 'Los geht’s' : 'Weiter',
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TourPageView extends StatelessWidget {
  const _TourPageView({required this.page, required this.index});
  final TourPage page;
  final int index;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final photoH = size.height * 0.56;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: photoH,
          child: Stack(
            fit: StackFit.expand,
            children: [
              WBRemotePicture(
                page.photo,
                width: double.infinity,
                height: photoH,
                fit: BoxFit.cover,
                fallback: Container(color: const Color(0xFF1B1A18)),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x000B0A09), Color(0xFF0B0A09)],
                    stops: [0.55, 1],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 140),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(page.title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        height: 1.2,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Text(page.body,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 16.5, height: 1.5)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
