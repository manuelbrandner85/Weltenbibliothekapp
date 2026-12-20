// Manipulations-Detektor: paste a text or pick a screenshot, see the
// pressure techniques marked in place, and go to the lesson that protects.

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/lehre/lehre.dart';
import '../../data/lehre/lehre_katalog.dart';
import '../../services/manipulation_ai_service.dart';
import '../../services/manipulation_detector.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/betrug_hilfe.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../shared/lehre_screens.dart';
import 'quellen_muster_screen.dart';

const _gold = Color(0xFFEBBE3A);

/// One color per technique, the same in the text and in its card.
const _markColors = [
  Color(0xFFE0A93B), // amber
  Color(0xFFE5675C), // coral
  Color(0xFF6FB3E0), // sky
  Color(0xFFB98AE0), // lilac
  Color(0xFF6CC79A), // jade
  Color(0xFFE08AB4), // rose
];

Color colorOf(Technique t) =>
    _markColors[techniques.indexOf(t) % _markColors.length];

/// Text the "Beispiel" button fills in, so the tool can be tried at once.
const detectorExample =
    'Herzlichen Glückwunsch! Sie wurden als besonderer Kunde ausgewählt. '
    'Nur noch heute: Ihr Gratis-Gutschein über 500 € wartet. Experten '
    'bestätigen: Tausende Kunden haben schon zugegriffen. Nur noch 3 Plätze '
    'frei! Bestätigen Sie sofort Ihre Kontodaten, sonst wird Ihr Konto '
    'gesperrt.';

class ManipulationDetectorScreen extends StatefulWidget {
  const ManipulationDetectorScreen({super.key, this.initialText, this.service});

  /// Text to check right away (used by the survey pictures).
  final String? initialText;
  final ManipulationAiService? service;

  @override
  State<ManipulationDetectorScreen> createState() =>
      _ManipulationDetectorScreenState();
}

