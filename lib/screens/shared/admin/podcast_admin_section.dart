// Admin: create podcast episodes per world and topic, read and edit the AI
// script, let GitHub voice it (Hörprobe first), listen, release per topic,
// withdraw or delete. Users only ever see released episodes.

import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'dart:async';

import 'package:dio/dio.dart' show DioException;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:url_launcher/url_launcher.dart';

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
  'skript': 'Noch keine MP3',
  'vertonung': 'Wird vertont …',
  'fertig': 'MP3 da, nicht freigegeben',
  'freigegeben': 'Freigegeben',
  'zurueckgezogen': 'Zurückgezogen',
  'fehler': 'Fehler',
};

const _speakerInfo = {
  'Lena': 'Frau, um die 35, warm, neugierig, lacht gern',
  'Jonas': 'Mann, um die 40, ruhig, erklärt einfach, trockener Humor',
  'Mira': 'Frau, um die 55, sanft, tief, weise',
  'Paul': 'Mann, um die 60, tief, geerdet, erzählt gern',
  'Sophie': 'Frau, um die 25, hell, lebhaft, spontan',
  'Ben': 'Mann, um die 30, locker, lässig, freundlich',
  'Clara': 'Frau, um die 45, klar, sachlich, mit Witz',
  'Felix': 'Mann, um die 50, warm, rauchig, Erzähler',
  'Hanna': 'Frau, um die 70, sanft, liebevoll, großmütterlich',
  'Theo': 'Mann, um die 33, sanft, nachdenklich, sympathisch',
};

/// Episodes are made on Wondercraft by hand and uploaded here. The own
/// GitHub voicing stays in the code but is hidden (owner's choice).
const _githubVoicing = false;
const _wondercraftUrl = 'https://www.wondercraft.ai/tools/ai-podcast-generator';

/// Text for the Wondercraft box, so every episode names the Weltenbibliothek.
String podcastWondercraftPrompt(
    {required String world,
    required String topic,
    required int episodeNo,
    String previousTitle = ''}) {
  final b = StringBuffer(
      'Ein deutschsprachiger Podcast der Weltenbibliothek, Welt '
      '${podcastWorldNames[world] ?? world}, zum Thema „$topic“, Folge $episodeNo. ');
  if (previousTitle.isNotEmpty) {
    b.write('Kurzer Rückblick auf die letzte Folge „$previousTitle“. ');
  }
  b.write('Beginne mit: „Willkommen beim Podcast der Weltenbibliothek.“ '
      'Ende mit: „Das war ein Podcast der Weltenbibliothek.“ '
      'Ruhig erzählt: zuerst die verborgene Seite und wer sie vertritt, dann '
      'die offizielle Version, ohne zu belehren. Unbewiesenes nie als '
      'Tatsache. Das Wort Verschwörung kommt nicht vor.');
  if (topic.toLowerCase().contains('freimaurer')) {
    b.write(' Bei Freimaurern nur belegte Fakten und Gegenbelege, '
        'nichts Unbewiesenes als Tatsache.');
  }
  return b.toString();
}

/// Lets the admin pick an MP3 and reads its length. Null when cancelled.
Future<_Mp3?> _pickMp3(BuildContext context) async {
  final r = await FilePicker.platform.pickFiles(
      type: FileType.custom, allowedExtensions: const ['mp3'], withData: true);
  if (r == null || r.files.isEmpty) return null;
  final f = r.files.first;
  final bytes = f.bytes;
  if (bytes == null || bytes.isEmpty) return null;
  int? sec;
  if (!kIsWeb && f.path != null) {
    final p = AudioPlayer();
    try {
      sec = (await p.setFilePath(f.path!))?.inSeconds;
    } catch (_) {
      sec = null;
    } finally {
      await p.dispose();
    }
  }
  return _Mp3(f.name, bytes, sec);
}

class _Mp3 {
  final String name;
  final Uint8List bytes;
  final int? seconds;
  const _Mp3(this.name, this.bytes, this.seconds);
}

