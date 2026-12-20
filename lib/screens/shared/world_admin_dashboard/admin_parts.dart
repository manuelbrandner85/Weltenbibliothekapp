// Small shared parts of the admin area: question before a step that cannot be
// undone, search field, "load older" button, form for quiz questions.
// Part of world_admin_dashboard library.
part of '../world_admin_dashboard.dart';

/// Asks before something happens. [danger]: red button.
Future<bool> _askAdmin(
  BuildContext context, {
  required String title,
  required String text,
  String action = 'Löschen',
  bool danger = true,
}) async {
  final sure = await showDialog<bool>(
    context: context,
    builder: (ctx) => WBAlertDialog(
      backgroundColor: const Color(0xFF161311),
      title: Text(title,
          style: const TextStyle(color: Colors.white, fontSize: 18)),
      content: SingleChildScrollView(
        child: Text(text,
            style: const TextStyle(
                color: Colors.white70, fontSize: 15, height: 1.45)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child:
              const Text('Abbrechen', style: TextStyle(color: Colors.white70)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: ElevatedButton.styleFrom(
              backgroundColor: danger ? Colors.red.shade700 : _kAdminBronze,
              foregroundColor: Colors.white),
          child: Text(action),
        ),
      ],
    ),
  );
  return sure == true;
}

/// Shows why something did not work, above an open sheet.
Future<void> _tellAdmin(BuildContext context, String title, String text) =>
    showDialog<void>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF161311),
        title: Text(title,
            style: const TextStyle(color: Colors.white, fontSize: 18)),
        content: Text(text,
            style: const TextStyle(
                color: Colors.white70, fontSize: 15, height: 1.45)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Gut')),
        ],
      ),
    );

/// Asks for a reason (at least three letters). null = cancelled.
Future<String?> _askReason(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
  bool required = true,
}) async {
  final ctrl = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => WBAlertDialog(
        backgroundColor: const Color(0xFF161311),
        title: Text(title,
            style: const TextStyle(color: Colors.white, fontSize: 18)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 15, height: 1.45)),
              const SizedBox(height: 14),
              TextField(
                controller: ctrl,
                maxLength: 200,
                maxLines: 2,
                minLines: 1,
                onChanged: (_) => set(() {}),
                style: const TextStyle(color: Colors.white),
                decoration: _adminField(
                    required ? 'Grund' : 'Grund (darf leer bleiben)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Abbrechen',
                style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: required && ctrl.text.trim().length < 3
                ? null
                : () => Navigator.pop(ctx, ctrl.text.trim()),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white),
            child: Text(action),
          ),
        ],
      ),
    ),
  );
}

InputDecoration _adminField(String label) => InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70, fontSize: 14),
      counterStyle: const TextStyle(color: Colors.white60),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.05),
      border: WBInsetBorder(
          borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
    );

class _AdminSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  const _AdminSearchField(
      {required this.controller, required this.hint, required this.onChanged});

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white60, fontSize: 14),
          prefixIcon: const Icon(Icons.search_rounded, color: Colors.white60),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Leeren',
                  icon: const Icon(Icons.clear_rounded,
                      color: Colors.white60, size: 20),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
          isDense: true,
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.06),
          border: WBInsetBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
        ),
      );
}

class _OlderButton extends StatelessWidget {
  final bool busy;
  final VoidCallback onTap;
  const _OlderButton({required this.busy, required this.onTap});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: TextButton(
          onPressed: busy ? null : onTap,
          style: TextButton.styleFrom(
              foregroundColor: _kAdminGoldBright,
              minimumSize: const Size.fromHeight(48)),
          child: Text(busy ? 'Wird geladen …' : 'Ältere laden'),
        ),
      );
}

/// Questions as a list the form can work with. Text that is no list of
/// questions (old broken rows) starts empty.
List<Map<String, dynamic>> quizQuestions(dynamic raw) {
  var v = raw;
  if (v is String) {
    try {
      v = jsonDecode(v);
    } catch (_) {
      v = null;
    }
  }
  return [
    if (v is List)
      for (final q in v)
        if (q is Map)
          {
            ...Map<String, dynamic>.from(q),
            'options': [
              for (final o
                  in (q['options'] is List ? q['options'] as List : []))
                '$o',
            ],
          },
  ];
}