class _ManipulationDetectorScreenState
    extends State<ManipulationDetectorScreen> {
  final _input = TextEditingController();
  late final ManipulationAiService _ai =
      widget.service ?? ManipulationAiService();
  DetectorResult? _result;
  bool _aiBusy = false;
  bool _aiDone = false;
  bool _ocrBusy = false;
  String? _message;

  /// Something left the phone during this visit (screenshot or AI look).
  bool _sent = false;

  /// The reader agreed to send this visit; asked once.
  bool _agreed = false;

  Future<bool> _askToSend(String what) async {
    if (_agreed) return true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF1B1C21),
        title: const Text('Einmal an unseren Server senden?',
            style: TextStyle(color: Colors.white)),
        content: Text(
          '$what geht einmal an unseren Server bei Cloudflare und wird dort '
          'von Cloudflares eigener KI gelesen. Andere Anbieter bekommen '
          'nichts, gespeichert wird nichts. Schick keine Passwörter, '
          'Kontonummern oder Gesundheitsdaten mit.',
          style: const TextStyle(color: Colors.white70, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: _gold, foregroundColor: Colors.black),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Senden'),
          ),
        ],
      ),
    );
    if (ok == true) _agreed = true;
    return ok == true;
  }

  @override
  void initState() {
    super.initState();
    final t = widget.initialText;
    if (t != null && t.isNotEmpty) {
      _input.text = t;
      _result = detectManipulation(t);
    }
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _check() {
    final text = _input.text.trim();
    FocusScope.of(context).unfocus();
    if (text.length < 10) {
      setState(() {
        _result = null;
        _message = 'Bitte füge einen etwas längeren Text ein.';
      });
      return;
    }
    setState(() {
      _result = detectManipulation(text);
      _aiDone = false;
      _message = null;
    });
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final t = data?.text?.trim() ?? '';
    if (t.isEmpty) {
      setState(() => _message = 'In der Zwischenablage ist kein Text.');
      return;
    }
    _input.text = t;
    _check();
  }

  Future<void> _screenshot() async {
    final XFile? pick;
    try {
      pick = await ImagePicker().pickImage(
          source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
    } catch (_) {
      setState(() => _message = 'Die Bilder konnten nicht geöffnet werden.');
      return;
    }
    if (pick == null || !mounted) return;
    if (!await _askToSend('Das Bild')) return;
    setState(() {
      _sent = true;
      _ocrBusy = true;
      _message = null;
    });
    try {
      final text = await _ai.screenshotText(await pick.readAsBytes());
      if (!mounted) return;
      if (text.isEmpty) {
        setState(() => _message = 'Auf dem Bild war kein Text zu lesen.');
      } else {
        _input.text = text;
        _check();
      }
    } on DetectorNetError catch (e) {
      if (mounted) setState(() => _message = e.message);
    } finally {
      if (mounted) setState(() => _ocrBusy = false);
    }
  }

  Future<void> _secondLook() async {
    final r = _result;
    if (r == null) return;
    if (!await _askToSend('Der Text')) return;
    setState(() {
      _sent = true;
      _aiBusy = true;
      _message = null;
    });
    try {
      final raw = await _ai.secondLook(r.text);
      // Meanwhile another text was checked: this answer is not about it.
      if (!mounted || !identical(_result, r)) return;
      final ai = aiFindings(r.text, raw);
      setState(() {
        _result = r.withAi(ai);
        _aiDone = true;
        if (ai.isEmpty) {
          _message = 'Die KI hat nichts Weiteres gefunden.';
        }
      });
    } on DetectorNetError catch (e) {
      if (mounted && identical(_result, r)) {
        setState(() => _message = e.message);
      }
    } finally {
      if (mounted) setState(() => _aiBusy = false);
    }
  }

  void _openLesson(LessonLink l) {
    final lehre = alleLehren.firstWhere((x) => x.id == l.lehreId);
    final world = WBWorld.values.firstWhere((w) => w.name == lehre.world,
        orElse: () => WBWorld.vorhang);
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            LektionScreen(world: world, lehre: lehre, index: l.index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Manipulations-Detektor',
      children: [
        const Text(
          'Füge eine Werbung, eine Rede oder eine Nachricht ein. Der Detektor '
          'markiert typische Druckmittel und zeigt dir, wie du dich schützt.',
          style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.45),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _input,
          minLines: 5,
          maxLines: 12,
          maxLength: maxDetectorText,
          style:
              const TextStyle(color: Colors.white, fontSize: 16, height: 1.4),
          decoration: InputDecoration(
            hintText: 'Text hier einfügen …',
            hintStyle: const TextStyle(color: Colors.white60),
            filled: true,
            fillColor: const Color(0xFF15161A),
            counterStyle: const TextStyle(color: Colors.white60),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.white12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.white12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _gold),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _SmallButton(
              icon: Icons.copy_rounded,
              label: 'Einfügen',
              onTap: _paste,
            ),
            _SmallButton(
              icon: Icons.image_outlined,
              label: _ocrBusy ? 'Lese Bild …' : 'Bildschirmfoto',
              onTap: _ocrBusy ? null : _screenshot,
            ),
            _SmallButton(
              icon: Icons.lightbulb_outline_rounded,
              label: 'Beispiel',
              onTap: () {
                _input.text = detectorExample;
                _check();
              },
            ),
          ],
        ),
        const SizedBox(height: 14),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _gold,
            foregroundColor: Colors.black,
            minimumSize: const Size.fromHeight(52),
          ),
          onPressed: _check,
          child: const Text('Prüfen', style: TextStyle(fontSize: 17)),
        ),
        if (_message != null) ...[
          const SizedBox(height: 12),
          Text(_message!,
              style: const TextStyle(color: Colors.white70, fontSize: 15)),
        ],
        if (r != null) ...[
          const SizedBox(height: 22),
          _LevelBanner(result: r),
          const SizedBox(height: 14),
          if (r.betrug) ...[
            const WBPanel(world: WBWorld.vorhang, child: BetrugHilfe()),
            const SizedBox(height: 14),
          ],
          if (r.findings.isNotEmpty) _MarkedText(result: r),
          const SizedBox(height: 14),
          for (final f in r.findings) ...[
            _FindingCard(finding: f, text: r.text, onLesson: _openLesson),
            const SizedBox(height: 12),
          ],
          if (!_aiDone)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: _gold,
                side: const BorderSide(color: _gold),
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: _aiBusy ? null : _secondLook,
              icon: _aiBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.psychology_outlined),
              label: Text(_aiBusy ? 'KI liest mit …' : 'KI-Zweitblick'),
            ),
          if (!_aiDone) ...[
            const SizedBox(height: 6),
            const Text(
              'Für den Zweitblick geht der Text einmal an unseren Server bei '
              'Cloudflare. Vorher fragen wir dich.',
              style:
                  TextStyle(color: Colors.white60, fontSize: 13, height: 1.4),
            ),
          ],
          const SizedBox(height: 14),
          QuelleZaehlenKarte(
            key: ValueKey(r.text),
            techniken: [for (final f in r.findings) f.technique.id],
          ),
          const SizedBox(height: 18),
          Text(
            'Ein Treffer ist ein Hinweis, kein Beweis. Auch ehrliche Menschen '
            'sagen „sofort“ oder „Experten“. Entscheidend ist, ob du dich '
            'gedrängt fühlst. '
            '${_sent ? 'Gesendetes wurde nur gelesen, nicht gespeichert.' : 'Die Prüfung lief nur auf deinem Handy.'}',
            style: const TextStyle(
                color: Colors.white54, fontSize: 13, height: 1.45),
          ),
        ],
      ],
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({required this.icon, required this.label, this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white24),
        minimumSize: const Size(0, 44),
      ),
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}

