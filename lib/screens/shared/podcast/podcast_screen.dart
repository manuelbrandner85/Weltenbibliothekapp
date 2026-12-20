// Podcast per world: list of released episodes (sorted by topic) and the
// player with resume, speed, download, share, shownotes and transcript.
// Every episode is a "Podcast der Weltenbibliothek" (also spoken in it).

import 'package:weltenbibliothek/services/letzter_stand.dart';
import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../services/podcast_service.dart';

String _clock(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}

const _bg = Color(0xFF0D0B0A);
const _card = Color(0xFF15110F);

// ═════════════════════════════════════════════════════════════════════════════
// LIST
// ═════════════════════════════════════════════════════════════════════════════

class PodcastListe extends StatefulWidget {
  final String world;
  final Color primary;

  /// Sample episodes for preview pictures; skips the database.
  final List<PodcastEpisode>? demo;
  const PodcastListe(
      {super.key, required this.world, required this.primary, this.demo});

  @override
  State<PodcastListe> createState() => _PodcastListeState();
}

class _PodcastListeState extends State<PodcastListe> {
  final _svc = PodcastService.instance;
  List<PodcastEpisode> _all = [];
  final Set<String> _offline = {};
  String? _topic;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.demo != null) {
      setState(() {
        _all = widget.demo!;
        _offline.add(widget.demo!.first.id);
        _loading = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    if (_all.isEmpty) {
      final alt = await LetzterStand.sofort(
          () => _svc.fetchReleased(widget.world));
      if (!mounted) return;
      if (alt != null && alt.isNotEmpty) {
        setState(() {
          _all = alt;
          _loading = false;
        });
      }
    }
    try {
      final list = await _svc.fetchReleased(widget.world);
      final offline = <String>{};
      for (final e in list) {
        if (await _svc.localFile(e.id) != null) offline.add(e.id);
      }
      if (!mounted) return;
      setState(() {
        _all = list;
        _offline
          ..clear()
          ..addAll(offline);
        if (_topic != null && !list.any((e) => e.topic == _topic)) {
          _topic = null;
        }
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Die Folgen konnten nicht geladen werden. '
            'Bitte prüfe die Internetverbindung.';
      });
    }
  }

  Future<void> _open(PodcastEpisode e) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PodcastPlayerScreen(
            episode: e, primary: widget.primary, demo: widget.demo != null)));
    if (!mounted || widget.demo != null) return;
    final f = await _svc.localFile(e.id);
    setState(() => f != null ? _offline.add(e.id) : _offline.remove(e.id));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.primary;
    if (_loading) {
      return const WBListLoading();
    }
    if (_error != null) {
      return _Message(
          icon: Icons.wifi_off_rounded,
          text: _error!,
          primary: p,
          action: 'Erneut versuchen',
          onAction: _load);
    }
    if (_all.isEmpty) {
      return _Message(
          icon: Icons.mic_rounded,
          text: 'Hier erscheinen die Podcast-Folgen dieser Welt, '
              'sobald sie freigegeben sind.',
          primary: p);
    }
    final topics = <String>[];
    for (final e in _all) {
      if (!topics.contains(e.topic)) topics.add(e.topic);
    }
    final shown = topics.where((t) => _topic == null || t == _topic).toList();

    return RefreshIndicator(
      color: p,
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
        children: [
          if (topics.length > 1)
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _chip('Alle Themen', _topic == null,
                      () => setState(() => _topic = null)),
                  for (final t in topics)
                    _chip(t, _topic == t, () => setState(() => _topic = t)),
                ],
              ),
            ),
          for (final t in shown) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
              child: Semantics(
                header: true,
                child: Text(t,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600)),
              ),
            ),
            for (final e in _all.where((x) => x.topic == t))
              _EpisodeTile(
                  episode: e,
                  primary: p,
                  offline: _offline.contains(e.id),
                  onTap: () => _open(e)),
          ],
        ],
      ),
    );
  }

  Widget _chip(String label, bool on, VoidCallback tap) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: on,
          onSelected: (_) => tap(),
          showCheckmark: false,
          labelStyle: TextStyle(
              color: on ? Colors.black : Colors.white70,
              fontSize: 13,
              fontWeight: on ? FontWeight.w600 : FontWeight.w400),
          selectedColor: widget.primary,
          backgroundColor: _card,
          side: BorderSide(color: widget.primary.withValues(alpha: 0.25)),
        ),
      );
}

