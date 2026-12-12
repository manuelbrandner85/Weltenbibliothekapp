// The day in Energie: tarot card, mantra, moon, sun and the number of the day.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/moon_day_advice.dart';
import '../../data/tarot_sentences.dart';
import '../../services/device_location_service.dart';
import '../../services/free_api_service.dart';
import '../../services/moon_calculator.dart';
import '../../services/spirit_day.dart';
import '../../services/storage_service.dart';
import '../../widgets/daily_mantra_banner.dart';
import '../../widgets/energie/uebung_tag_karte.dart';
import '../../widgets/daily_path_widget.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_tarot_card.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'calculators/tarot_lexicon_screen.dart';
import 'deine_muster_screen.dart';
import 'month_screen.dart';
import 'spirit_diary_screen.dart';

const _world = WBWorld.energie;
const _soft = TextStyle(color: Colors.white60, fontSize: 14);
const _text = TextStyle(color: Colors.white70, fontSize: 16, height: 1.45);
const _heading = TextStyle(
  color: Colors.white,
  fontSize: 20,
  height: 1.25,
  fontWeight: FontWeight.w600,
);

class EnergieDayScreen extends StatefulWidget {
  const EnergieDayScreen({super.key});

  @override
  State<EnergieDayScreen> createState() => _EnergieDayScreenState();
}

