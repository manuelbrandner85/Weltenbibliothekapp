// Admin: create podcast episodes per world and topic, read and edit the AI
// script, let GitHub voice it (Hörprobe first), listen, release per topic,
// withdraw or delete. Users only ever see released episodes.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../services/admin_api_client.dart';
import '../../../services/podcast_service.dart';
import '../podcast/podcast_screen.dart';

const _bg = Color(0xFF0A0907);
const _card = Color(0xFF15110F);
const _field = Color(0xFF1B1714);

const _worldColors = {
  'materie': Color(0xFF1970FF),
  'energie': Color(0xFF9E38FF),
  'vorhang': Color(0xFFEBBE3A),
  'ursprung': Color(0xFF00E9BB),
};

const _statusNames = {
  'entwurf': 'Entwurf',
  'skript': 'Skript bereit',
  'vertonung': 'Wird vertont …',
  'fertig': 'Vertont, nicht freigegeben',
  'freigegeben': 'Freigegeben',
  'zurueckgezogen': 'Zurückgezogen',
  'fehler': 'Fehler',
};

const _speakerInfo = {
  'Lena': 'Frau, um die 35, warm und neugierig',
  'Jonas': 'Mann, um die 40, ruhig und erklärend',
  'Mira': 'Frau, um die 55, sanft und weise',
  'Paul': 'Mann, um die 60, tief und geerdet',
};

const _tones = ['ruhig', 'sachlich', 'spannend', 'warm', 'nachdenklich'];

String _reason(Object e) => e is AdminApiException
    ? e.grund
    : 'Keine Verbindung zum Server. Bitte erneut versuchen.';

/// Preview pictures only: the editor and the form without a backend.
Widget podcastEditorPreview(PodcastEpisode e) =>
    _EpisodeEditor(episode: e, color: _worldColors[e.world] ?? Colors.amber);
Widget podcastNewEpisodePreview(String world) => _NewEpisodePage(
    world: world,
    color: _worldColors[world] ?? Colors.amber,
    knownTopics: const ['Spukorte', 'Rätsel der Welt']);

class PodcastAdminSection extends StatefulWidget {
  final Color accent;

  /// Sample episodes for preview pictures; skips the worker.
  final List<PodcastEpisode>? demo;
  const PodcastAdminSection({super.key, required this.accent, this.demo});

  @override
  State<PodcastAdminSection> createState() => _PodcastAdminSectionState();
}

class _PodcastAdminSectionState extends State<PodcastAdminSection> {
  final _svc = PodcastService.instance;
  String _world = 'vorhang';
  List<PodcastEpisode> _list = [];
  bool _loading = true;
  String? _error;
  Timer? _poll;