/// Cover picture with OK / new picture. Shown in the editor.
class _CoverBox extends StatelessWidget {
  final PodcastEpisode episode;
  final Color color;
  final bool busy;
  final VoidCallback onOk;
  final VoidCallback onNew;
  const _CoverBox(
      {required this.episode,
      required this.color,
      required this.busy,
      required this.onOk,
      required this.onNew});

  @override
  Widget build(BuildContext context) {
    final cand = episode.coverCandidate;
    final shown = (cand ?? '').isNotEmpty ? cand! : (episode.coverUrl ?? '');
    final waiting = (cand ?? '').isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: waiting ? color : color.withValues(alpha: 0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
            waiting
                ? 'Bildvorschlag – passt es?'
                : shown.isEmpty
                    ? 'Noch kein Bild'
                    : 'Bild bestätigt',
            style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        if (shown.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: AspectRatio(
              aspectRatio: 1,
              child: Image.network(shown,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                      color: _field,
                      child: Center(
                          child: Icon(Icons.broken_image,
                              color: Colors.white38)))),
            ),
          )
        else
          const Text(
              'Die KI malt ein Bild passend zu Thema und Titel. Nutzer sehen '
              'es erst, wenn du es bestätigst.',
              style: TextStyle(color: Colors.white54, fontSize: 13)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (waiting)
            FilledButton.icon(
              onPressed: busy ? null : onOk,
              icon: const Icon(Icons.check_rounded, size: 18),
              label: const Text('OK, dieses Bild'),
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF6FCF97),
                  foregroundColor: Colors.black),
            ),
          OutlinedButton.icon(
            onPressed: busy ? null : onNew,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(shown.isEmpty ? 'Bild erzeugen' : 'Neues Bild'),
            style: OutlinedButton.styleFrom(
                foregroundColor: color,
                side: BorderSide(color: color.withValues(alpha: 0.45))),
          ),
        ]),
      ]),
    );
  }
}

const _tones = ['ruhig', 'sachlich', 'spannend', 'warm', 'nachdenklich'];

String _reason(Object e) => e is AdminApiException
    ? e.grund
    : 'Keine Verbindung zum Server. Bitte erneut versuchen.';

/// Preview pictures only: the editor and the form without a backend.
Widget podcastUploadPreview(String world, List<PodcastEpisode> existing) =>
    _UploadPage(
        world: world,
        color: _worldColors[world] ?? Colors.amber,
        existing: existing);
Widget podcastEditorPreview(PodcastEpisode e) =>
    _EpisodeEditor(episode: e, color: _worldColors[e.world] ?? Colors.amber);
