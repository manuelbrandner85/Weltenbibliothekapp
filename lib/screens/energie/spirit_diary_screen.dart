// Spirit-Tagebuch: all saved results with date and own note.

import 'package:weltenbibliothek/utils/entwurf.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/spirit_diary.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_kit.dart';
import '../../widgets/wb/wb_material_surface.dart';

const _ink = Color(0xFFF3ECE0);
const _inkSoft = Color(0xFFC9BFB0);
const _gold = Color(0xFFBB85FF);

/// Sheet for a diary entry. With [result] the text of the tool can be edited
/// as well. Returns true once saved.
Future<bool> showSpiritNoteSheet(
  BuildContext context, {
  required String title,
  String? tool,
  String? result,
  String note = '',
  String? noteId,
  String? ref,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF16121C),
    showDragHandle: true,
    builder: (_) => _NoteSheet(
      title: title,
      tool: tool,
      result: result,
      note: note,
      noteId: noteId,
      refId: ref,
    ),
  );
  return saved == true;
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({
    required this.title,
    required this.note,
    this.tool,
    this.result,
    this.noteId,
    this.refId,
  });

  final String title;
  final String note;
  final String? tool;
  final String? result;
  final String? noteId;
  final String? refId;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  // Only a new note is kept when the sheet is closed by accident.
  late final _note = EntwurfController(
      widget.noteId == null && widget.refId == null
          ? 'spirit_notiz'
          : 'spirit_notiz_${widget.noteId ?? widget.refId}',
      text: widget.note);
  late final _result = TextEditingController(text: widget.result);
  String? _error;

  @override
  void initState() {
    super.initState();
    _note.laden();
  }

  @override
  void dispose() {
    _note.dispose();
    _result.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final note = _note.text.trim();
    final result = _result.text.trim();
    if (note.isEmpty && result.isEmpty && widget.refId == null) {
      setState(() => _error = 'Schreib zuerst etwas auf.');
      return;
    }
    try {
      if (note.isNotEmpty || widget.noteId != null || widget.refId == null) {
        await SpiritDiary.saveNote(
          noteId: widget.noteId,
          ref: widget.refId,
          tool: widget.tool,
          result: result.isEmpty ? null : result,
          note: note,
        );
      }
      await _note.fertig();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Spirit-Tagebuch: $e');
      if (mounted) {
        setState(() => _error =
            'Das Speichern hat nicht geklappt. Versuch es noch einmal.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              style: const TextStyle(
                color: _ink,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (widget.result != null) ...[
              const SizedBox(height: 14),
              TextField(
                controller: _result,
                minLines: 2,
                maxLines: 7,
                style: const TextStyle(color: _ink, height: 1.4),
                decoration: const InputDecoration(labelText: 'Ergebnis'),
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: _note,
              minLines: 2,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(color: _ink, height: 1.4),
              decoration: const InputDecoration(labelText: 'Deine Notiz'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: Color(0xFFFFB4A9))),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(minimumSize: const Size(0, 50)),
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
  }
}

class SpiritDiaryScreen extends StatefulWidget {
  const SpiritDiaryScreen({super.key});

  @override
  State<SpiritDiaryScreen> createState() => _SpiritDiaryScreenState();
}

class _SpiritDiaryScreenState extends State<SpiritDiaryScreen> {
  List<SpiritDiaryEntry>? _entries;
  bool _failed = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final entries = await SpiritDiary.load();
      if (mounted) {
        setState(() {
          _entries = entries;
          _failed = false;
        });
      }
    } catch (e) {
      debugPrint('Spirit-Tagebuch: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _edit(SpiritDiaryEntry e) async {
    final own = e.noteId == e.id;
    final saved = await showSpiritNoteSheet(
      context,
      title: e.tool,
      tool: own ? e.tool : null,
      result: own && e.text.isNotEmpty ? e.text : null,
      note: e.note,
      noteId: e.noteId,
      ref: own ? null : e.id,
    );
    if (saved) _load();
  }

  Future<void> _delete(SpiritDiaryEntry e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        title: const Text('Eintrag löschen?'),
        content: Text('${e.tool} vom ${_date(e.when)} wird gelöscht.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await e.delete();
    if (mounted) _load();
  }

  static String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  @override
  Widget build(BuildContext context) {
    final all = _entries;
    final shown = _query.trim().isEmpty
        ? all
        : all?.where((e) => e.matches(_query.trim())).toList();
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF0C0A10),
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        title: const Text('Spirit-Tagebuch'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (await showSpiritNoteSheet(context, title: 'Eigener Eintrag')) {
            _load();
          }
        },
        icon: const Icon(Icons.edit),
        label: const Text('Schreiben'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: TextField(
              onChanged: (q) => setState(() => _query = q),
              style: const TextStyle(color: _ink),
              decoration: const InputDecoration(
                hintText: 'Im Tagebuch suchen',
                prefixIcon: Icon(Icons.search, color: _inkSoft),
              ),
            ),
          ),
          Expanded(
            child: shown == null
                ? _failed
                    ? Center(
                        child: TextButton(
                          onPressed: _load,
                          child: const Text(
                              'Das Laden hat nicht geklappt. Noch einmal versuchen'),
                        ),
                      )
                    : const WBLoading(world: WBWorld.energie)
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      itemCount: shown.isEmpty ? 1 : shown.length,
                      itemBuilder: (_, i) => shown.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                all!.isEmpty
                                    ? 'Hier sammelt sich alles, was du in den '
                                        'Werkzeugen speicherst oder mit '
                                        '„Merken“ festhältst. Du kannst auch '
                                        'gleich etwas aufschreiben.'
                                    : 'Dazu steht nichts im Tagebuch.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: _ink, fontSize: 16, height: 1.45),
                              ),
                            )
                          : _card(shown[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _card(SpiritDiaryEntry e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: WBPressable(
        onTap: () => _edit(e),
        child: WBMaterialSurface(
          WBMaterial.slatePanel,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 6, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_date(e.when)}  ${e.tool}',
                        style: const TextStyle(
                          color: _gold,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (e.text.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: PlainText(
                            e.text,
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: _ink, fontSize: 16, height: 1.4),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: PlainText(
                          e.note.isEmpty ? 'Notiz schreiben' : e.note,
                          style: TextStyle(
                            color: e.note.isEmpty ? _inkSoft : _ink,
                            fontSize: 16,
                            height: 1.4,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Löschen',
                  icon: const Icon(Icons.delete_outline,
                      color: _inkSoft, size: 20),
                  onPressed: () => _delete(e),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