class _LevelBanner extends StatelessWidget {
  const _LevelBanner({required this.result});
  final DetectorResult result;

  @override
  Widget build(BuildContext context) {
    final n = result.findings.length;
    final (title, sub, color) = switch (result.level) {
      PressureLevel.none => (
          'Keine typischen Druckmittel gefunden',
          'Lies trotzdem in Ruhe. Nicht jeder Trick hat feste Wörter.',
          const Color(0xFF6CC79A),
        ),
      PressureLevel.some => (
          n == 1 ? 'Ein Druckmittel gefunden' : '$n Druckmittel gefunden',
          'Schau dir die markierten Stellen an, bevor du antwortest.',
          const Color(0xFFE0A93B),
        ),
      PressureLevel.much => (
          'Viel Druck: $n Techniken',
          'Hier wird an mehreren Stellen gedrängt. Nimm dir Zeit.',
          const Color(0xFFE5675C),
        ),
    };
    return Semantics(
      liveRegion: true,
      child: WBPanel(
        world: WBWorld.vorhang,
        child: Row(
          children: [
            Container(
              width: 12,
              height: 48,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(sub,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 14, height: 1.35)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The text with each found place underlaid in its technique's color.
class _MarkedText extends StatelessWidget {
  const _MarkedText({required this.result});
  final DetectorResult result;

  @override
  Widget build(BuildContext context) {
    final text = result.text;
    final spans = <TextSpan>[];
    var at = 0;
    for (final m in result.marks) {
      if (m.hit.start > at)
        spans.add(TextSpan(text: text.substring(at, m.hit.start)));
      final c = colorOf(m.technique);
      spans.add(TextSpan(
        text: text.substring(m.hit.start, m.hit.end),
        semanticsLabel:
            '${text.substring(m.hit.start, m.hit.end)}, ${m.technique.name}',
        style: TextStyle(
          color: Colors.white,
          backgroundColor: c.withValues(alpha: 0.28),
          decoration: TextDecoration.underline,
          decorationColor: c,
          decorationThickness: 2,
        ),
      ));
      at = m.hit.end;
    }
    if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
    return WBPanel(
      world: WBWorld.vorhang,
      child: Text.rich(
        TextSpan(
          style:
              const TextStyle(color: Colors.white70, fontSize: 16, height: 1.6),
          children: spans,
        ),
      ),
    );
  }
}

class _FindingCard extends StatelessWidget {
  const _FindingCard(
      {required this.finding, required this.text, required this.onLesson});
  final Finding finding;
  final String text;
  final void Function(LessonLink) onLesson;

  @override
  Widget build(BuildContext context) {
    final t = finding.technique;
    final c = colorOf(t);
    final n = finding.hits.length;
    final quotes = {
      for (final h in finding.hits.take(4))
        text.substring(h.start, h.end).trim(),
    };
    const body = TextStyle(color: Colors.white70, fontSize: 15, height: 1.45);
    return WBPanel(
      world: WBWorld.vorhang,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(color: c, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(t.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600)),
              ),
              if (finding.fromAi)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    border: Border.all(color: _gold),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('KI',
                      style: TextStyle(color: _gold, fontSize: 12)),
                )
              else
                Text(n == 1 ? '1 Stelle' : '$n Stellen',
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final q in quotes)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: c.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.withValues(alpha: 0.5)),
                  ),
                  child: Text('„$q“',
                      style:
                          const TextStyle(color: Colors.white, fontSize: 14)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(t.explain, style: body),
          if (finding.reason != null) ...[
            const SizedBox(height: 8),
            Text('KI: ${finding.reason}',
                style: body.copyWith(fontStyle: FontStyle.italic)),
          ],
          const SizedBox(height: 10),
          Text('So schützt du dich',
              style: TextStyle(
                  color: c, fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(t.protect, style: body),
          const SizedBox(height: 6),
          Text('Du kannst sagen: „${t.answer}“',
              style: body.copyWith(color: Colors.white)),
          const SizedBox(height: 8),
          for (final l in t.lessons)
            _LessonButton(link: l, onTap: () => onLesson(l)),
        ],
      ),
    );
  }
}

class _LessonButton extends StatelessWidget {
  const _LessonButton({required this.link, required this.onTap});
  final LessonLink link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Lehre lehre = alleLehren.firstWhere((x) => x.id == link.lehreId);
    final title = lehre.lessons[link.index].title;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            const Icon(Icons.menu_book_rounded, color: _gold, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Lektion: $title',
                  style: const TextStyle(color: _gold, fontSize: 15)),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white38),
          ],
        ),
      ),
    );
  }
}