Widget podcastNewEpisodePreview(String world, {List<String>? speakers}) =>
    _NewEpisodePage(
        world: world,
        color: _worldColors[world] ?? Colors.amber,
        knownTopics: const ['Spukorte', 'Rätsel der Welt'],
        initialSpeakers: speakers);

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

  /// New episode: first the voice, then Wondercraft upload or own voice.
  Future<void> _newEpisode() async {
    final choice = await Navigator.of(context).push<String>(MaterialPageRoute(
        builder: (_) => _VoiceChoicePage(world: _world, color: _c)));
    if (choice == null || !mounted) return;
    if (choice == 'wondercraft') {
      await _upload();
    } else {
      await _create(speakers: [choice]);
    }
  }

  Future<void> _create({List<String>? speakers}) async {
    final topics = <String>[];
    for (final e in _list) {
      if (!topics.contains(e.topic)) topics.add(e.topic);
    }
    final made = await Navigator.of(context).push<PodcastEpisode>(
        MaterialPageRoute(
            builder: (_) => _NewEpisodePage(
                world: _world,
                color: _c,
                knownTopics: topics,
                initialSpeakers: speakers)));
    if (made == null || !mounted) return;
    await _load(quiet: true);
    if (mounted) _edit(made);
  }

  Future<void> _upload() async {
    final made = await Navigator.of(context).push<PodcastEpisode>(
        MaterialPageRoute(
            builder: (_) =>
                _UploadPage(world: _world, color: _c, existing: _list)));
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
            'Neue Folge: zuerst die Stimme wählen. Mit deiner Stimme '
            '(Manuel oder Trendonix) schreibt die KI das Skript und GitHub '
            'spricht es. Mit Wondercraft-Stimmen erstellst du die Folge auf '
            'der Seite und lädst die MP3 hoch. Die KI schlägt ein Bild vor, '
            'du bestätigst es. Nutzer sehen eine Folge erst nach deiner '
            'Freigabe.',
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
          onPressed: _newEpisode,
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
            child: WBListLoading(),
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
                        const TextStyle(color: Colors.white60, fontSize: 12)),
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
  final List<String>? initialSpeakers;
  const _NewEpisodePage(
      {required this.world,
      required this.color,
      required this.knownTopics,
      this.initialSpeakers});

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
  late final List<String> _speakers = [
    ...(widget.initialSpeakers ?? const ['Lena', 'Jonas'])
  ];
  String? get _ownVoice {
    for (final s in _speakers) {
      if (podcastOwnVoices.contains(s)) return s;
    }
    return null;
  }

  /// Own voice first (or none); the other chosen voices stay.
  void _setOwn(String? voice) {
    _speakers.removeWhere(podcastOwnVoices.contains);
    if (voice == null) return;
    _speakers.insert(0, voice);
    if (_speakers.length > 4) _speakers.removeLast();
  }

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
    if (_speakers.isEmpty) {
      setState(() => _error = 'Bitte mindestens eine Stimme wählen.');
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
        format: _speakers.length == 1 ? 'erzaehlung' : _format,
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
                  style: TextStyle(color: Colors.white60, fontSize: 12)),
            ],
            _label('Format'),
            if (_speakers.length == 1)
              Text(
                  'Erzählung: ${_speakers.first} spricht allein und erklärt '
                  'Schritt für Schritt.',
                  style: const TextStyle(color: Colors.white60, fontSize: 13))
            else
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final f in podcastFormatNames.keys)
                  if (f != 'erzaehlung')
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
            _label('Deine Stimme (optional, runder Knopf = anhören)'),
            RadioListTile<String?>(
              value: null,
              groupValue: _ownVoice,
              onChanged: (_) => setState(() => _setOwn(null)),
              activeColor: c,
              contentPadding: EdgeInsets.zero,
              title: const Text('Ohne eigene Stimme',
                  style: TextStyle(color: Colors.white)),
              subtitle: const Text('Nur die weiteren Stimmen sprechen.',
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
            ),
            for (final s in podcastOwnVoices)
              Row(children: [
                _SampleButton(voice: s, color: c),
                const SizedBox(width: 8),
                Expanded(
                  child: RadioListTile<String?>(
                    value: s,
                    groupValue: _ownVoice,
                    onChanged: (v) => setState(() => _setOwn(v)),
                    activeColor: c,
                    contentPadding: EdgeInsets.zero,
                    title: Text(s, style: const TextStyle(color: Colors.white)),
                    subtitle: Text(_ownVoiceInfo[s]!,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12)),
                  ),
                ),
              ]),
            _label('Weitere Stimmen (frei kombinierbar, zusammen bis zu 4)'),
            for (final s in _speakerInfo.keys)
              Row(children: [
                _SampleButton(voice: s, color: c, url: _madeUpSample(s)),
                const SizedBox(width: 8),
                Expanded(
                  child: CheckboxListTile(
                    value: _speakers.contains(s),
                    onChanged: (on) => setState(() {
                      if (on == true && _speakers.length < 4) {
                        _speakers.add(s);
                      }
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
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12)),
                  ),
                ),
              ]),
            Text(
                _speakers.isEmpty
                    ? 'Noch keine Stimme gewählt.'
                    : _speakers.length == 1
                        ? '${_speakers.first} spricht allein.'
                        : '${_speakers.first} spricht mit ${_speakers.skip(1).join(', ')}.',
                style: TextStyle(color: c, fontSize: 13)),
            const SizedBox(height: 4),
            const Text(
                'Jede Stimme geht allein oder zusammen mit anderen. Manuel und '
                'Trendonix sind beide deine Stimme, darum nie zusammen in einer '
                'Folge. Die Stimmen sind künstlich erzeugt; das steht auch bei '
                'der Folge.',
                style: TextStyle(color: Colors.white60, fontSize: 12)),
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
                  icon: const Icon(Icons.close_rounded, color: Colors.white60),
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
          hintStyle: const TextStyle(color: Colors.white60),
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
  String mood;
  final TextEditingController text;
  _EditLine(this.speaker, String t, [this.mood = 'neutral'])
      : text = TextEditingController(text: t);
}