class _EpisodeTile extends StatelessWidget {
  final PodcastEpisode episode;
  final Color primary;
  final bool offline;
  final VoidCallback onTap;
  const _EpisodeTile(
      {required this.episode,
      required this.primary,
      required this.offline,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final e = episode;
    final meta = [
      'Folge ${e.episodeNo}',
      if (podcastLength(e.durationSec).isNotEmpty) podcastLength(e.durationSec),
      podcastFormatNames[e.format] ?? '',
    ].where((s) => s.isNotEmpty).join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: primary.withValues(alpha: 0.18)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PodcastCover(
                    url: episode.coverUrl, primary: primary, size: 72),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.displayTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              height: 1.3,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(meta,
                          style: TextStyle(
                              color: primary.withValues(alpha: 0.85),
                              fontSize: 12)),
                      if (e.summary.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(e.summary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 13,
                                height: 1.4)),
                      ],
                    ],
                  ),
                ),
                if (offline)
                  Padding(
                    padding: const EdgeInsets.only(left: 8, top: 2),
                    child: Tooltip(
                      message: 'Auf dem Gerät gespeichert',
                      child: Icon(Icons.check_circle_rounded,
                          color: primary.withValues(alpha: 0.8), size: 20),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color primary;
  final String? action;
  final VoidCallback? onAction;
  const _Message(
      {required this.icon,
      required this.text,
      required this.primary,
      this.action,
      this.onAction});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: primary.withValues(alpha: 0.6), size: 40),
              const SizedBox(height: 14),
              Text(text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 14, height: 1.5)),
              if (action != null) ...[
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: onAction,
                  style: OutlinedButton.styleFrom(
                      foregroundColor: primary,
                      side: BorderSide(color: primary.withValues(alpha: 0.5))),
                  child: Text(action!),
                ),
              ],
            ],
          ),
        ),
      );
}

// ═════════════════════════════════════════════════════════════════════════════
// PLAYER
// ═════════════════════════════════════════════════════════════════════════════

class PodcastPlayerScreen extends StatefulWidget {
  final PodcastEpisode episode;
  final Color primary;

  /// Admin preview: plays [url] (e.g. the Hörprobe) without download/share.
  final String? url;
  final bool preview;

  /// Preview pictures: no audio engine, no storage.
  final bool demo;
  const PodcastPlayerScreen(
      {super.key,
      required this.episode,
      required this.primary,
      this.url,
      this.preview = false,
      this.demo = false});

  @override
  State<PodcastPlayerScreen> createState() => _PodcastPlayerScreenState();
}

class _PodcastPlayerScreenState extends State<PodcastPlayerScreen> {
  final _svc = PodcastService.instance;
  late final AudioPlayer _player;
  final List<StreamSubscription<dynamic>> _subs = [];
  Duration _pos = Duration.zero;
  Duration _dur = Duration.zero;
  bool _playing = false;
  bool _ready = false;
  String? _error;
  double _speed = 1.0;
  bool _offline = false;
  double? _downloadProgress;
  bool _sharing = false;
  bool _showScript = false;
  Timer? _saver;

  PodcastEpisode get _e => widget.episode;

