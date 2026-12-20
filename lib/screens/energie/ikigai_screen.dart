// Ikigai: four questions, written down and kept in the diary.

import 'package:weltenbibliothek/utils/entwurf.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/selbst_ergebnisse.dart';
import '../../services/spirit_diary.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../../widgets/restriction_gate.dart';

const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const _klein = TextStyle(color: Colors.white70, fontSize: 14, height: 1.5);

/// Key, question and a hint. The last one is what it all leads to.
const ikigaiFragen = [
  [
    'liebe',
    'Was tust du gern?',
    'Denk an Dinge, bei denen du die Zeit vergisst, auch an ganz kleine.',
  ],
  [
    'koennen',
    'Was kannst du gut?',
    'Wofür fragen dich andere um Rat?',
  ],
  [
    'welt',
    'Was brauchen die Menschen um dich herum?',
    'Wo fehlt etwas in deiner Familie, deiner Straße, deiner Arbeit?',
  ],
  [
    'leben',
    'Was trägt dich durch den Alltag?',
    'Was gibt dir ein Einkommen, einen festen Platz oder Halt?',
  ],
  [
    'satz',
    'Wofür stehst du morgens auf?',
    'Lies deine vier Antworten noch einmal. Was kommt in mehreren vor? '
        'Schreib einen Satz dazu.',
  ],
];

class IkigaiScreen extends StatefulWidget {
  const IkigaiScreen({super.key});

  @override
  State<IkigaiScreen> createState() => _IkigaiScreenState();
}

class _IkigaiScreenState extends State<IkigaiScreen> {
  final _felder = {
    for (final f in ikigaiFragen) f[0]: EntwurfController('ikigai_${f[0]}'),
  };
  bool _laeuft = false;

  @override
  void initState() {
    super.initState();
    _laden();
  }

  /// What was typed last comes first, then the saved sheet.
  Future<void> _laden() async {
    for (final c in _felder.values) {
      await c.laden();
    }
    final alt = await ladeSelbst(ikigaiSchluessel);
    if (!mounted || alt == null) return;
    _felder.forEach((k, c) {
      if (c.text.isEmpty) c.text = alt.werte[k] ?? '';
    });
  }

  @override
  void dispose() {
    for (final c in _felder.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _speichern() async {
    final werte = {
      for (final e in _felder.entries)
        if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim(),
    };
    final melden = ScaffoldMessenger.of(context);
    if (werte.isEmpty) {
      melden.showSnackBar(
          const SnackBar(content: Text('Schreib zuerst eine Antwort auf.')));
      return;
    }
    setState(() => _laeuft = true);
    try {
      await speichereSelbst(ikigaiSchluessel, werte);
      await SpiritDiary.saveNote(
        tool: 'Ikigai',
        result: [
          for (final f in ikigaiFragen)
            if (werte[f[0]] case final antwort?) '${f[1]}\n$antwort',
        ].join('\n\n'),
        note: '',
      );
      melden.showSnackBar(const SnackBar(
          content: Text('Dein Blatt steht jetzt in deinem Tagebuch.')));
    } catch (_) {
      melden.showSnackBar(const SnackBar(
          content: Text('Das Speichern hat nicht geklappt. Versuch es bitte '
              'noch einmal.')));
    } finally {
      if (mounted) setState(() => _laeuft = false);
    }
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) => WBScaffold(
        world: WBWorld.energie,
        backgroundColor: const Color(0xFF080609),
        appBar: const WBGlassAppBar(world: WBWorld.energie, title: 'Ikigai'),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            const Text(
              'Ikigai ist ein japanisches Alltagswort. Es meint das, was das '
              'Leben lebenswert macht. Das kann ein Mensch sein, ein Garten '
              'oder der erste Tee am Morgen. Es muss kein Beruf sein und '
              'nichts Großes.',
              style: _text,
            ),
            for (final (i, f) in ikigaiFragen.indexed) ...[
              WissenTitel(i < 4 ? '${i + 1}. ${f[1]}' : f[1]),
              WBPanel(
                world: WBWorld.energie,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f[2], style: _klein),
                    TextField(
                      controller: _felder[f[0]],
                      minLines: 2,
                      maxLines: 6,
                      style: _text,
                      decoration: const InputDecoration(
                        hintText: 'Schreib, was dir einfällt',
                        hintStyle: TextStyle(color: Colors.white54),
                        border: InputBorder.none,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _laeuft ? null : _speichern,
              child: const Text('Ins Tagebuch speichern'),
            ),
            const SizedBox(height: 12),
            const Text(
              'Du kannst das Blatt jederzeit ändern. Jede Fassung bleibt in '
              'deinem Tagebuch, so siehst du später, was gleich geblieben ist.',
              style: _klein,
            ),
          ],
        ),
      );
}
