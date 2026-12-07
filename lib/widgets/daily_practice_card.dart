import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'wb/wb_box_decoration.dart';
import 'wb/wb_panel.dart';

/// One small task for the day, the same for everyone.
class DailyPracticeCard extends StatefulWidget {
  final WBWorld world;
  final List<String> practices;

  const DailyPracticeCard({
    super.key,
    required this.world,
    required this.practices,
  });

  /// Vorhang-Standard-Set: Mikro-Übungen aus den Modul-Themen.
  static const List<String> vorhangPractices = [
    'Beobachte heute in einem Gespräch bewusst die Körpersprache deines '
        'Gegenübers: ohne zu bewerten.',
    'Erkenne eine Situation, in der jemand soziale Bewährtheit nutzt, um dich '
        'zu überzeugen.',
    'Formuliere eine Bitte heute als Frage statt als Forderung und beobachte '
        'die Reaktion.',
    'Achte auf deinen eigenen inneren Dialog: welche Annahme triffst du, '
        'ohne sie zu prüfen?',
    'Halte in einer Diskussion bewusst eine Pause, bevor du antwortest.',
    'Identifiziere heute ein Framing in einer Nachricht oder Werbung.',
    'Übe aktives Zuhören: Fasse zusammen, was dein Gegenüber gesagt hat, bevor '
        'du antwortest.',
    'Erkenne einen eigenen Schatten-Anteil, der heute getriggert wurde.',
  ];

  /// Ursprung-Set: Mikro-Übungen aus Bewusstsein, Atem & Wahrnehmung.
  static const List<String> ursprungPractices = [
    'Nimm dir 3 Minuten für bewusste Resonanz-Atmung: 6 Sekunden ein, '
        '6 Sekunden aus.',
    'Schließe die Augen und spüre bewusst deine Energie: wo ist sie '
        'heute am stärksten?',
    'Stelle dir ein Ziel so lebendig vor, als wäre es bereits Realität '
        '(Patterning).',
    'Beobachte heute einen Moment völlig ohne Gedanken: nur Wahrnehmung.',
    'Übe Remote-Wahrnehmung: Beschreibe einen Ort, an dem du nicht bist, '
        'in Eindrücken statt Worten.',
    'Halte kurz inne und frage dich: Bin ich gerade Beobachter oder '
        'Reagierender?',
    'Spüre beim Ausatmen, wie Anspannung den Körper verlässt (Click-Out).',
    'Richte deine Aufmerksamkeit für eine Minute auf die Stille hinter '
        'allen Geräuschen.',
  ];

  @override
  State<DailyPracticeCard> createState() => _DailyPracticeCardState();
}

class _DailyPracticeCardState extends State<DailyPracticeCard> {
  final _now = DateTime.now();
  bool _done = false;

  String get _key => 'daily_practice_${widget.world.name}';
  String get _day => '${_now.year}-${_now.month}-${_now.day}';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _done = p.getString(_key) == _day);
    });
  }

  Future<void> _toggle() async {
    setState(() => _done = !_done);
    final prefs = await SharedPreferences.getInstance();
    _done ? await prefs.setString(_key, _day) : await prefs.remove(_key);
  }

  @override
  Widget build(BuildContext context) {
    final day = _now.difference(DateTime(_now.year)).inDays;
    return WBPanel(
      world: widget.world,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Aufgabe für heute',
            style: TextStyle(color: Colors.white60, fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            widget.practices[day % widget.practices.length],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.5,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _toggle,
              icon: Icon(
                _done
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked,
                size: 20,
              ),
              label: Text(_done ? 'Erledigt' : 'Als erledigt markieren'),
              style: TextButton.styleFrom(
                foregroundColor: context.wb.palette(widget.world).primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