  @override
  void initState() {
    super.initState();
    if (widget.demo) {
      _dur = Duration(seconds: _e.durationSec ?? 600);
      _pos = Duration(seconds: (_dur.inSeconds * 0.32).round());
      _ready = true;
      return;
    }
    _player = AudioPlayer();
    _subs.add(_player.positionStream.listen((p) {
      if (mounted) setState(() => _pos = p);
    }));
    _subs.add(_player.durationStream.listen((d) {
      if (mounted && d != null) setState(() => _dur = d);
    }));
    _subs.add(_player.playerStateStream.listen((s) {
      if (!mounted) return;
      setState(() => _playing = s.playing);
      if (s.processingState == ProcessingState.completed) {
        _player.pause();
        _player.seek(Duration.zero);
        if (!widget.preview) _svc.savePosition(_e.id, Duration.zero);
      }
    }));
    _saver = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_playing && !widget.preview) _svc.savePosition(_e.id, _pos);
    });
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _error = null;
      _ready = false;
    });
    try {
      final local = widget.preview ? null : await _svc.localFile(_e.id);
      _offline = local != null;
      final d = local != null
          ? await _player.setFilePath(local.path)
          : await _player.setUrl(widget.url ?? _e.audioUrl!);
      if (d != null) _dur = d;
      if (!widget.preview) {
        final saved = await _svc.savedPosition(_e.id);
        if (saved > const Duration(seconds: 10) &&
            saved < _dur - const Duration(seconds: 15)) {
          await _player.seek(saved);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Weiter bei ${_clock(saved)}'),
                duration: const Duration(seconds: 2)));
          }
        }
      }
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Die Folge konnte nicht geladen werden. '
            'Bitte prüfe die Internetverbindung.');
      }
    }
  }

  @override
  void dispose() {
    if (widget.demo) {
      super.dispose();
      return;
    }
    if (!widget.preview && _pos > Duration.zero) {
      _svc.savePosition(_e.id, _pos);
    }
    _saver?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  void _skip(int seconds) {
    if (widget.demo) return;
    var t = _pos + Duration(seconds: seconds);
    if (t < Duration.zero) t = Duration.zero;
    if (_dur > Duration.zero && t > _dur) t = _dur;
    _player.seek(t);
  }

  void _nextSpeed() {
    const steps = [1.0, 1.25, 1.5, 0.8];
    final i = steps.indexOf(_speed);
    final s = steps[(i + 1) % steps.length];
    if (!widget.demo) _player.setSpeed(s);
    setState(() => _speed = s);
  }

  void _snack(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Future<void> _download() async {
    if (_offline) {
      final ok = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              backgroundColor: const Color(0xFF161311),
              title: const Text('Download entfernen?',
                  style: TextStyle(color: Colors.white)),
              content: const Text(
                  'Die Folge wird vom Gerät gelöscht. Du kannst sie jederzeit '
                  'wieder herunterladen.',
                  style: TextStyle(color: Colors.white70)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(c, false),
                    child: const Text('Behalten')),
                TextButton(
                    onPressed: () => Navigator.pop(c, true),
                    child: const Text('Entfernen')),
              ],
            ),
          ) ??
          false;
      if (!ok) return;
      await _svc.removeDownload(_e.id);
      if (mounted) setState(() => _offline = false);
      return;
    }
    setState(() => _downloadProgress = 0);
    try {
      await _svc.download(_e, progress: (p) {
        if (mounted) setState(() => _downloadProgress = p);
      });
      if (!mounted) return;
      setState(() {
        _offline = true;
        _downloadProgress = null;
      });
      _snack('Gespeichert – die Folge läuft jetzt auch ohne Internet.');
    } catch (_) {
      if (!mounted) return;
      setState(() => _downloadProgress = null);
      _snack('Download fehlgeschlagen. Bitte später noch einmal versuchen.');
    }
  }

  Future<void> _share() async {
    setState(() => _sharing = true);
    try {
      await _svc.share(_e);
      final f = await _svc.localFile(_e.id);
      if (mounted) setState(() => _offline = f != null);
    } catch (_) {
      if (mounted) _snack('Teilen hat nicht geklappt. Bitte erneut versuchen.');
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.primary;
    final welt = podcastWorldNames[_e.world] ?? _e.world;
    final maxMs = _dur.inMilliseconds > 0 ? _dur.inMilliseconds : 1;
    final posMs = _pos.inMilliseconds.clamp(0, maxMs);

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text(widget.preview ? 'Vorschau' : _e.topic,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          if ((_e.coverUrl ?? '').isNotEmpty) ...[
            Center(
              child: _PodcastCover(
                  url: _e.coverUrl,
                  primary: p,
                  size: MediaQuery.sizeOf(context).width * 0.62,
                  play: false),
            ),
            const SizedBox(height: 18),
          ],
          Text('Ein Podcast der Weltenbibliothek',
              style: TextStyle(
                  color: p,
                  fontSize: 12,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(_e.displayTitle,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  height: 1.25,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(
              [
                'Welt $welt',
                'Folge ${_e.episodeNo}',
                podcastFormatNames[_e.format] ?? '',
              ].where((s) => s.isNotEmpty).join(' · '),
              style: const TextStyle(color: Colors.white60, fontSize: 13)),
          const SizedBox(height: 24),
          _playerCard(p, posMs, maxMs),
          if (!widget.preview) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _downloadButton(p)),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _sharing || widget.demo ? null : _share,
                    icon: _sharing
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: p))
                        : const Icon(Icons.share_rounded, size: 18),
                    label: const Text('Teilen'),
                    style: _outline(p),
                  ),
                ),
              ],
            ),
          ],
          if (_e.summary.isNotEmpty) ...[
            _heading('Worum es geht', p),
            Text(_e.summary,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 15, height: 1.55)),
          ],
          if (_e.speakers.isNotEmpty) ...[
            _heading('Sprecher', p),
            Text(_e.speakers.join(', '),
                style: const TextStyle(color: Colors.white70, fontSize: 15)),
            const SizedBox(height: 4),
            const Text('Die Stimmen sind künstlich erzeugt.',
                style: TextStyle(color: Colors.white60, fontSize: 12)),
          ],
          if (_e.sources.isNotEmpty) ...[
            _heading('Quellen', p),
            for (final s in _e.sources) _sourceRow(s, p),
          ],
          if (_e.script.isNotEmpty) ...[
            const SizedBox(height: 18),
            InkWell(
              onTap: () => setState(() => _showScript = !_showScript),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(children: [
                  Text('Zum Mitlesen',
                      style: TextStyle(
                          color: p, fontSize: 15, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Icon(
                      _showScript
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      color: p),
                ]),
              ),
            ),
            if (_showScript)
              for (final l in _e.script)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text.rich(
                      TextSpan(children: [
                        TextSpan(
                            text: '${l.speaker}: ',
                            style: TextStyle(
                                color: p.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w600)),
                        TextSpan(text: l.readable),
                      ]),
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 14, height: 1.5)),
                ),
          ],
        ],
      ),
    );
  }

  Widget _playerCard(Color p, int posMs, int maxMs) => Container(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.withValues(alpha: 0.2)),
        ),
        child: _error != null
            ? Column(children: [
                Text(_error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, height: 1.5)),
                const SizedBox(height: 10),
                OutlinedButton(
                    onPressed: _load,
                    style: _outline(p),
                    child: const Text('Erneut versuchen')),
              ])
            : Column(children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    activeTrackColor: p,
                    inactiveTrackColor: Colors.white12,
                    thumbColor: p,
                    overlayColor: p.withValues(alpha: 0.15),
                  ),
                  child: Slider(
                    value: posMs.toDouble(),
                    max: maxMs.toDouble(),
                    semanticFormatterCallback: (_) =>
                        '${_clock(_pos)} von ${_clock(_dur)}',
                    onChanged: _ready
                        ? (v) => setState(
                            () => _pos = Duration(milliseconds: v.round()))
                        : null,
                    onChangeEnd: _ready && !widget.demo
                        ? (v) => _player.seek(Duration(milliseconds: v.round()))
                        : null,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(children: [
                    Text(_clock(_pos),
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12)),
                    const Spacer(),
                    Text(_dur > Duration.zero ? _clock(_dur) : '--:--',
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12)),
                  ]),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: _ready ? _nextSpeed : null,
                      child: Text(
                          '${_speed.toStringAsFixed(_speed == 1.0 ? 0 : 2).replaceAll('.', ',')}×',
                          semanticsLabel: 'Tempo ${_speed}fach',
                          style: TextStyle(color: p, fontSize: 14)),
                    ),
                    IconButton(
                      tooltip: '10 Sekunden zurück',
                      onPressed: _ready ? () => _skip(-10) : null,
                      icon: const Icon(Icons.replay_rounded),
                      color: Colors.white,
                      iconSize: 30,
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 64,
                      height: 64,
                      child: _ready
                          ? IconButton.filled(
                              tooltip: _playing ? 'Pause' : 'Abspielen',
                              onPressed: widget.demo
                                  ? () => setState(() => _playing = !_playing)
                                  : () => _playing
                                      ? _player.pause()
                                      : _player.play(),
                              style: IconButton.styleFrom(
                                  backgroundColor: p,
                                  foregroundColor: Colors.black),
                              iconSize: 36,
                              icon: Icon(_playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded),
                            )
                          : Center(
                              child: CircularProgressIndicator(
                                  color: p, strokeWidth: 2)),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: '30 Sekunden vor',
                      onPressed: _ready ? () => _skip(30) : null,
                      icon: Transform.flip(
                          flipX: true, child: const Icon(Icons.replay_rounded)),
                      color: Colors.white,
                      iconSize: 30,
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ]),
      );

  Widget _downloadButton(Color p) {
    if (_downloadProgress != null) {
      return OutlinedButton.icon(
        onPressed: null,
        icon: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
                strokeWidth: 2,
                color: p,
                value: _downloadProgress! > 0 ? _downloadProgress : null)),
        label: Text('${(_downloadProgress! * 100).round()} %'),
        style: _outline(p),
      );
    }
    return OutlinedButton.icon(
      onPressed: widget.demo ? null : _download,
      icon: Icon(_offline ? Icons.check_circle_rounded : Icons.download_rounded,
          size: 18),
      label: Text(_offline ? 'Gespeichert' : 'Herunterladen'),
      style: _outline(p),
    );
  }

  ButtonStyle _outline(Color p) => OutlinedButton.styleFrom(
        foregroundColor: p,
        minimumSize: const Size(0, 48),
        side: BorderSide(color: p.withValues(alpha: 0.45)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      );

  Widget _heading(String t, Color p) => Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 8),
        child: Semantics(
          header: true,
          child: Text(t,
              style: TextStyle(
                  color: p, fontSize: 15, fontWeight: FontWeight.w600)),
        ),
      );

  Widget _sourceRow(PodcastSource s, Color p) {
    final label = s.title.isNotEmpty ? s.title : s.value;
    if (!s.isLink) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text('• $label',
            style: const TextStyle(color: Colors.white70, fontSize: 14)),
      );
    }
    return InkWell(
      onTap: () =>
          launchUrl(Uri.parse(s.value), mode: LaunchMode.externalApplication),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Icon(Icons.link_rounded, size: 16, color: p.withValues(alpha: 0.8)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: p.withValues(alpha: 0.9),
                    fontSize: 14,
                    decoration: TextDecoration.underline,
                    decorationColor: p.withValues(alpha: 0.4))),
          ),
        ]),
      ),
    );
  }
}

/// Square cover picture of an episode, with a play mark in the list.
class _PodcastCover extends StatelessWidget {
  final String? url;
  final Color primary;
  final double size;
  final bool play;
  const _PodcastCover(
      {required this.url,
      required this.primary,
      required this.size,
      this.play = true});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: primary.withValues(alpha: 0.14),
      child: Icon(Icons.play_arrow_rounded, color: primary),
    );
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size > 100 ? 16 : 10),
        child: Stack(fit: StackFit.expand, children: [
          if ((url ?? '').isEmpty)
            fallback
          else
            Image.network(url!,
                fit: BoxFit.cover,
                cacheWidth: (size * 3).round(),
                errorBuilder: (_, __, ___) => fallback),
          if (play && (url ?? '').isNotEmpty)
            Center(
              child: Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle, color: Color(0x99000000)),
                child: const Icon(Icons.play_arrow_rounded,
                    color: Colors.white, size: 20),
              ),
            ),
        ]),
      ),
    );
  }
}