  Color get _c => _worldColors[_world] ?? widget.accent;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _load({bool quiet = false}) async {
    if (widget.demo != null) {
      setState(() {
        _list = widget.demo!.where((e) => e.world == _world).toList();
        _loading = false;
      });
      return;
    }
    if (!quiet) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final l = await _svc.adminList(_world);
      if (!mounted) return;
      setState(() {
        _list = l;
        _loading = false;
        _error = null;
      });
      // While GitHub is speaking, look again every 30 seconds.
      _poll?.cancel();
      if (l.any((e) => e.status == 'vertonung')) {
        _poll = Timer(const Duration(seconds: 30), () => _load(quiet: true));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (!quiet) _error = _reason(e);
      });
    }
  }

  Future<void> _create() async {
    final topics = <String>[];
    for (final e in _list) {
      if (!topics.contains(e.topic)) topics.add(e.topic);
    }
    final made = await Navigator.of(context).push<PodcastEpisode>(
        MaterialPageRoute(
            builder: (_) => _NewEpisodePage(
                world: _world, color: _c, knownTopics: topics)));
    if (made == null || !mounted) return;
    await _load(quiet: true);
    if (mounted) _edit(made);
  }

  Future<void> _edit(PodcastEpisode e) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => _EpisodeEditor(episode: e, color: _c)));
    if (mounted) _load(quiet: true);
  }

  @override
  Widget build(BuildContext context) {
    final topics = <String>[];
    for (final e in _list) {
      if (!topics.contains(e.topic)) topics.add(e.topic);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        const Text('Podcast',
            style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        const Text(
            'Folgen je Welt und Thema anlegen. Die KI schreibt das Skript, du '
            'liest und änderst es, GitHub vertont es kostenlos. Nutzer sehen '
            'eine Folge erst nach deiner Freigabe.',
            style: TextStyle(color: Colors.white60, fontSize: 13, height: 1.5)),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final w in podcastWorldNames.keys)
              ChoiceChip(
                label: Text(podcastWorldNames[w]!),
                selected: _world == w,
                showCheckmark: false,
                selectedColor: _worldColors[w],
                backgroundColor: _card,
                labelStyle: TextStyle(
                    color: _world == w ? Colors.black : Colors.white70,
                    fontWeight:
                        _world == w ? FontWeight.w600 : FontWeight.w400),
                side: BorderSide(
                    color: (_worldColors[w] ?? Colors.white)
                        .withValues(alpha: 0.35)),
                onSelected: (_) {
                  setState(() => _world = w);
                  _load();
                },
              ),
          ],
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _create,
          icon: const Icon(Icons.add_rounded),
          label: Text('Neue Folge in ${podcastWorldNames[_world]}'),
          style: FilledButton.styleFrom(
              backgroundColor: _c,
              foregroundColor: Colors.black,
              minimumSize: const Size.fromHeight(48)),
        ),
        const SizedBox(height: 8),
        if (_loading)
          Padding(
            padding: const EdgeInsets.all(40),
            child: Center(
                child: CircularProgressIndicator(color: _c, strokeWidth: 2)),
          )
        else if (_error != null)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70)),
              TextButton(onPressed: _load, child: const Text('Erneut laden')),
            ]),
          )
        else if (_list.isEmpty)
          const Padding(
            padding: EdgeInsets.all(30),
            child: Text('Noch keine Folgen in dieser Welt.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54)),
          )
        else
          for (final t in topics) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 18, 2, 8),
              child: Row(children: [
                Expanded(
                  child: Text(t,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                ),
                Text(
                    '${_list.where((e) => e.topic == t && e.status == 'freigegeben').length} von '
                    '${_list.where((e) => e.topic == t).length} freigegeben',
                    style:
                        const TextStyle(color: Colors.white38, fontSize: 12)),
              ]),
            ),
            for (final e in _list.where((x) => x.topic == t))
              _AdminTile(episode: e, color: _c, onTap: () => _edit(e)),
          ],
      ],
    );
  }
}

class _AdminTile extends StatelessWidget {
  final PodcastEpisode episode;
  final Color color;
  final VoidCallback onTap;
  const _AdminTile(
      {required this.episode, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final e = episode;
    final st = e.status;
    final stColor = st == 'freigegeben'
        ? const Color(0xFF6FCF97)
        : st == 'fehler'
            ? const Color(0xFFEB5757)
            : st == 'vertonung'
                ? color
                : Colors.white54;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Text('${e.episodeNo}',
                  style: TextStyle(
                      color: color, fontSize: 20, fontWeight: FontWeight.w300)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.displayTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Row(children: [
                      if (st == 'vertonung')
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: SizedBox(
                              width: 10,
                              height: 10,
                              child: CircularProgressIndicator(
                                  strokeWidth: 1.5, color: color)),
                        ),
                      Flexible(
                        child: Text(
                            [
                              _statusNames[st] ?? st,
                              if (podcastLength(e.durationSec).isNotEmpty)
                                podcastLength(e.durationSec),
                            ].join(' · '),
                            style: TextStyle(color: stColor, fontSize: 12)),
                      ),
                    ]),
                    if ((e.error ?? '').isNotEmpty && st != 'freigegeben')
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(e.error!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Color(0xFFEB5757), fontSize: 12)),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ]),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// NEW EPISODE
// ═════════════════════════════════════════════════════════════════════════════

class _NewEpisodePage extends StatefulWidget {
  final String world;
  final Color color;
  final List<String> knownTopics;
  const _NewEpisodePage(
      {required this.world, required this.color, required this.knownTopics});

  @override
  State<_NewEpisodePage> createState() => _NewEpisodePageState();
}

