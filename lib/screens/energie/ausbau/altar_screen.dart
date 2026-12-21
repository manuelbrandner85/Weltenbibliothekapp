// The own altar: all altars, a new one, what was lit for, and where the
// custom comes from.

import 'dart:async';
import 'dart:io' if (dart.library.html) '../../../stubs/dart_io_stub.dart';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/altar.dart';
import '../../../services/energie/altar.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_remote_picture.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'altar_szene_screen.dart';
import 'altar_tisch_screen.dart';

class AltarScreen extends StatefulWidget {
  const AltarScreen({super.key, this.jetzt});

  /// Fixed moment for pictures and tests.
  final DateTime? jetzt;

  @override
  State<AltarScreen> createState() => _AltarScreenState();
}

class _AltarScreenState extends State<AltarScreen> {
  List<Altar>? _alle;
  bool _fehler = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    try {
      final l = await AltarBuch.alle();
      if (mounted) {
        setState(() {
          _alle = l;
          _fehler = false;
        });
      }
    } catch (e) {
      debugPrint('Altar: $e');
      if (mounted) setState(() => _fehler = true);
    }
  }

  Future<void> _oeffne(Altar a) async {
    await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
            builder: (_) => AltarTischScreen(a, jetzt: widget.jetzt)));
    await _lade();
  }

  /// Name of an altar, null when cancelled.
  Future<String?> _frageName(String titel, String knopf, String vorher) async {
    final text = TextEditingController(text: vorher);
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(titel),
        content: TextField(
          controller: text,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Mein Altar'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(c, text.text.trim()),
              child: Text(knopf)),
        ],
      ),
    );
    // The dialog still shows the field while it fades away.
    unawaited(
        Future<void>.delayed(const Duration(milliseconds: 600), text.dispose));
    return name == null || name.isNotEmpty ? name : 'Mein Altar';
  }

  Future<void> _neu() async {
    final name = await _frageName('Wie soll er heißen?', 'Anlegen', '');
    if (name == null || !mounted) return;
    final jetzt = DateTime.now();
    final a = Altar(
      id: '${jetzt.microsecondsSinceEpoch}',
      am: jetzt,
      name: name,
      raum: altarRaeume.first.id,
      dinge: altarAnfang(),
    );
    await _speichere(a);
    if (mounted) await _oeffne(a);
  }

  Future<void> _nenneUm(Altar a) async {
    final name = await _frageName('Neuer Name', 'Speichern', a.name);
    if (name == null) return;
    await _speichere(a.mit(name: name));
    await _lade();
  }

  Future<void> _speichere(Altar a) async {
    var ok = false;
    try {
      ok = await AltarBuch.sichere(a);
    } catch (e) {
      debugPrint('Altar: $e');
    }
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Das ließ sich nicht speichern.')));
    }
  }

  Future<void> _loesche(Altar a) async {
    final ja = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('„${a.name}“ löschen?'),
        content: const Text('Der Altar und seine Fotos sind dann weg.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Behalten')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Löschen')),
        ],
      ),
    );
    if (ja != true) return;
    await AltarBuch.loesche(a.id);
    for (final d in a.dinge) {
      if (d.foto.isEmpty || kIsWeb) continue;
      try {
        await File(d.foto).delete();
      } catch (_) {
        // Already gone.
      }
    }
    await _lade();
  }

  @override
  Widget build(BuildContext context) {
    final alle = _alle;
    final anliegen = [
      for (final a in alle ?? const <Altar>[]) ...a.anliegen,
    ]..sort((a, b) => b.am.compareTo(a.am));
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: 'Dein Altar',
        children: [
          LayoutBuilder(
            builder: (context, c) => ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: WBRemotePicture(
                'pages:energie/altar/kopf.webp',
                width: c.maxWidth,
                height: c.maxWidth * .62,
                fit: BoxFit.cover,
                fallback: SizedBox(
                  width: c.maxWidth,
                  height: c.maxWidth * .62,
                  child: const ColoredBox(color: Color(0xFF15161A)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
              'Ein fester Platz für das, was dir wichtig ist. Stell Kerzen, '
              'Steine, Blumen und eigene Fotos auf den Tisch. Das Licht im Raum '
              'folgt der Tageszeit, der Jahreszeit und dem echten Mond.',
              style: geburtText),
          const SizedBox(height: 14),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: geburtAkzent,
              foregroundColor: const Color(0xFF16121C),
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: _neu,
            child: const Text('Neuen Altar anlegen'),
          ),
          const WissenTitel('Deine Altäre'),
          if (_fehler)
            WissenFehler('Deine Altäre ließen sich gerade nicht öffnen.',
                onRetry: _lade)
          else if (alle == null)
            const WissenLaden('Wird geöffnet …')
          else if (alle.isEmpty)
            const Text(
                'Noch ist hier keiner. Leg einen an, ein paar Dinge stehen '
                'dann schon bereit.',
                style: geburtText)
          else
            for (final a in alle) _karte(a),
          if (anliegen.isNotEmpty) ...[
            const WissenTitel('Dafür hast du Kerzen angezündet'),
            for (final a in anliegen.take(20))
              ZeichenZeile(datumLang(a.am), a.text),
          ],
          const SizedBox(height: 14),
          const SpiritForYou(
            meaning: 'Du brauchst nichts zu glauben, damit dir ein solcher '
                'Platz guttut. Er erinnert dich daran, kurz stehen zu bleiben.',
            today: 'Zünde eine Kerze für einen Menschen an, der dir gerade in '
                'den Sinn kommt. Bleib drei Atemzüge lang davor.',
          ),
          const WissenTitel('Altäre zu Hause, früher und heute'),
          for (final (name, text, url) in altarHerkunft) ...[
            Text(name, style: geburtText.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(text, style: geburtText),
            QuelleLink('Wikipedia: ${name.split(',').first}', url),
            const SizedBox(height: 10),
          ],
          const OffenHinweis(
              'Deine Altäre und Fotos bleiben auf diesem Handy. Das Mondlicht '
              'ist für die Mitte des deutschsprachigen Raums gerechnet, Wolken '
              'kennt die App nicht.'),
        ],
      ),
    );
  }

  Widget _karte(Altar a) {
    final n = a.brennen(widget.jetzt ?? DateTime.now());
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: WBPanel(
        world: WBWorld.energie,
        onTap: () => _oeffne(a),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 96,
              height: 96 * altarSeiten,
              child: ExcludeSemantics(
                child: AltarSzene(a, breite: 96, jetzt: widget.jetzt),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.name,
                    style: geburtText.copyWith(fontWeight: FontWeight.w600)),
                Text(
                    n == 0
                        ? altarRaum(a.raum).name
                        : n == 1
                            ? 'Eine Kerze brennt'
                            : '$n Kerzen brennen',
                    style: geburtKlein),
                Row(children: [
                  IconButton(
                    tooltip: 'Umbenennen',
                    onPressed: () => _nenneUm(a),
                    icon:
                        const Icon(Icons.edit, color: Colors.white70, size: 20),
                  ),
                  IconButton(
                    tooltip: 'Altar löschen',
                    onPressed: () => _loesche(a),
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: Colors.white70),
                  ),
                ]),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
