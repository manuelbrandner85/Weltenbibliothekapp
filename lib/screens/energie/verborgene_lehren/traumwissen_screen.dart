// Old dream books asked about one's own dream. Pictures are found with a
// checked local word list, every answer names the book and the page.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/verborgene_lehren/traumbilder.dart';
import '../../../services/dream_symbol_matcher.dart';
import '../../../services/group_tools_service.dart';
import '../../../services/user_service.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../shared/erklaert/erklaert_screen.dart' show BildZeile;
import '../../shared/original/original_leser_screen.dart';
import 'lehr_bausteine.dart';

final _index = DreamWordIndex({for (final b in traumBilder) b.id: b.worte});

/// Dream pictures named in [text], in the order of the list.
List<TraumBild> traumBilderIn(String text) {
  final keys = _index.match(text).toSet();
  return [
    for (final b in traumBilder)
      if (keys.contains(b.id)) b,
  ];
}

/// A dream from the diary.
class TagebuchTraum {
  const TagebuchTraum(this.titel, this.text);
  final String titel;
  final String text;
}

/// Own dreams out of the shared dream diary.
Future<List<TagebuchTraum>> ladeEigeneTraeume() async {
  final user = await UserService().getCurrentUser();
  final name = user.username.toLowerCase();
  if (name.isEmpty) return const [];
  final rows = await GroupToolsService().getDreams();
  return [
    for (final r in rows)
      if ('${r['username'] ?? ''}'.toLowerCase() == name ||
          '${r['user_id'] ?? ''}' == 'user_$name')
        TagebuchTraum(
          '${r['dream_title'] ?? r['title'] ?? ''}',
          '${r['description'] ?? r['dream_description'] ?? r['content'] ?? ''}',
        ),
  ];
}

class TraumwissenScreen extends StatefulWidget {
  const TraumwissenScreen({super.key, this.traeume = ladeEigeneTraeume});

  final Future<List<TagebuchTraum>> Function() traeume;

  @override
  State<TraumwissenScreen> createState() => _TraumwissenScreenState();
}

class _TraumwissenScreenState extends State<TraumwissenScreen> {
  final _ctrl = TextEditingController();

  /// Null until something was asked.
  List<TraumBild>? _gefunden;
  bool _alle = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _frage() {
    FocusScope.of(context).unfocus();
    setState(() => _gefunden = traumBilderIn(_ctrl.text));
  }

  Future<void> _ausTagebuch() async {
    final t = await showModalBottomSheet<TagebuchTraum>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF15161A),
      builder: (_) => _TagebuchBlatt(laden: widget.traeume),
    );
    if (t == null || !mounted) return;
    _ctrl.text = [t.titel, t.text].where((s) => s.isNotEmpty).join('. ');
    _frage();
  }

  @override
  Widget build(BuildContext context) {
    final gefunden = _gefunden;
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Traumwissen der Völker',
      children: [
        const Text(
          'Schreib deinen Traum auf. Du siehst, was vier alte Bücher zu den '
          'Bildern darin sagen, mit der Seite zum Nachlesen. Dein Text '
          'bleibt auf dem Handy.',
          style: lehrText,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _ctrl,
          minLines: 3,
          maxLines: 8,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(color: Colors.white, height: 1.4),
          decoration: const InputDecoration(
            labelText: 'Dein Traum',
            hintText: 'Ich stand am Meer und verlor einen Zahn …',
            hintStyle: TextStyle(color: Colors.white38),
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        LehrKnopf('In den alten Büchern nachsehen',
            onTap: _ctrl.text.trim().isEmpty ? null : _frage),
        TextButton(
          style: TextButton.styleFrom(
              foregroundColor: lehrGold, minimumSize: const Size(48, 48)),
          onPressed: _ausTagebuch,
          child: const Text('Aus meinem Traumtagebuch wählen',
              textAlign: TextAlign.center),
        ),
        if (gefunden != null) ...[
          WissenTitel(gefunden.isEmpty
              ? 'Nichts gefunden'
              : gefunden.length == 1
                  ? 'Ein Bild gefunden'
                  : '${gefunden.length} Bilder gefunden'),
          if (gefunden.isEmpty)
            const Text(
              'Zu diesen Worten steht in den vier Büchern nichts, was wir '
              'geprüft haben. Schau unten in die Liste der Bilder.',
              style: lehrText,
            )
          else
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Das sind alte Deutungen und keine Vorhersagen. Die Bücher '
                'widersprechen sich oft.',
                style: lehrSoft,
              ),
            ),
          for (final b in gefunden) _BildKarte(b),
        ],
        const WissenTitel('Ein Traumbild auswählen'),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final b in _alle ? traumBilder : traumBilder.take(12))
              ActionChip(
                materialTapTargetSize: MaterialTapTargetSize.padded,
                backgroundColor: const Color(0xFF15161A),
                side: const BorderSide(color: Colors.white24),
                labelStyle: const TextStyle(color: Colors.white, fontSize: 14),
                label: Text(b.name),
                onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(builder: (_) => TraumBildScreen(bild: b)),
                ),
              ),
          ],
        ),
        if (!_alle)
          TextButton(
            style: TextButton.styleFrom(
                foregroundColor: lehrGold, minimumSize: const Size(48, 48)),
            onPressed: () => setState(() => _alle = true),
            child: Text('Alle ${traumBilder.length} Bilder zeigen'),
          ),
        const WissenTitel('Die alten Bücher'),
        for (final q in traumQuellen)
          BildZeile(
            oben: q.wann,
            titel: q.name,
            unter: q.text,
            bild: q.bild?.datei,
            onTap: () => oeffneOriginal(
                context, WBWorld.energie, q.fund(q.start).werk()),
          ),
        const SizedBox(height: 16),
        const LehrKasten(
          titel: 'Und die Ägypter?',
          text: traumAegypten,
        ),
        QuelleLink(traumAegyptenQuelle.name, traumAegyptenQuelle.url),
        const LehrWeg('Zum Traumtagebuch', 'seite:traumtagebuch'),
      ],
    );
  }
}

