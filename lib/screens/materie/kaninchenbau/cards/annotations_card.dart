/// 💬 COMMUNITY-HINWEISE — Anmerkungen, Beweise, Whistleblower-Beiträge.
///
/// Eingeloggte User können Hinweise pinnen (anonym oder mit Name).
/// Up/Downvotes via thread_annotation_votes.
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/saved_threads_service.dart';
import '../widgets/kb_design.dart';
import '../../../../widgets/wb_empty_text.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

class AnnotationsCard extends StatefulWidget {
  final String topic;
  const AnnotationsCard({super.key, required this.topic});

  @override
  State<AnnotationsCard> createState() => _AnnotationsCardState();
}

class _AnnotationsCardState extends State<AnnotationsCard> {
  final _service = SavedThreadsService.instance;
  List<ThreadAnnotation> _items = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await _service.listAnnotations(widget.topic);
    if (!mounted) return;
    setState(() {
      _items = list;
      _loading = false;
    });
  }

  Future<void> _addDialog() async {
    if (!_service.signedIn) {
      _say('Melde dich an, um einen Hinweis zu schreiben.');
      return;
    }
    final result = await showDialog<_AddResult>(
      context: context,
      builder: (_) => _AddAnnotationDialog(topic: widget.topic),
    );
    if (result != null) await _send(result);
  }

  Future<void> _send(_AddResult result) async {
    final added = await _service.addAnnotation(
      topic: widget.topic,
      body: result.body,
      sourceUrl: result.sourceUrl,
      isAnonymous: result.anonymous,
    );
    if (!mounted) return;
    if (added != null) {
      await _load();
      return;
    }
    // The text is kept for another try.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 12),
        content: const Text('Dein Hinweis wurde nicht gesendet.'),
        action: SnackBarAction(
          label: 'Noch einmal',
          onPressed: () {
            if (mounted) _send(result);
          },
        ),
      ),
    );
  }

  Future<void> _vote(ThreadAnnotation a, int vote) async {
    HapticFeedback.lightImpact();
    final ok = await _service.voteAnnotation(a.id, vote);
    if (!mounted) return;
    if (ok) {
      await _load();
    } else {
      _say(_service.signedIn
          ? 'Deine Stimme wurde nicht gezählt. Bitte versuche es noch einmal.'
          : 'Melde dich an, um abzustimmen.');
    }
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: const Color(0xFFE091EE)),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.forum, color: Color(0xFFE091EE), size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Öffentliche Hinweise',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle,
                    color: Color(0xFFE091EE), size: 22),
                onPressed: _addDialog,
                tooltip: 'Hinweis hinzufügen',
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Alle können lesen, was hier steht. Anonym geht auch.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 14),
          if (_loading)
            const Center(
                child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(strokeWidth: 2),
            ))
          else if (_items.isEmpty)
            _buildEmpty()
          else
            ..._items.map(_buildItem),
        ],
      ),
    );
  }

  Widget _buildEmpty() => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            WBEmptyText(
              'Noch keine Hinweise zu diesem Thema.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _addDialog,
              icon: const Icon(Icons.edit_note, size: 18),
              label: const Text('Ersten Hinweis posten'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE091EE),
                foregroundColor: Colors.black,
              ),
            ),
          ],
        ),
      );

  Widget _buildItem(ThreadAnnotation a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        world: WBWorld.materie,
        borderRadius: BorderRadius.circular(KbDesign.radiusSm),
        color: Colors.white.withValues(alpha: 0.04),
        border: Border.all(
          color: const Color(0xFFE091EE).withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                a.isAnonymous ? Icons.shield : Icons.person,
                size: 13,
                color: a.isAnonymous
                    ? KbDesign.goldAccent
                    : const Color(0xFFE091EE),
              ),
              const SizedBox(width: 4),
              Text(
                a.isAnonymous ? 'Anonym' : 'Mitglied',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _relTime(a.createdAt),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              _voteBadge(a),
            ],
          ),
          const SizedBox(height: 6),
          SelectableText(
            a.body,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          if (a.sourceUrl != null && a.sourceUrl!.isNotEmpty) ...[
            const SizedBox(height: 6),
            InkWell(
              onTap: () async {
                final uri = Uri.tryParse(a.sourceUrl!);
                if (uri != null && await kannOeffnen(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              child: Row(
                children: [
                  Icon(Icons.link,
                      size: 12,
                      color: const Color(0xFFE091EE).withValues(alpha: 0.9)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      a.sourceUrl!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFFE091EE).withValues(alpha: 0.9),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              _voteButton(
                icon: Icons.arrow_upward,
                onTap: () => _vote(a, 1),
              ),
              const SizedBox(width: 8),
              _voteButton(
                icon: Icons.arrow_downward,
                onTap: () => _vote(a, -1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _voteBadge(ThreadAnnotation a) {
    final score = a.score;
    final color = score > 0
        ? const Color(0xFF66BB6A)
        : score < 0
            ? const Color(0xFFEF5350)
            : Colors.white54;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: WBBoxDecoration(
        world: WBWorld.materie,
        borderRadius: BorderRadius.circular(4),
        color: color.withValues(alpha: 0.18),
      ),
      child: Text(
        score >= 0 ? '+$score' : '$score',
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  Widget _voteButton({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
          padding: const EdgeInsets.all(11),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              borderRadius: BorderRadius.circular(6),
              color: Colors.white.withValues(alpha: 0.05),
            ),
            child: Icon(icon, size: 14, color: Colors.white70),
          )),
    );
  }

  String _relTime(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 60) return '${d.inMinutes}m';
    if (d.inHours < 24) return '${d.inHours}h';
    if (d.inDays < 7) return '${d.inDays}d';
    return '${(d.inDays / 7).floor()}w';
  }
}

class _AddResult {
  final String body;
  final String? sourceUrl;
  final bool anonymous;
  _AddResult({required this.body, required this.anonymous, this.sourceUrl});
}

class _AddAnnotationDialog extends StatefulWidget {
  final String topic;
  const _AddAnnotationDialog({required this.topic});

  @override
  State<_AddAnnotationDialog> createState() => _AddAnnotationDialogState();
}

class _AddAnnotationDialogState extends State<_AddAnnotationDialog> {
  final _body = TextEditingController();
  final _src = TextEditingController();
  bool _anon = false;

  @override
  void dispose() {
    _body.dispose();
    _src.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WBAlertDialog(
      backgroundColor: KbDesign.cardSurface,
      title: Row(
        children: [
          Icon(Icons.edit_note, color: const Color(0xFFE091EE)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Hinweis zu "${widget.topic}"',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _body,
              maxLines: 4,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Was möchtest du allen dazu sagen?',
                hintStyle: TextStyle(color: Colors.white60),
                border: WBInsetBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _src,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Quelle/Beleg-URL (optional)',
                hintStyle: TextStyle(color: Colors.white60),
                prefixIcon: Icon(Icons.link, color: Colors.white38),
                border: WBInsetBorder(),
              ),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              dense: true,
              value: _anon,
              onChanged: (v) => setState(() => _anon = v ?? false),
              title: const Text(
                'Anonym posten (Whistleblower-Modus)',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              activeColor: KbDesign.goldAccent,
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        ElevatedButton(
          onPressed: () {
            final b = _body.text.trim();
            if (b.isEmpty) return;
            Navigator.pop(
              context,
              _AddResult(
                body: b,
                sourceUrl: _src.text.trim().isEmpty ? null : _src.text.trim(),
                anonymous: _anon,
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE091EE),
            foregroundColor: Colors.black,
          ),
          child: const Text('Posten'),
        ),
      ],
    );
  }
}