class _EnergieDayScreenState extends State<EnergieDayScreen> {
  final _api = FreeApiService.instance;
  DailyQuote? _quote;
  SunData? _sun;
  bool _ownPlace = false;
  List<DonkiEvent> _flares = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await Future.wait([_loadQuote(), _loadSun(), _loadFlares()]);
  }

  Future<void> _loadQuote() async {
    final quote = await _api.fetchDailyQuote(
      tags: 'wisdom,inspirational,spirituality',
    );
    if (mounted) setState(() => _quote = quote);
  }

  Future<void> _loadSun() async {
    final place = await DeviceLocationService.instance.getCurrent();
    final sun = place == null
        ? await _api.fetchSunriseSunset()
        : await _api.fetchSunriseSunset(lat: place.lat, lng: place.lng);
    if (!mounted) return;
    setState(() {
      _sun = sun;
      _ownPlace = place != null;
    });
  }

  Future<void> _loadFlares() async {
    final flares = await _api.fetchDonkiEvents(daysBack: 7);
    if (mounted) setState(() => _flares = flares);
  }

  void _go(Widget screen) =>
      Navigator.push<void>(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final accent = context.wb.palette(_world).primary;
    final quote = _quote;
    return WBSubPage(
      world: _world,
      title: 'Dein Tag',
      onRefresh: _load,
      children: [
        _card(),
        const SizedBox(height: 14),
        const DailyMantraBanner(),
        _sky(),
        const SizedBox(height: 14),
        _number(accent),
        const SizedBox(height: 14),
        const UebungTagKarte(),
        if (quote != null && quote.content.isNotEmpty) ...[
          const SizedBox(height: 14),
          WBPanel(
            world: _world,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('„${quote.content}“', style: _text),
                const SizedBox(height: 6),
                Text(quote.author, style: _soft),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        const DailyPathWidget(world: _world),
        const SizedBox(height: 20),
        WBLinkRow(
          accent: accent,
          link: WBTodayLink(
            icon: Icons.menu_book_outlined,
            label: 'Dein Tagebuch',
            sub: 'Deine letzten Legungen und Berechnungen',
            onTap: () => _go(const SpiritDiaryScreen()),
          ),
        ),
        WBLinkRow(
          accent: accent,
          link: WBTodayLink(
            icon: Icons.insights,
            label: 'Deine Muster',
            sub: 'Was in deinen Ergebnissen immer wiederkehrt',
            onTap: () => _go(const DeineMusterScreen()),
          ),
        ),
        WBLinkRow(
          accent: accent,
          link: WBTodayLink(
            icon: Icons.event,
            label: 'Dein Monat',
            sub: 'Rückblick aus deinem Tagebuch',
            onTap: () => _go(const MonthScreen()),
          ),
        ),
      ],
    );
  }

  /// The card of the day, shared with the tarot tool.
  Widget _card() {
    final card = spiritDayCard();
    Future<void> draw() async {
      await drawSpiritDayCard();
      if (mounted) setState(() {});
    }

    return WBPanel(
      world: _world,
      onTap: card == null ? draw : () => _go(const TarotLexiconScreen()),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WBTarotCard(
            card?.fullId ?? 'back',
            height: 150,
            semanticLabel: card?.name ?? 'Verdeckte Karte',
            fallback: const Center(
              child: Icon(Icons.style_outlined, color: Colors.white38),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Deine Tageskarte', style: _soft),
                const SizedBox(height: 4),
                Text(card?.name ?? 'Noch verdeckt', style: _heading),
                const SizedBox(height: 6),
                Text(
                  card == null
                      ? 'Tippe, um deine Karte für heute zu ziehen.'
                      : '${card.sentence()}\n\n${card.step}',
                  style: _text,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sky() {
    final moon = calculateMoonSnapshot(DateTime.now().toUtc());
    final advice = moonDayAdvice(moon.phaseAngle);
    final sun = _sun;
    final length = sun?.dayLength;
    return WBPanel(
      world: _world,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Mond und Sonne', style: _soft),
          const SizedBox(height: 4),
          Text(moon.phaseLabel, style: _heading),
          const SizedBox(height: 6),
          Text(
            'Zu ${(moon.illumination * 100).round()} % beleuchtet, im Zeichen '
            '${moon.moonSignName}. ${advice.hint} Dazu passen ${advice.tools}.',
            style: _text,
          ),
          if (sun?.sunrise != null && sun?.sunset != null) ...[
            const SizedBox(height: 10),
            Text(
              'Sonne ${_ownPlace ? 'bei dir' : 'in München'} von '
              '${sun!.sunriseFormatted} bis ${sun.sunsetFormatted} Uhr'
              '${length == null ? '' : ', ${length.inHours} Stunden '
                  '${length.inMinutes % 60} Minuten Tageslicht'}.',
              style: _text,
            ),
          ],
          if (_flares.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              _flares.length == 1
                  ? 'Die NASA hat in den letzten sieben Tagen ein Ereignis auf '
                      'der Sonne gemeldet.'
                  : 'Die NASA hat in den letzten sieben Tagen ${_flares.length} '
                      'Ereignisse auf der Sonne gemeldet.',
              style: _text,
            ),
          ],
        ],
      ),
    );
  }

  Widget _number(Color accent) {
    final number =
        spiritDayNumber(StorageService().getEnergieProfile(), DateTime.now());
    if (number == null) {
      return const WBPanel(
        world: _world,
        child: Text(
          'Trag dein Geburtsdatum in dein Profil ein, dann steht hier deine '
          'persönliche Tageszahl.',
          style: _text,
        ),
      );
    }
    final title = spiritDayTexts[number - 1];
    final detail = spiritDaySteps[number - 1];
    return WBPanel(
      world: _world,
      padding: const EdgeInsets.fromLTRB(18, 14, 8, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: Text('Deine Tageszahl', style: _soft)),
              IconButton(
                tooltip: 'Deinen Tag teilen',
                icon: Icon(Icons.ios_share_rounded, color: accent, size: 20),
                onPressed: () => _share(number, title, detail),
              ),
            ],
          ),
          Text('$number. $title', style: _heading),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Text(detail, style: _text),
          ),
        ],
      ),
    );
  }

  void _share(int number, String title, String detail) {
    final moon = calculateMoonSnapshot(DateTime.now().toUtc());
    final quote = _quote;
    Share.share(
      [
        'Meine Tageszahl: $number. $title',
        detail,
        '${moon.phaseLabel}, zu ${(moon.illumination * 100).round()} % '
            'beleuchtet',
        if (quote != null) '„${quote.content}“ ${quote.author}',
        'Weltenbibliothek',
      ].join('\n\n'),
      subject: 'Mein Tag',
    );
  }
}