/// All old readings of one dream picture.
class TraumBildScreen extends StatelessWidget {
  const TraumBildScreen({super.key, required this.bild});

  final TraumBild bild;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: bild.name,
        children: [
          const Text(
            'Das sind alte Deutungen und keine Vorhersagen. Die Bücher '
            'widersprechen sich oft.',
            style: lehrSoft,
          ),
          const SizedBox(height: 14),
          _BildKarte(bild, titel: false),
        ],
      );
}

class _BildKarte extends StatelessWidget {
  const _BildKarte(this.bild, {this.titel = true});

  final TraumBild bild;
  final bool titel;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: WBPanel(
          world: WBWorld.energie,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (titel)
                Text(bild.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600)),
              for (final d in bild.deutungen) ...[
                const SizedBox(height: 10),
                Text('${d.quelle.name}, ${d.quelle.wann}',
                    style: const TextStyle(color: lehrGold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(d.text, style: lehrText),
                if (d.original.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('„${d.original}“',
                      style: lehrSoft.copyWith(fontStyle: FontStyle.italic)),
                ],
                OriginalKnopf.fund(d.quelle.fund(d.seite), satz: d.original),
              ],
            ],
          ),
        ),
      );
}

class _TagebuchBlatt extends StatefulWidget {
  const _TagebuchBlatt({required this.laden});
  final Future<List<TagebuchTraum>> Function() laden;

  @override
  State<_TagebuchBlatt> createState() => _TagebuchBlattState();
}

class _TagebuchBlattState extends State<_TagebuchBlatt> {
  List<TagebuchTraum>? _liste;
  bool _fehler = false;

  @override
  void initState() {
    super.initState();
    _lade();
  }

  Future<void> _lade() async {
    setState(() => _fehler = false);
    try {
      final l = await widget.laden();
      if (mounted) setState(() => _liste = l);
    } on Object {
      if (mounted) setState(() => _fehler = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final liste = _liste;
    return SafeArea(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          children: [
            const Text('Deine Träume',
                style: TextStyle(color: Colors.white, fontSize: 19)),
            const SizedBox(height: 10),
            if (_fehler)
              WissenFehler('Das Tagebuch ließ sich gerade nicht laden.',
                  onRetry: _lade)
            else if (liste == null)
              const WissenLaden('Ich hole dein Tagebuch …')
            else if (liste.isEmpty)
              const Text('In deinem Traumtagebuch steht noch kein Traum.',
                  style: lehrText)
            else
              for (final t in liste)
                BildZeile(
                  titel: t.titel.isEmpty ? 'Ohne Titel' : t.titel,
                  unter: t.text.length > 90
                      ? '${t.text.substring(0, 90)} …'
                      : t.text,
                  onTap: () => Navigator.pop(context, t),
                ),
          ],
        ),
      ),
    );
  }
}