class _NewEpisodePageState extends State<_NewEpisodePage> {
  final _topic = TextEditingController();
  final _next = TextEditingController();
  final _link = TextEditingController();
  final _text = TextEditingController();
  String _format = 'gespraech';
  double _minutes = 10;
  String _tone = 'ruhig';
  final List<String> _speakers = ['Lena', 'Jonas'];
  final List<PodcastSource> _sources = [];
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _topic.dispose();
    _next.dispose();
    _link.dispose();
    _text.dispose();
    super.dispose();
  }

  void _addLink() {
    final v = _link.text.trim();
    if (!RegExp(r'^https?://\S{3,}$').hasMatch(v)) {
      setState(() =>
          _error = 'Bitte einen vollständigen Link mit https:// eingeben.');
      return;
    }
    setState(() {
      _sources.add(PodcastSource('link', v, ''));
      _link.clear();
      _error = null;
    });
  }

  void _addText() {
    final v = _text.text.trim();
    if (v.length < 20) {
      setState(() => _error = 'Der Text ist zu kurz für eine Quelle.');
      return;
    }
    final first = v.split('\n').first;
    setState(() {
      _sources.add(PodcastSource('text', v,
          first.length > 80 ? '${first.substring(0, 80)} …' : first));
      _text.clear();
      _error = null;
    });
  }

  Future<void> _submit() async {
    final t = _topic.text.trim();
    if (t.length < 2) {
      setState(() => _error = 'Bitte ein Thema angeben.');
      return;
    }
    if (_speakers.length < 2) {
      setState(() => _error = 'Bitte mindestens zwei Sprecher wählen.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = await PodcastService.instance.adminCreate(
        world: widget.world,
        topic: t,
        format: _format,
        minutes: _minutes.round(),
        tone: _tone,
        speakers: _speakers,
        sources: _sources,
        next: _next.text.trim(),
      );
      if (!mounted) return;
      if (r.warning != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(r.warning!)));
      }
      Navigator.of(context).pop(r.episode);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = _reason(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: Colors.white,
        title: Text('Neue Folge · ${podcastWorldNames[widget.world]}'),
      ),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          children: [
            _label('Thema'),
            _input(_topic, 'z. B. Spukorte in Europa'),
            if (widget.knownTopics.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final t in widget.knownTopics)
                  ActionChip(
                    label: Text(t),
                    backgroundColor: _card,
                    labelStyle:
                        const TextStyle(color: Colors.white70, fontSize: 12),
                    side: BorderSide(color: c.withValues(alpha: 0.3)),
                    onPressed: () => setState(() => _topic.text = t),
                  ),
              ]),
              const SizedBox(height: 4),
              const Text(
                  'Gleiches Thema = nächste Folge der Reihe (mit Rückblick).',
                  style: TextStyle(color: Colors.white38, fontSize: 12)),
            ],
            _label('Format'),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final f in podcastFormatNames.keys)
                _choice(podcastFormatNames[f]!, _format == f,
                    () => setState(() => _format = f)),
            ]),
            _label('Länge: etwa ${_minutes.round()} Minuten'),
            Slider(
              value: _minutes,
              min: 3,
              max: 30,
              divisions: 27,
              activeColor: c,
              label: '${_minutes.round()} Min.',
              onChanged: (v) => setState(() => _minutes = v),
            ),
            _label('Ton'),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final t in _tones)
                _choice(t[0].toUpperCase() + t.substring(1), _tone == t,
                    () => setState(() => _tone = t)),
            ]),
            _label('Sprecher (2 bis 4, die Reihenfolge zählt)'),
            for (final s in _speakerInfo.keys)
              CheckboxListTile(
                value: _speakers.contains(s),
                onChanged: (on) => setState(() {
                  if (on == true && _speakers.length < 4) _speakers.add(s);
                  if (on == false) _speakers.remove(s);
                }),
                activeColor: c,
                checkColor: Colors.black,
                contentPadding: EdgeInsets.zero,
                title: Text(
                    _speakers.contains(s)
                        ? '$s  (${_speakers.indexOf(s) + 1}.)'
                        : s,
                    style: const TextStyle(color: Colors.white)),
                subtitle: Text(_speakerInfo[s]!,
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 12)),
              ),
            _label('Quellen'),
            const Text(
                'Links zu Artikeln oder Texte aus der App einfügen. Die KI hält '
                'sich an diese Quellen; sie erscheinen in den Shownotes.',
                style: TextStyle(
                    color: Colors.white54, fontSize: 12, height: 1.4)),
            const SizedBox(height: 8),
            for (var i = 0; i < _sources.length; i++)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                    _sources[i].isLink
                        ? Icons.link_rounded
                        : Icons.notes_rounded,
                    color: c),
                title: Text(
                    _sources[i].isLink ? _sources[i].value : _sources[i].title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70)),
                trailing: IconButton(
                  tooltip: 'Quelle entfernen',
                  icon: const Icon(Icons.close_rounded, color: Colors.white38),
                  onPressed: () => setState(() => _sources.removeAt(i)),
                ),
              ),
            Row(children: [
              Expanded(child: _input(_link, 'https://…')),
              IconButton(
                  tooltip: 'Link hinzufügen',
                  onPressed: _addLink,
                  icon: Icon(Icons.link_rounded, color: c)),
            ]),
            const SizedBox(height: 8),
            _input(_text, 'oder Text einfügen …', lines: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                  onPressed: _addText,
                  icon: Icon(Icons.add_rounded, color: c),
                  label: Text('Text als Quelle', style: TextStyle(color: c))),
            ),
            _label('Nächste Folge (optional, für den Ausblick)'),
            _input(_next, 'z. B. Spukschlösser in Schottland'),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(_error!,
                    style: const TextStyle(color: Color(0xFFEB5757))),
              ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _busy ? null : _submit,
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.black))
                  : const Icon(Icons.auto_awesome_rounded),
              label: Text(_busy
                  ? 'Die KI schreibt das Skript (bis zu 2 Minuten) …'
                  : 'Skript schreiben lassen'),
              style: FilledButton.styleFrom(
                  backgroundColor: c,
                  foregroundColor: Colors.black,
                  disabledBackgroundColor: c.withValues(alpha: 0.6),
                  minimumSize: const Size.fromHeight(52)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 8),
        child: Text(t,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
      );

  Widget _input(TextEditingController c, String hint, {int lines = 1}) =>
      TextField(
        controller: c,
        minLines: lines,
        maxLines: lines == 1 ? 1 : 10,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white30),
          filled: true,
          fillColor: _field,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none),
        ),
      );

  Widget _choice(String label, bool on, VoidCallback tap) => ChoiceChip(
        label: Text(label),
        selected: on,
        showCheckmark: false,
        selectedColor: widget.color,
        backgroundColor: _card,
        labelStyle: TextStyle(color: on ? Colors.black : Colors.white70),
        side: BorderSide(color: widget.color.withValues(alpha: 0.3)),
        onSelected: (_) => tap(),
      );
}

