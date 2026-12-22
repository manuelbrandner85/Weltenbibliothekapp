// Spirit-Tagebuch: all saved results with date and own note.

import 'package:weltenbibliothek/utils/entwurf.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/spirit_diary.dart';
import '../../widgets/spirit_for_you.dart' show openSpiritTool;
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
  bool onlyHere = false,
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
      onlyHere: onlyHere,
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
    this.onlyHere = false,
  });

  final String title;
  final String note;
  final String? tool;
  final String? result;
  final String? noteId;
  final String? refId;

  /// The note belongs to an entry kept on this phone only.
  final bool onlyHere;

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
          onlyHere: widget.onlyHere,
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
            if (widget.onlyHere) ...[
              const SizedBox(height: 8),
              const Text(
                'Dieser Eintrag liegt nur auf diesem Handy. Deine Notiz dazu '
                'bleibt auch hier und wird nicht mit deinem Konto gesichert.',
                style: TextStyle(color: _inkSoft, fontSize: 13),
              ),
            ],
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
  const SpiritDiaryScreen({super.key, this.laden});

  /// Source of the entries; for pictures and tests.
  final Future<SpiritDiaryLoad> Function()? laden;

  @override
  State<SpiritDiaryScreen> createState() => _SpiritDiaryScreenState();
}

class _SpiritDiaryScreenState extends State<SpiritDiaryScreen> {
  List<SpiritDiaryEntry>? _entries;
  bool _failed = false;
  bool _partly = false;
  String _query = '';
  String? _tool;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final got = await (widget.laden ?? SpiritDiary.loadAll)();
      if (mounted) {
        setState(() {
          _entries = got.entries;
          _partly = got.missing.isNotEmpty;
          _failed = false;
          if (_tool != null && got.entries.every((e) => e.tool != _tool)) {
            _tool = null;
          }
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
      onlyHere: e.nurHier,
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
    try {
      await e.delete();
    } catch (err) {
      debugPrint('Spirit-Tagebuch löschen: $err');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Das Löschen hat nicht geklappt. Versuch es noch '
                'einmal.')));
      }
    }
    if (mounted) _load();
  }

  /// Whole entry with its note and what can be done with it.
  Future<void> _open(SpiritDiaryEntry e) async {
    final open = openSpiritTool;
    final tool = e.werkzeug;
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF16121C),
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * 0.85),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_weekday(e.when)}, ${_date(e.when)}, ${_time(e.when)} Uhr',
                  style: const TextStyle(color: _inkSoft, fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  e.tool,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (e.text.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  PlainText(
                    e.text,
                    style:
                        const TextStyle(color: _ink, fontSize: 16, height: 1.5),
                  ),
                ],
                const SizedBox(height: 14),
                const Text(
                  'Deine Notiz',
                  style: TextStyle(
                    color: _gold,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                PlainText(
                  e.note.isEmpty ? 'Noch keine Notiz.' : e.note,
                  style: TextStyle(
                    color: e.note.isEmpty ? _inkSoft : _ink,
                    fontSize: 16,
                    height: 1.5,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                if (!e.canDelete) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Dieser Eintrag gehört zum Werkzeug '
                    '„${tool ?? e.tool}“ und bleibt dort gespeichert. Löschen '
                    'kannst du ihn dort.',
                    style: const TextStyle(
                        color: _inkSoft, fontSize: 14, height: 1.45),
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _sheetButton(
                        sheet,
                        Icons.edit_note,
                        e.note.isEmpty ? 'Notiz schreiben' : 'Notiz ändern',
                        'note'),
                    if (tool != null && open != null)
                      _sheetButton(
                          sheet, Icons.open_in_new, 'Werkzeug öffnen', 'tool'),
                    if (e.canDelete)
                      _sheetButton(
                          sheet, Icons.delete_outline, 'Löschen', 'delete'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'note':
        await _edit(e);
      case 'tool':
        if (tool != null && open != null) {
          open(context, tool);
        }
      case 'delete':
        await _delete(e);
    }
  }

  Widget _sheetButton(
          BuildContext sheet, IconData icon, String label, String action) =>
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: _ink,
          minimumSize: const Size(0, 48),
          side: const BorderSide(color: Color(0x55BB85FF)),
        ),
        onPressed: () => Navigator.pop(sheet, action),
        icon: Icon(icon, size: 19, color: _gold),
        label: Text(label),
      );

  static String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  static String _time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  static String _weekday(DateTime d) => const [
        'Montag',
        'Dienstag',
        'Mittwoch',
        'Donnerstag',
        'Freitag',
        'Samstag',
        'Sonntag',
      ][d.weekday - 1];

  @override
  Widget build(BuildContext context) {
    final all = _entries;
    final shown =
        all == null ? null : spiritDiaryFilter(all, tool: _tool, query: _query);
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
          if (all != null && all.isNotEmpty) _filters(all),
          if (_partly)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: _inkSoft, size: 18),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Ein Teil konnte nicht geladen werden. Der Rest ist da.',
                      style: TextStyle(color: _inkSoft, fontSize: 14),
                    ),
                  ),
                  TextButton(
                    onPressed: _load,
                    style: TextButton.styleFrom(
                        foregroundColor: _gold, minimumSize: const Size(0, 44)),
                    child: const Text('Neu laden'),
                  ),
                ],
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
                          : _card(shown[i],
                              newDay: i == 0 ||
                                  !_sameDay(shown[i - 1].when, shown[i].when)),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _filters(List<SpiritDiaryEntry> all) {
    final tools = spiritDiaryTools(all);
    Widget chip(String label, int count, String? tool) {
      final selected = _tool == tool;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: WBPressable(
          selected: selected,
          onTap: () => setState(() => _tool = tool),
          child: WBMaterialSurface(
            selected ? WBMaterial.amethystChip : WBMaterial.slateChip,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text.rich(
                TextSpan(
                  text: label,
                  children: [
                    TextSpan(
                      text: '  $count',
                      style: const TextStyle(color: _inkSoft, fontSize: 14),
                    ),
                  ],
                ),
                style: TextStyle(
                  color: _ink,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      child: Row(
        children: [
          chip('Alle', all.length, null),
          for (final t in tools) chip(t.key, t.value, t.key),
        ],
      ),
    );
  }

  Widget _card(SpiritDiaryEntry e, {bool newDay = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (newDay)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
            child: Text(
              '${_weekday(e.when)}, ${_date(e.when)}',
              style: const TextStyle(
                color: _inkSoft,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: WBPressable(
            onTap: () => _open(e),
            label: '${e.tool}, ${_date(e.when)}',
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
                            '${_time(e.when)}  ${e.tool}',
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
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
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
                    if (e.canDelete)
                      IconButton(
                        tooltip: 'Löschen',
                        icon: const Icon(Icons.delete_outline,
                            color: _inkSoft, size: 20),
                        onPressed: () => _delete(e),
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.fromLTRB(8, 2, 10, 0),
                        child: Icon(Icons.chevron_right,
                            color: _inkSoft, size: 20),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
