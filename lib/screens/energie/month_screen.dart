// "Dein Monat": look back at the own diary.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/month_review.dart';
import '../../services/spirit_diary.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_kit.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';

const _months = [
  'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', //
  'September', 'Oktober', 'November', 'Dezember',
];

class MonthScreen extends StatefulWidget {
  const MonthScreen({super.key});

  @override
  State<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends State<MonthScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  List<SpiritDiaryEntry>? _entries;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final entries = await SpiritDiary.load();
      if (mounted) setState(() => _entries = entries);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    final now = DateTime.now();
    final current = _month.year == now.year && _month.month == now.month;
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Dein Monat',
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Monat davor',
              icon: const Icon(Icons.chevron_left),
              onPressed: () => setState(
                  () => _month = DateTime(_month.year, _month.month - 1)),
            ),
            Expanded(
              child: Text(
                '${_months[_month.month - 1]} ${_month.year}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
            IconButton(
              tooltip: 'Monat danach',
              icon: const Icon(Icons.chevron_right),
              onPressed: current
                  ? null
                  : () => setState(
                      () => _month = DateTime(_month.year, _month.month + 1)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_failed)
          WBErrorState(world: WBWorld.energie, onRetry: _load)
        else if (entries == null)
          const SizedBox(height: 200, child: WBLoading(world: WBWorld.energie))
        else
          ..._review(monthReview(entries, _month)),
      ],
    );
  }

  List<Widget> _review(MonthReview m) {
    if (m.entries == 0) {
      return const [
        Text(
          'In diesem Monat steht noch nichts in deinem Tagebuch. Merk dir eine '
          'Karte, einen Traum oder einen Gedanken, dann siehst du hier deinen '
          'Rückblick.',
          style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.45),
        ),
      ];
    }
    return [
      _part(
        'Deine Einträge',
        '${m.entries} ${m.entries == 1 ? 'Eintrag' : 'Einträge'} an '
            '${m.days} ${m.days == 1 ? 'Tag' : 'Tagen'}'
            '${m.dreams == 0 ? '' : ', davon ${m.dreams} '
                '${m.dreams == 1 ? 'Traum' : 'Träume'}'}',
      ),
      if (m.card != null)
        _part('Am häufigsten gezogen', '${m.card} (${m.cardCount} Mal)'),
      if (m.words.isNotEmpty)
        _part('Das hast du oft geschrieben', m.words.join(', ')),
      _part('Eine Frage an dich', m.question),
      const Padding(
        padding: EdgeInsets.only(top: 6),
        child: Text(
          'Gezählt wird nur in deinem Tagebuch, direkt auf deinem Gerät.',
          style: TextStyle(color: Colors.white60, fontSize: 14),
        ),
      ),
    ];
  }

  Widget _part(String title, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: WBPanel(
          world: WBWorld.energie,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.white60, fontSize: 14),
              ),
              const SizedBox(height: 6),
              Text(
                text,
                style: const TextStyle(
                    color: Colors.white, fontSize: 18, height: 1.4),
              ),
            ],
          ),
        ),
      );
}