// ═════════════════════════════════════════════════════════════════════════════
// EDITOR
// ═════════════════════════════════════════════════════════════════════════════

class _EditLine {
  String speaker;
  final TextEditingController text;
  _EditLine(this.speaker, String t) : text = TextEditingController(text: t);
}

class _EpisodeEditor extends StatefulWidget {
  final PodcastEpisode episode;
  final Color color;
  const _EpisodeEditor({required this.episode, required this.color});

  @override
  State<_EpisodeEditor> createState() => _EpisodeEditorState();
}

class _EpisodeEditorState extends State<_EpisodeEditor> {
  final _svc = PodcastService.instance;
  late PodcastEpisode _e;
  final _title = TextEditingController();
  final _summary = TextEditingController();
  List<_EditLine> _lines = [];
  bool _dirty = false;
  String? _busy;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => _dirty = true);
    _summary.addListener(() => _dirty = true);
    _apply(widget.episode);
  }

  void _apply(PodcastEpisode e) {
    _e = e;
    _title.text = e.title;
    _summary.text = e.summary;
    for (final l in _lines) {
      l.text.dispose();
    }
    _lines = e.script.map((l) => _EditLine(l.speaker, l.text)).toList();
    for (final l in _lines) {
      l.text.addListener(() => _dirty = true);
    }
    _dirty = false;
    _poll?.cancel();
    if (e.status == 'vertonung') {
      _poll = Timer(const Duration(seconds: 30), _refresh);
    }
  }

  Future<void> _refresh() async {
    try {
      final l = await _svc.adminList(_e.world);
      final now = l.where((x) => x.id == _e.id);
      if (!mounted || now.isEmpty) return;
      setState(() => _apply(now.first));
    } catch (_) {
      _poll = Timer(const Duration(seconds: 30), _refresh);
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    _title.dispose();
    _summary.dispose();
    for (final l in _lines) {
      l.text.dispose();
    }
    super.dispose();
  }

  void _snack(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Future<void> _run(String what, Future<PodcastEpisode> Function() job,
      {String? done}) async {
    setState(() => _busy = what);
    try {
      final e = await job();
      if (!mounted) return;
      setState(() {
        _apply(e);
        _busy = null;
      });
      if (done != null) _snack(done);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = null);
      _snack(_reason(e));
    }
  }

  List<PodcastLine> _script() => _lines
      .where((l) => l.text.text.trim().isNotEmpty)
      .map((l) => PodcastLine(l.speaker, l.text.text.trim()))
      .toList();

  Future<bool> _saveIfDirty() async {
    if (!_dirty) return true;
    var ok = false;
    await _run(
        'Speichern',
        () => _svc.adminSave(_e.id,
            title: _title.text.trim(),
            summary: _summary.text.trim(),
            script: _script()));
    ok = !_dirty;
    return ok;
  }

  Future<bool> _confirm(String title, String body, String yes) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          backgroundColor: const Color(0xFF161311),
          title: Text(title, style: const TextStyle(color: Colors.white)),
          content: Text(body, style: const TextStyle(color: Colors.white70)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Abbrechen')),
            TextButton(
                onPressed: () => Navigator.pop(c, true), child: Text(yes)),
          ],
        ),
      ) ??
      false;

  Future<void> _voice(bool probe) async {
    if (!await _saveIfDirty()) return;
    if (!probe &&
        !await _confirm(
            'Ganze Folge vertonen?',
            'GitHub spricht jetzt das ganze Skript. Das dauert je nach Länge '
                'etwa 20 bis 60 Minuten und kostet nichts. Du kannst die App '
                'solange schließen.',
            'Vertonen')) {
      return;
    }
    await _run(probe ? 'Hörprobe' : 'Vertonen',
        () => _svc.adminAction(_e.id, 'vertonen', body: {'probe': probe}),
        done: probe
            ? 'Hörprobe gestartet – in etwa 10 bis 20 Minuten anhörbar.'
            : 'Vertonung gestartet. Die Liste zeigt, wenn sie fertig ist.');
  }

  void _listen(String url) {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PodcastPlayerScreen(
            episode: _e, primary: widget.color, url: url, preview: true)));
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    final st = _e.status;
    final speaking = st == 'vertonung';
    final speakers = _e.speakers.isEmpty ? ['Lena', 'Jonas'] : _e.speakers;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await _confirm(
            'Änderungen verwerfen?',
            'Du hast das Skript geändert und noch nicht gespeichert.',
            'Verwerfen');
        if (leave && mounted) {
          _dirty = false;
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          foregroundColor: Colors.white,
          title: Text('${_e.topic} · Folge ${_e.episodeNo}',
              style: const TextStyle(fontSize: 16)),
          actions: [
            IconButton(
              tooltip: 'Folge löschen',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _busy != null
                  ? null
                  : () async {
                      if (!await _confirm(
                          'Folge endgültig löschen?',
                          'Skript und Audiodateien werden dauerhaft entfernt. '
                              'Das lässt sich nicht rückgängig machen.',
                          'Endgültig löschen')) {
                        return;
                      }
                      setState(() => _busy = 'Löschen');
                      try {
                        await _svc.adminDelete(_e.id);
                        if (!mounted) return;
                        _dirty = false;
                        Navigator.of(context).pop();
                      } catch (e) {
                        if (!mounted) return;
                        setState(() => _busy = null);
                        _snack(_reason(e));
                      }
                    },
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 140),
          children: [
            _statusBox(c),
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 8, children: [
              if ((_e.probeUrl ?? '').isNotEmpty)
                _action(Icons.headset_rounded, 'Hörprobe anhören',
                    () => _listen(_e.probeUrl!)),
              if ((_e.audioUrl ?? '').isNotEmpty)
                _action(Icons.play_circle_outline_rounded, 'Folge anhören',
                    () => _listen(_e.audioUrl!)),
              if (!speaking && st != 'freigegeben' && _lines.isNotEmpty) ...[
                _action(Icons.record_voice_over_rounded, 'Hörprobe erstellen',
                    () => _voice(true)),
                _action(
                    Icons.graphic_eq_rounded,
                    (_e.audioUrl ?? '').isEmpty ? 'Vertonen' : 'Neu vertonen',
                    () => _voice(false)),
              ],
              if (speaking)
                _action(
                    Icons.stop_circle_outlined,
                    'Vertonung abbrechen',
                    () => _run('Abbrechen',
                        () => _svc.adminAction(_e.id, 'abbrechen'))),
              if (!speaking &&
                  (_e.audioUrl ?? '').isNotEmpty &&
                  st != 'freigegeben')
                _action(Icons.check_circle_rounded, 'Freigeben', () async {
                  if (!await _saveIfDirty()) return;
                  if (!await _confirm(
                      'Für alle freigeben?',
                      'Die Folge erscheint im Podcast der Welt '
                          '${podcastWorldNames[_e.world]} unter „${_e.topic}“.',
                      'Freigeben')) {
                    return;
                  }
                  await _run(
                      'Freigeben', () => _svc.adminAction(_e.id, 'freigeben'),
                      done: 'Freigegeben – Nutzer sehen die Folge jetzt.');
                }, filled: true),
              if (st == 'freigegeben')
                _action(Icons.visibility_off_rounded, 'Zurückziehen', () async {
                  if (!await _confirm(
                      'Folge zurückziehen?',
                      'Nutzer sehen die Folge dann nicht mehr. Du kannst sie '
                          'später wieder freigeben.',
                      'Zurückziehen')) {
                    return;
                  }
                  await _run('Zurückziehen',
                      () => _svc.adminAction(_e.id, 'zurueckziehen'),
                      done: 'Zurückgezogen.');
                }),
            ]),
            const SizedBox(height: 20),
            _label('Titel'),
            _box(_title, enabled: !speaking),
            _label('Zusammenfassung (Shownotes)'),
            _box(_summary, lines: 3, enabled: !speaking),
            Row(children: [
              Expanded(child: _label('Skript (${_lines.length} Zeilen)')),
              if (!speaking)
                TextButton.icon(
                  onPressed: _busy != null
                      ? null
                      : () async {
                          if (_lines.isNotEmpty &&
                              !await _confirm(
                                  'Skript neu schreiben?',
                                  'Die KI schreibt ein neues Skript. Deine '
                                      'Änderungen am jetzigen gehen verloren.',
                                  'Neu schreiben')) {
                            return;
                          }
                          await _run(
                              'Neu schreiben', () => _svc.adminRewrite(_e.id),
                              done: 'Neues Skript ist da.');
                        },
                  icon: Icon(Icons.auto_awesome_rounded, color: c, size: 18),
                  label: Text('Neu schreiben', style: TextStyle(color: c)),
                ),
            ]),
            if (_lines.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                    'Noch kein Skript. Tippe auf „Neu schreiben“, damit die KI '
                    'es schreibt.',
                    style: TextStyle(color: Colors.white54)),
              ),
            for (var i = 0; i < _lines.length; i++)
              _lineEditor(i, speakers, c, !speaking),
            if (!speaking)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() {
                    final l = _EditLine(
                        _lines.isEmpty
                            ? speakers.first
                            : speakers[
                                (speakers.indexOf(_lines.last.speaker) + 1) %
                                    speakers.length],
                        '');
                    l.text.addListener(() => _dirty = true);
                    _lines.add(l);
                    _dirty = true;
                  }),
                  icon: Icon(Icons.add_rounded, color: c),
                  label: Text('Zeile anfügen', style: TextStyle(color: c)),
                ),
              ),
            if (_e.sources.isNotEmpty) ...[
              _label('Quellen'),
              for (final s in _e.sources)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• ${s.isLink ? s.value : s.title}',
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 13)),
                ),
            ],
          ],
        ),
        bottomNavigationBar: _dirty && !speaking
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: FilledButton.icon(
                    onPressed: _busy != null
                        ? null
                        : () => _run(
                            'Speichern',
                            () => _svc.adminSave(_e.id,
                                title: _title.text.trim(),
                                summary: _summary.text.trim(),
                                script: _script()),
                            done: 'Gespeichert.'),
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Änderungen speichern'),
                    style: FilledButton.styleFrom(
                        backgroundColor: c,
                        foregroundColor: Colors.black,
                        minimumSize: const Size.fromHeight(50)),
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _statusBox(Color c) {
    final st = _e.status;
    String text;
    switch (st) {
      case 'vertonung':
        text = 'GitHub vertont gerade. Diese Seite schaut alle 30 Sekunden '
            'nach. Du kannst sie auch schließen.';
        break;
      case 'fertig':
        text = 'Vertont. Hör sie dir an und gib sie frei, wenn alles passt.';
        break;
      case 'freigegeben':
        text = 'Freigegeben. Nutzer können die Folge hören, herunterladen und '
            'teilen. Für Änderungen erst zurückziehen.';
        break;
      case 'zurueckgezogen':
        text = 'Zurückgezogen. Nutzer sehen die Folge nicht.';
        break;
      case 'entwurf':
        text = 'Entwurf ohne Skript.';
        break;
      default:
        text = 'Skript bereit. Lies es durch, ändere was nötig ist, und '
            'starte erst eine Hörprobe.';
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            if (st == 'vertonung' || _busy != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: c)),
              ),
            Text(_busy ?? (_statusNames[st] ?? st),
                style: TextStyle(
                    color: c, fontWeight: FontWeight.w600, fontSize: 14)),
          ]),
          const SizedBox(height: 6),
          Text(text,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 13, height: 1.45)),
          if ((_e.error ?? '').isNotEmpty && st != 'freigegeben') ...[
            const SizedBox(height: 6),
            Text(_e.error!,
                style: const TextStyle(color: Color(0xFFEB5757), fontSize: 12)),
          ],
          const SizedBox(height: 6),
          Text(
              'Format: ${podcastFormatNames[_e.format] ?? _e.format} · '
              'etwa ${_e.minutes} Min. · Sprecher: ${_e.speakers.join(', ')}',
              style: const TextStyle(color: Colors.white38, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _lineEditor(int i, List<String> speakers, Color c, bool enabled) {
    final l = _lines[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 4, 4, 8),
        decoration: BoxDecoration(
            color: _card, borderRadius: BorderRadius.circular(10)),
        child: Column(children: [
          Row(children: [
            DropdownButton<String>(
              value: speakers.contains(l.speaker) ? l.speaker : speakers.first,
              dropdownColor: _card,
              underline: const SizedBox.shrink(),
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium!
                  .copyWith(color: c, fontWeight: FontWeight.w600),
              items: [
                for (final s in speakers)
                  DropdownMenuItem(value: s, child: Text(s)),
              ],
              onChanged: enabled
                  ? (v) => setState(() {
                        l.speaker = v ?? l.speaker;
                        _dirty = true;
                      })
                  : null,
            ),
            const Spacer(),
            if (enabled)
              IconButton(
                tooltip: 'Zeile löschen',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close_rounded,
                    color: Colors.white30, size: 18),
                onPressed: () => setState(() {
                  _lines.removeAt(i).text.dispose();
                  _dirty = true;
                }),
              ),
          ]),
          TextField(
            controller: l.text,
            enabled: enabled,
            minLines: 1,
            maxLines: 12,
            style: const TextStyle(color: Colors.white, height: 1.45),
            decoration:
                const InputDecoration(isDense: true, border: InputBorder.none),
          ),
        ]),
      ),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap,
          {bool filled = false}) =>
      filled
          ? FilledButton.icon(
              onPressed: _busy != null ? null : onTap,
              icon: Icon(icon, size: 18),
              label: Text(label),
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF6FCF97),
                  foregroundColor: Colors.black),
            )
          : OutlinedButton.icon(
              onPressed: _busy != null ? null : onTap,
              icon: Icon(icon, size: 18),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                  foregroundColor: widget.color,
                  side:
                      BorderSide(color: widget.color.withValues(alpha: 0.45))),
            );

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(t,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
      );

  Widget _box(TextEditingController ctrl,
          {int lines = 1, bool enabled = true}) =>
      TextField(
        controller: ctrl,
        enabled: enabled,
        minLines: lines,
        maxLines: lines == 1 ? 2 : 8,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          filled: true,
          fillColor: _field,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none),
        ),
      );
}
