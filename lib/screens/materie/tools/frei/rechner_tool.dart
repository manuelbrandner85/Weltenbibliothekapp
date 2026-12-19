// Calculator on the device instead of WolframAlpha (Weltenbibliothek 7.0,
// item 10). See services/frei/rechner.dart for what it understands.

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../../services/frei/rechner.dart';
import 'frei_ui.dart';

class RechnerTool extends StatefulWidget {
  const RechnerTool({super.key, this.query});
  final String? query;

  @override
  State<RechnerTool> createState() => _RechnerToolState();
}

class _Zeile {
  const _Zeile(this.eingabe, this.ergebnis);
  final String eingabe;
  final String ergebnis;
}

class _RechnerToolState extends State<RechnerTool> {
  static const _speicher = 'frei_rechner_verlauf';
  final _ctrl = TextEditingController();
  String? _fehler;
  RechenErgebnis? _ergebnis;
  List<_Zeile> _verlauf = [];

  static const _beispiele = [
    '(12,5 + 7) * 3',
    '19 % von 249',
    '80 + 19 %',
    '√2 + 3^4',
    'sin(30) + cos(60)',
    '5 km in Meilen',
    '100 °F in °C',
    '3 Stunden in Minuten',
    '2,5 l in ml',
    '120 km/h in m/s',
  ];

  @override
  void initState() {
    super.initState();
    _laden();
    if (widget.query != null) {
      _ctrl.text = widget.query!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _rechnen();
      });
    }
    _ctrl.addListener(_vorschau);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _laden() async {
    final p = await SharedPreferences.getInstance();
    final roh = p.getStringList(_speicher) ?? const [];
    if (!mounted) return;
    setState(() {
      _verlauf = [
        for (final z in roh)
          if (z.contains('\u0000'))
            _Zeile(z.split('\u0000').first, z.split('\u0000').last),
      ];
    });
  }

  Future<void> _merken(String e, String r) async {
    _verlauf = [_Zeile(e, r), ..._verlauf.where((z) => z.eingabe != e)]
        .take(20)
        .toList();
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_speicher,
        [for (final z in _verlauf) '${z.eingabe}\u0000${z.ergebnis}']);
  }

  /// Live result while typing, without errors popping up mid-word.
  void _vorschau() {
    final t = _ctrl.text.trim();
    if (t.isEmpty) {
      if (_ergebnis != null || _fehler != null) {
        setState(() {
          _ergebnis = null;
          _fehler = null;
        });
      }
      return;
    }
    try {
      final r = rechne(t);
      setState(() {
        _ergebnis = r;
        _fehler = null;
      });
    } on RechenFehler {
      if (_ergebnis != null) setState(() => _ergebnis = null);
    }
  }

  void _rechnen() {
    final t = _ctrl.text.trim();
    try {
      final r = rechne(t);
      setState(() {
        _ergebnis = r;
        _fehler = null;
      });
      _merken(t, r.text);
    } on RechenFehler catch (e) {
      setState(() {
        _ergebnis = null;
        _fehler = e.meldung;
      });
    }
  }

  void _hilfe() => showModalBottomSheet<void>(
        context: context,
        backgroundColor: const Color(0xFF121315),
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Was der Rechner kann',
                    style: TextStyle(
                        color: kFreiText,
                        fontSize: 20,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                const Text(
                  'Rechnen mit + − × ÷ und ^ (hoch), Klammern, Prozent, '
                  'Wurzel (√ oder wurzel), sin, cos, tan in Grad, ln, log, '
                  'abs, runden, Fakultät (5!) und die Zahlen pi und e. '
                  'Komma und Punkt gehen beide.\n\nUmrechnen mit „in“: '
                  '„5 km in Meilen“. Diese Einheiten kennt er:',
                  style: TextStyle(color: kFreiText, fontSize: 15, height: 1.5),
                ),
                const SizedBox(height: 10),
                for (final e in einheitenNachArt().entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('${e.key}: ${e.value.join(', ')}',
                        style: const TextStyle(
                            color: kFreiLeise, fontSize: 14, height: 1.4)),
                  ),
                const SizedBox(height: 6),
                const Text(
                  'Alles rechnet auf deinem Handy. Es geht nichts ins Netz.',
                  style: TextStyle(color: kFreiLeise, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final r = _ergebnis;
    return FreiSeite(
      titel: 'Rechner',
      aktionen: [
        IconButton(
          tooltip: 'Was er kann',
          icon: const Icon(Icons.help_outline, color: kFreiLeise),
          onPressed: _hilfe,
        ),
      ],
      kinder: [
        const FreiErklaerung(
          'Schreib eine Aufgabe, wie du sie sagen würdest. Der Rechner kann '
          'Prozente, Wurzeln, Winkel und rechnet Einheiten um.',
        ),
        FreiKarte(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _ctrl,
                autofocus: widget.query == null,
                style: const TextStyle(color: kFreiText, fontSize: 20),
                decoration: freiFeld('z. B. 19 % von 249',
                    icon: Icons.calculate_outlined),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _rechnen(),
              ),
              const SizedBox(height: 14),
              Semantics(
                liveRegion: true,
                child: GestureDetector(
                  onLongPress: r == null
                      ? null
                      : () {
                          Clipboard.setData(ClipboardData(text: r.text));
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Kopiert')));
                        },
                  child: Text(
                    r == null ? '=' : '= ${r.text}',
                    style: TextStyle(
                        color: r == null ? kFreiLeise : kFreiText,
                        fontSize: 30,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              if (r?.weg != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(r!.weg!,
                      style: const TextStyle(color: kFreiLeise, fontSize: 14)),
                ),
              const SizedBox(height: 12),
              FreiKnopf(
                text: 'Rechnen',
                icon: Icons.calculate_outlined,
                onPressed: _rechnen,
              ),
            ],
          ),
        ),
        if (_fehler != null)
          FreiMeldung(_fehler!, farbe: kFreiWarn, icon: Icons.info_outline),
        const Padding(
          padding: EdgeInsets.fromLTRB(2, 4, 2, 8),
          child: Text('Zum Ausprobieren',
              style: TextStyle(color: kFreiLeise, fontSize: 14)),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final b in _beispiele)
              ActionChip(
                label: Text(b),
                onPressed: () {
                  _ctrl.text = b;
                  _rechnen();
                },
              ),
          ],
        ),
        if (_verlauf.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: Text('Zuletzt gerechnet',
                    style: TextStyle(color: kFreiLeise, fontSize: 14)),
              ),
              TextButton(
                onPressed: () async {
                  setState(() => _verlauf = []);
                  final p = await SharedPreferences.getInstance();
                  await p.remove(_speicher);
                },
                child: const Text('Leeren'),
              ),
            ],
          ),
          for (final z in _verlauf)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(z.eingabe,
                  style: const TextStyle(color: kFreiText, fontSize: 15)),
              subtitle: Text('= ${z.ergebnis}',
                  style: const TextStyle(color: kFreiLeise, fontSize: 14)),
              onTap: () {
                _ctrl.text = z.eingabe;
                _rechnen();
              },
            ),
        ],
      ],
    );
  }
}