class _EpisodeEditor extends StatefulWidget {
  final PodcastEpisode episode;
  final Color color;
  const _EpisodeEditor({required this.episode, required this.color});

  @override
  State<_EpisodeEditor> createState() => _EpisodeEditorState();
}

class _EpisodeEditorState extends State<_EpisodeEditor> {
  /// GitHub speaks episodes with the owner's own voice; made-up voices stay hidden.
  bool get _gh => _githubVoicing || _e.speakers.any(podcastOwnVoices.contains);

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
    _lines = e.script.map((l) => _EditLine(l.speaker, l.text, l.mood)).toList();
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
      .map((l) => PodcastLine(l.speaker, l.text.text.trim(), l.mood))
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

  Future<void> _replaceAudio() async {
    if (!await _saveIfDirty()) return;
    if (!mounted) return;
    final f = await _pickMp3(context);
    if (f == null) return;
    await _run('MP3 wird hochgeladen',
        () => _svc.adminReplaceAudio(_e.id, f.bytes, durationSec: f.seconds),
        done: 'MP3 gespeichert.');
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
              maxLines: 1, overflow: TextOverflow.ellipsis),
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
              if (!speaking && st != 'freigegeben')
                _action(
                    Icons.upload_file,
                    (_e.audioUrl ?? '').isEmpty
                        ? 'MP3 hochladen'
                        : 'MP3 ersetzen',
                    _replaceAudio),
              if (_gh &&
                  !speaking &&
                  st != 'freigegeben' &&
                  _lines.isNotEmpty) ...[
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
                  if ((_e.coverUrl ?? '').isEmpty) {
                    _snack('Bitte zuerst das Bild bestätigen.');
                    return;
                  }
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
            const SizedBox(height: 16),
            _CoverBox(
              episode: _e,
              color: c,
              busy: _busy != null,
              onOk: () => _run(
                  'Bild bestätigen', () => _svc.adminAction(_e.id, 'bild-ok'),
                  done: 'Bild bestätigt.'),
              onNew: () => _run('Neues Bild wird gemalt',
                  () => _svc.adminAction(_e.id, 'bild')),
            ),
            const SizedBox(height: 4),
            _label('Titel'),
            _box(_title, enabled: !speaking),
            _label('Zusammenfassung (Shownotes)'),
            _box(_summary, lines: 3, enabled: !speaking),
            if (_gh || _lines.isNotEmpty)
              Row(children: [
                Expanded(child: _label('Skript (${_lines.length} Zeilen)')),
                if (!speaking && _gh)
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
            if (_gh && _lines.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                    'Noch kein Skript. Tippe auf „Neu schreiben“, damit die KI '
                    'es schreibt.',
                    style: TextStyle(color: Colors.white54)),
              ),
            for (var i = 0; i < _lines.length; i++)
              _lineEditor(i, speakers, c, !speaking),
            if (!speaking && _gh)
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
        text = 'MP3 ist da. Hör sie dir an, bestätige das Bild und gib sie '
            'frei, wenn alles passt.';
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
        text = 'Noch keine MP3. Erstelle die Folge auf Wondercraft und lade '
            'sie mit „MP3 hochladen“ hoch.';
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
              [
                if (_gh)
                  'Format: ${podcastFormatNames[_e.format] ?? _e.format}',
                if (podcastLength(_e.durationSec).isNotEmpty)
                  podcastLength(_e.durationSec),
                'Stimmen: ${_e.speakers.join(', ')}',
              ].join(' · '),
              style: const TextStyle(color: Colors.white60, fontSize: 12)),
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
            const SizedBox(width: 10),
            DropdownButton<String>(
              value: podcastMoods.containsKey(l.mood) ? l.mood : 'neutral',
              dropdownColor: _card,
              underline: const SizedBox.shrink(),
              style: Theme.of(context)
                  .textTheme
                  .bodySmall!
                  .copyWith(color: Colors.white60),
              items: [
                for (final m in podcastMoods.keys)
                  DropdownMenuItem(value: m, child: Text(podcastMoods[m]!)),
              ],
              onChanged: enabled
                  ? (v) => setState(() {
                        l.mood = v ?? l.mood;
                        _dirty = true;
                      })
                  : null,
            ),
            const Spacer(),
            if (enabled)
              IconButton(
                tooltip: 'Zeile löschen',
                visualDensity: VisualDensity.standard,
                icon: const Icon(Icons.close_rounded,
                    color: Colors.white60, size: 18),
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

// ═════════════════════════════════════════════════════════════════════════════
// NEW EPISODE FROM WONDERCRAFT
// ═════════════════════════════════════════════════════════════════════════════

class _UploadPage extends StatefulWidget {
  final String world;
  final Color color;
  final List<PodcastEpisode> existing;
  const _UploadPage(
      {required this.world, required this.color, required this.existing});

  @override
  State<_UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<_UploadPage> {
  final _topic = TextEditingController();
  final _title = TextEditingController();
  final _summary = TextEditingController();
  _Mp3? _file;
  bool _busy = false;
  bool _opened = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _topic.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _topic.dispose();
    _title.dispose();
    _summary.dispose();
    super.dispose();
  }

  List<String> get _topics {
    final t = <String>[];
    for (final e in widget.existing) {
      if (!t.contains(e.topic)) t.add(e.topic);
    }
    return t;
  }

  PodcastEpisode? get _previous {
    final same = widget.existing
        .where((e) => e.topic.toLowerCase() == _topic.text.trim().toLowerCase())
        .toList()
      ..sort((a, b) => b.episodeNo.compareTo(a.episodeNo));
    return same.isEmpty ? null : same.first;
  }

  int get _nextNo => (_previous?.episodeNo ?? 0) + 1;

  Future<void> _openWondercraft() async {
    final t = _topic.text.trim();
    if (t.length < 2) {
      setState(() => _error = 'Bitte zuerst ein Thema angeben.');
      return;
    }
    await Clipboard.setData(ClipboardData(
        text: podcastWondercraftPrompt(
            world: widget.world,
            topic: t,
            episodeNo: _nextNo,
            previousTitle: _previous?.displayTitle ?? '')));
    final ok = await launchUrl(Uri.parse(_wondercraftUrl),
        mode: LaunchMode.externalApplication);
    if (!mounted) return;
    setState(() {
      _opened = true;
      _error = ok ? null : 'Die Seite ließ sich nicht öffnen.';
    });
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Text kopiert – auf Wondercraft ins Feld einfügen, '
              'Sprache auf Deutsch stellen, Generate, dann Download.')));
    }
  }

  Future<void> _pick() async {
    final f = await _pickMp3(context);
    if (!mounted || f == null) return;
    setState(() {
      _file = f;
      _error = null;
    });
  }

  Future<void> _submit() async {
    final t = _topic.text.trim();
    if (t.length < 2) {
      setState(() => _error = 'Bitte ein Thema angeben.');
      return;
    }
    if (_file == null) {
      setState(() => _error = 'Bitte die MP3 von Wondercraft auswählen.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final e = await PodcastService.instance.adminUpload(
        world: widget.world,
        topic: t,
        title: _title.text.trim(),
        summary: _summary.text.trim(),
        bytes: _file!.bytes,
        durationSec: _file!.seconds,
      );
      if (mounted) Navigator.of(context).pop(e);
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
    final prev = _previous;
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
            _step('1', 'Thema'),
            _input(_topic, 'z. B. Spukorte'),
            if (_topics.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final t in _topics)
                  ActionChip(
                    label: Text(t),
                    backgroundColor: _card,
                    labelStyle:
                        const TextStyle(color: Colors.white70, fontSize: 12),
                    side: BorderSide(color: c.withValues(alpha: 0.3)),
                    onPressed: () => _topic.text = t,
                  ),
              ]),
            ],
            const SizedBox(height: 6),
            Text(
                prev == null
                    ? 'Wird Folge 1 dieses Themas.'
                    : 'Wird Folge $_nextNo der Reihe (davor: „${prev.displayTitle}“).',
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
            _step('2', 'Auf Wondercraft erstellen'),
            const Text(
                'Die App kopiert einen fertigen Text (mit „Podcast der '
                'Weltenbibliothek“) und öffnet die Seite. Dort einfügen, '
                'Sprache Deutsch wählen, „Generate“ und danach „Download“.',
                style: TextStyle(
                    color: Colors.white54, fontSize: 13, height: 1.45)),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _openWondercraft,
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(_opened
                  ? 'Text erneut kopieren und Wondercraft öffnen'
                  : 'Text kopieren und Wondercraft öffnen'),
              style: OutlinedButton.styleFrom(
                  foregroundColor: c,
                  minimumSize: const Size.fromHeight(48),
                  side: BorderSide(color: c.withValues(alpha: 0.5))),
            ),
            _step('3', 'MP3 auswählen'),
            OutlinedButton.icon(
              onPressed: _pick,
              icon: const Icon(Icons.music_note_rounded),
              label: Text(_file == null
                  ? 'MP3 aus Downloads wählen'
                  : [
                      _file!.name,
                      if (podcastLength(_file!.seconds).isNotEmpty)
                        podcastLength(_file!.seconds),
                    ].join(' · ')),
              style: OutlinedButton.styleFrom(
                  foregroundColor: _file == null ? c : const Color(0xFF6FCF97),
                  minimumSize: const Size.fromHeight(48),
                  side: BorderSide(color: c.withValues(alpha: 0.5))),
            ),
            _step('4', 'Titel und Zusammenfassung (optional)'),
            _input(_title, 'Titel der Folge'),
            const SizedBox(height: 8),
            _input(_summary, 'Worum es geht – erscheint in den Shownotes',
                lines: 3),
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
                  : const Icon(Icons.upload_file),
              label: Text(_busy
                  ? 'Wird hochgeladen, Bild wird gemalt …'
                  : 'Hochladen und Bild vorschlagen'),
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

  Widget _step(String nr, String t) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 10),
        child: Row(children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: widget.color)),
            child: Text(nr,
                style: TextStyle(
                    color: widget.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 10),
          Text(t,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
        ]),
      );

  Widget _input(TextEditingController ctrl, String hint, {int lines = 1}) =>
      TextField(
        controller: ctrl,
        minLines: lines,
        maxLines: lines == 1 ? 1 : 8,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white60),
          filled: true,
          fillColor: _field,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none),
        ),
      );
}