/// What is still missing, in plain words; null when everything fits. The
/// server checks the same again.
String? quizProblem(List<Map<String, dynamic>> questions) {
  for (var i = 0; i < questions.length; i++) {
    final q = questions[i];
    final options = [for (final o in q['options'] as List) '$o'.trim()];
    final right = _quizSolution(q);
    String? p;
    if ('${q['question'] ?? ''}'.trim().isEmpty) {
      p = 'Der Fragetext fehlt.';
    } else if (options.length < 2) {
      p = 'Es braucht mindestens zwei Antworten.';
    } else if (options.any((o) => o.isEmpty)) {
      p = 'Eine Antwort ist leer.';
    } else if (right < 0 || right >= options.length) {
      p = 'Tippe die richtige Antwort an.';
    }
    if (p != null) return 'Frage ${i + 1}: $p';
  }
  return null;
}

/// Form for quiz questions. Changes [questions] in place.
class _QuizForm extends StatefulWidget {
  final List<Map<String, dynamic>> questions;
  final Color accent, accentBright;
  const _QuizForm(
      {super.key,
      required this.questions,
      required this.accent,
      required this.accentBright});

  @override
  State<_QuizForm> createState() => _QuizFormState();
}

class _QuizFormState extends State<_QuizForm> {
  // Keys stay with their question and answer, so deleting one in the middle
  // does not move the texts of the others.
  final _keys = <Map<String, dynamic>, List<Key>>{};

  List<String> _options(Map<String, dynamic> q) {
    final raw = q['options'];
    if (raw is List<String>) return raw;
    return q['options'] = <String>[
      if (raw is List)
        for (final o in raw) '$o',
    ];
  }

  List<Key> _optionKeys(Map<String, dynamic> q, int n) {
    final k = _keys.putIfAbsent(q, () => []);
    while (k.length < n) {
      k.add(UniqueKey());
    }
    return k;
  }

  Widget _question(int i) {
    final q = widget.questions[i];
    final options = _options(q);
    final keys = _optionKeys(q, options.length);
    final right = _quizSolution(q);
    return Container(
      key: ObjectKey(q),
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(10, 10, 4, 6),
      decoration: WBBoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: TextFormField(
              initialValue: '${q['question'] ?? ''}',
              maxLines: null,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: _adminField('Frage ${i + 1}'),
              onChanged: (v) => q['question'] = v,
            ),
          ),
          IconButton(
            tooltip: 'Frage löschen',
            icon: const Icon(Icons.delete_outline,
                size: 20, color: Colors.white60),
            onPressed: () => setState(() => widget.questions.removeAt(i)),
          ),
        ]),
        const SizedBox(height: 4),
        for (var o = 0; o < options.length; o++)
          Row(key: keys[o], children: [
            Radio<int>(
              value: o,
              groupValue: right,
              activeColor: _kAdminOk,
              onChanged: (v) => setState(() {
                q['correct_index'] = v ?? 0;
                q.remove('answer_index');
              }),
            ),
            Expanded(
              child: TextFormField(
                initialValue: options[o],
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: _adminField(
                    o == right ? 'Richtige Antwort' : 'Antwort ${o + 1}'),
                onChanged: (v) => options[o] = v,
              ),
            ),
            IconButton(
              tooltip: 'Antwort löschen',
              icon: const Icon(Icons.close, size: 18, color: Colors.white60),
              onPressed: options.length <= 2
                  ? null
                  : () => setState(() {
                        options.removeAt(o);
                        keys.removeAt(o);
                        q.remove('answer_index');
                        q['correct_index'] =
                            right == o ? -1 : (right > o ? right - 1 : right);
                      }),
            ),
          ]),
        if (options.length < 6)
          TextButton(
            onPressed: () => setState(() => options.add('')),
            style: TextButton.styleFrom(foregroundColor: widget.accentBright),
            child: const Text('Weitere Antwort'),
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: WBBoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: widget.accent.withValues(alpha: 0.25)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Quizfragen (${widget.questions.length})',
              style: TextStyle(
                  color: widget.accentBright,
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
          const Text('Der grüne Punkt steht bei der richtigen Antwort.',
              style: TextStyle(color: Colors.white70, fontSize: 13)),
          for (var i = 0; i < widget.questions.length; i++) _question(i),
          TextButton.icon(
            onPressed: () => setState(() => widget.questions.add({
                  'question': '',
                  'options': <String>['', '', '', ''],
                  'correct_index': 0,
                })),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Neue Frage'),
            style: TextButton.styleFrom(
                foregroundColor: widget.accentBright,
                minimumSize: const Size(0, 46)),
          ),
        ]),
      );
}