// ═════════════════════════════════════════════════════════════════════════════
// VOICE CHOICE
// ═════════════════════════════════════════════════════════════════════════════

const _ownVoiceInfo = {
  'Manuel': 'Deine eigene Stimme. In der Folge stellst du dich als Manuel '
      'vor, allein oder mit weiteren Stimmen.',
  'Trendonix': 'Deine eigene Stimme. In der Folge stellst du dich als '
      'Trendonix vor, allein oder mit weiteren Stimmen.',
};

/// Samples of the made-up voices (built once by podcast.yml, public).
String _madeUpSample(String name) =>
    'https://raw.githubusercontent.com/manuelbrandner85/Weltenbibliothekapp/'
    'podcast-ref/$name.wav';

/// Plays a voice sample; tap again to stop. Own voices load their private
/// sample through the worker, Wondercraft plays its newest episode.
class _SampleButton extends StatefulWidget {
  final String voice;
  final String? url;
  final bool available;
  final Color color;
  const _SampleButton(
      {required this.voice,
      required this.color,
      this.url,
      this.available = true});

  @override
  State<_SampleButton> createState() => _SampleButtonState();
}

class _SampleButtonState extends State<_SampleButton> {
  AudioPlayer? _player;
  bool _loading = false;
  bool _playing = false;

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _player?.stop();
      if (mounted) setState(() => _playing = false);
      return;
    }
    setState(() => _loading = true);
    try {
      final p = _player ??= AudioPlayer();
      if (widget.url != null) {
        await p.setUrl(widget.url!);
        // A whole episode is long: the first 25 seconds are enough to judge.
        if (widget.url!.endsWith('.mp3')) {
          await p.setClip(end: const Duration(seconds: 25));
        }
      } else {
        final f = await PodcastService.instance.adminVoiceSample(widget.voice);
        await p.setFilePath(f.path);
      }
      p.playerStateStream.listen((s) {
        if (s.processingState == ProcessingState.completed && mounted) {
          setState(() => _playing = false);
        }
      });
      if (!mounted) return;
      setState(() {
        _loading = false;
        _playing = true;
      });
      await p.seek(Duration.zero);
      unawaited(p.play());
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _playing = false;
      });
      final missing = widget.url == null &&
          e is DioException &&
          e.response?.statusCode == 404;
      ScaffoldMessenger.of(context).showSnackBar(missing
          ? SnackBar(
              duration: const Duration(seconds: 8),
              content: Text('Für ${widget.voice} gibt es noch keine Hörprobe. '
                  'GitHub spricht sie aus deiner Aufnahme, das dauert etwa '
                  '15 Minuten.'),
              action: SnackBarAction(
                label: 'Jetzt erstellen',
                onPressed: () {
                  PodcastService.instance.adminMakeVoiceSamples().then(
                      (_) => _info('Hörproben werden erstellt. Schau in etwa '
                          '15 Minuten wieder rein.'),
                      onError: (Object err) => _info(
                          'Hörproben ließen sich nicht starten. ${_reason(err)}'));
                },
              ),
            )
          : SnackBar(
              content: Text('Hörprobe von ${widget.voice} lässt sich gerade '
                  'nicht abspielen. ${_reason(e)}')));
    }
  }

  void _info(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    final label = _playing
        ? 'Hörprobe von ${widget.voice} stoppen'
        : 'Hörprobe von ${widget.voice} abspielen';
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: widget.available && !_loading ? _toggle : null,
          radius: 28,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.available
                  ? c.withValues(alpha: _playing ? 1 : 0.16)
                  : Colors.white10,
              border: Border.all(
                  color: widget.available
                      ? c.withValues(alpha: 0.6)
                      : Colors.white12),
            ),
            alignment: Alignment.center,
            child: _loading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: c))
                : Icon(_playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                    color: widget.available
                        ? (_playing ? Colors.black : c)
                        : Colors.white24),
          ),
        ),
      ),
    );
  }
}

/// First step of a new episode: which voice speaks it. Returns
/// 'wondercraft' or the own voice name (Manuel or Trendonix).
class _VoiceChoicePage extends StatefulWidget {
  final String world;
  final Color color;
  final PodcastVoices? demo;
  const _VoiceChoicePage({required this.world, required this.color, this.demo});

  @override
  State<_VoiceChoicePage> createState() => _VoiceChoicePageState();
}

class _VoiceChoicePageState extends State<_VoiceChoicePage> {
  PodcastVoices? _voices;
  String? _error;
  bool _making = false;

  @override
  void initState() {
    super.initState();
    if (widget.demo != null) {
      _voices = widget.demo;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final v = await PodcastService.instance.adminVoices();
      if (mounted) setState(() => _voices = v);
    } catch (e) {
      if (mounted) setState(() => _error = _reason(e));
    }
  }

  Future<void> _makeSamples() async {
    setState(() => _making = true);
    try {
      await PodcastService.instance.adminMakeVoiceSamples();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Hörproben werden erstellt – in etwa 15 Minuten '
              'hier abspielbar.')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_reason(e))));
      }
    } finally {
      if (mounted) setState(() => _making = false);
    }
  }

  Widget _tile({
    required String title,
    required String text,
    required Widget sample,
    required String result,
    String? note,
  }) {
    final c = widget.color;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.of(context).pop(result),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.withValues(alpha: 0.22)),
            ),
            child: Row(children: [
              sample,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Text(text,
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 13, height: 1.4)),
                    if (note != null) ...[
                      const SizedBox(height: 4),
                      Text(note,
                          style: TextStyle(
                              color: c.withValues(alpha: 0.85), fontSize: 12)),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    final v = _voices;
    final missing =
        v != null && v.own.values.any((has) => !has) && widget.demo == null;
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: Colors.white,
        title: Text('Neue Folge · ${podcastWorldNames[widget.world]}'),
      ),
      body: _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(_error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70)),
                  TextButton(
                      onPressed: _load, child: const Text('Erneut laden')),
                ]),
              ),
            )
          : v == null
              ? Center(
                  child: CircularProgressIndicator(color: c, strokeWidth: 2))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 60),
                  children: [
                    const Text('Welche Stimme spricht die Folge?',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    const Text(
                        'Mit dem runden Knopf hörst du jede Stimme sofort an. Tippe '
                        'dann auf die Karte, um sie zu wählen.',
                        style: TextStyle(
                            color: Colors.white60, fontSize: 13, height: 1.5)),
                    const SizedBox(height: 16),
                    for (final n in podcastOwnVoices)
                      _tile(
                        title: n,
                        text: _ownVoiceInfo[n]!,
                        result: n,
                        note: v.own[n] == true
                            ? null
                            : 'Hörprobe wird noch erstellt.',
                        sample: _SampleButton(
                            voice: n, color: c, available: v.own[n] == true),
                      ),
                    _tile(
                      title: 'Wondercraft-Stimmen',
                      text: 'KI-Stimmen von der Wondercraft-Seite: dort '
                          'erstellen, MP3 hier hochladen.',
                      result: 'wondercraft',
                      note: v.wondercraftSample == null
                          ? 'Hörprobe nach der ersten hochgeladenen Folge.'
                          : null,
                      sample: _SampleButton(
                          voice: 'Wondercraft',
                          color: c,
                          url: v.wondercraftSample,
                          available: v.wondercraftSample != null),
                    ),
                    if (missing) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _making ? null : _makeSamples,
                        icon: const Icon(Icons.record_voice_over_rounded),
                        label: const Text('Hörproben erstellen'),
                        style: OutlinedButton.styleFrom(
                            foregroundColor: c,
                            side: BorderSide(color: c.withValues(alpha: 0.5)),
                            minimumSize: const Size.fromHeight(46)),
                      ),
                    ],
                  ],
                ),
    );
  }
}

/// Screenshot helper: the voice choice with demo data, no network.
Widget podcastVoiceChoicePreview(String world) => _VoiceChoicePage(
      world: world,
      color: _worldColors[world]!,
      demo: const PodcastVoices({'Manuel': true, 'Trendonix': true},
          'https://example.invalid/wondercraft.mp3'),
    );
