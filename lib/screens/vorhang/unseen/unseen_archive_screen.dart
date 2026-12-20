// Real pictures, films, sounds, files and books of the area "Übernatürliches".

import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/unseen_archive.dart';
import '../../../services/shared_answers.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_remote_picture.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/pages_bild.dart';

const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.45);
const _quiet = TextStyle(color: Colors.white70, fontSize: 14, height: 1.4);

void _go(BuildContext context, Widget screen) => Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );

Future<void> _open(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    // reported below
  }
  if (!ok) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Die Seite lässt sich nicht öffnen.')),
    );
  }
}

Uri _commons(ArchivePicture p) => Uri.https(
      'commons.wikimedia.org',
      '/wiki/File:${p.page.replaceAll(' ', '_')}',
    );

Widget _picture(ArchivePicture p, double size, BoxFit fit, {String? label}) =>
    p.asset.startsWith('vorhang/')
        ? Semantics(
            image: true,
            label: label ?? p.title,
            child: PagesBild(p.asset, width: size, height: size, fit: fit),
          )
        : WBRemotePicture(
            p.asset,
            width: size,
            height: size,
            fit: fit,
            semanticLabel: label ?? p.title,
            fallback: SizedBox(
              width: size,
              height: size,
              child: const Icon(Icons.image, color: Colors.white24),
            ),
          );

/// Cover or first page from the Internet Archive.
Widget _cover(ArchiveItem i, double width, double height) => ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        i.vorschau,
        width: width,
        height: height,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, __, ___) => SizedBox(
          width: width,
          height: height,
          child: const ColoredBox(
            color: Color(0xFF15161A),
            child: Icon(Icons.image_outlined, color: Colors.white38),
          ),
        ),
      ),
    );

/// Entrance to everything that is original.
class UnseenArchiveScreen extends StatelessWidget {
  const UnseenArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget way(IconData icon, String label, String sub, Widget screen) =>
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: const Color(0xFFE8D6A0)),
          title: Text(label, style: _text),
          subtitle: Text(sub, style: _quiet),
          trailing: const Icon(Icons.chevron_right, color: Colors.white38),
          onTap: () => _go(context, screen),
        );
    final photos = archivePictures.where((p) => !p.kirlian).toList();
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Originale',
      children: [
        const Text(
          'Hier ist nichts nachgestellt. Bei jedem Stück steht, woher es '
          'kommt und was man darüber weiß.',
          style: _text,
        ),
        const SizedBox(height: 8),
        way(
          Icons.photo_library,
          'Alte Aufnahmen',
          '${photos.length} echte Fotos und Bilder seit 1852',
          ArchivePicturesScreen(title: 'Alte Aufnahmen', pictures: photos),
        ),
        way(
          Icons.fact_check,
          'Echt oder gefälscht?',
          'Schau hin und entscheide, dann kommt die Lösung',
          const ArchiveQuizScreen(),
        ),
        way(
          Icons.sensors,
          'Aura und Kirlian',
          'Fotos mit Hochspannung',
          ArchivePicturesScreen(
            title: 'Aura und Kirlian',
            pictures: archivePictures.where((p) => p.kirlian).toList(),
          ),
        ),
        way(
          Icons.movie,
          'Filme',
          'Zeugen, Vorträge und frühe Gruselfilme',
          const ArchiveItemsScreen(title: 'Filme', items: archiveFilms),
        ),
        way(
          Icons.graphic_eq,
          'Rätselhafte Töne',
          'Klänge, die Menschen erschreckt haben',
          const ArchiveSoundsScreen(),
        ),
        way(
          Icons.headphones,
          'Gruselgeschichten hören',
          'Auf Deutsch, von Menschen vorgelesen',
          const ArchiveItemsScreen(
            title: 'Gruselgeschichten hören',
            items: archiveAudiobooks,
          ),
        ),
        way(
          Icons.folder_open,
          'Geheimakten',
          '${archiveFiles.length} freigegebene US-Akten, Seite für Seite',
          const ArchiveItemsScreen(title: 'Geheimakten', items: archiveFiles),
        ),
        way(
          Icons.menu_book,
          'Bücher alter Forscher',
          'Im Original, mit kurzer Erklärung',
          const ArchiveItemsScreen(
            title: 'Bücher alter Forscher',
            items: archiveBooks,
          ),
        ),
        way(
          Icons.article,
          'Neue Nahtod-Studien',
          'Frisch aus der Datenbank der Forscher',
          const NearDeathStudiesScreen(),
        ),
      ],
    );
  }
}

class ArchivePicturesScreen extends StatelessWidget {
  const ArchivePicturesScreen({
    super.key,
    required this.title,
    required this.pictures,
  });

  final String title;
  final List<ArchivePicture> pictures;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: title,
        children: [
          for (final p in pictures)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _picture(p, 64, BoxFit.cover),
              ),
              title: Text(p.title, style: _text),
              subtitle: Text(p.when, style: _quiet),
              onTap: () => _go(context, ArchivePictureScreen(picture: p)),
            ),
        ],
      );
}

class ArchivePictureScreen extends StatelessWidget {
  const ArchivePictureScreen({super.key, required this.picture});

  final ArchivePicture picture;

  @override
  Widget build(BuildContext context) {
    final p = picture;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: p.title,
      children: [
        LayoutBuilder(
          builder: (_, box) => InteractiveViewer(
            child: Center(
              child: _picture(
                p,
                box.maxWidth.clamp(0, 560).toDouble(),
                BoxFit.contain,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(p.when, style: _quiet),
        const SizedBox(height: 12),
        Text(p.told, style: _text),
        const SizedBox(height: 12),
        Text(p.known, style: _text),
        const SizedBox(height: 12),
        Text('Bild: ${p.by}', style: _quiet),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => _open(context, _commons(p)),
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text('Herkunft bei Wikimedia Commons'),
          ),
        ),
      ],
    );
  }
}

/// Own guess first, then the solution and what others thought.
class ArchiveQuizScreen extends StatefulWidget {
  const ArchiveQuizScreen({super.key});

  @override
  State<ArchiveQuizScreen> createState() => _ArchiveQuizScreenState();
}

class _ArchiveQuizScreenState extends State<ArchiveQuizScreen> {
  static final _pictures = archivePictures.where((p) => p.quiz).toList();
  int _at = 0;
  String? _guess;
  SharedAnswers? _others;

  @override
  void dispose() {
    _others?.dispose();
    super.dispose();
  }

  void _choose(String guess) {
    setState(() {
      _guess = guess;
      _others = SharedAnswers('foto:${_pictures[_at].asset}')..give(guess);
    });
  }

  void _next() {
    _others?.dispose();
    setState(() {
      _others = null;
      _guess = null;
      _at = (_at + 1) % _pictures.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = _pictures[_at];
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Echt oder gefälscht?',
      children: [
        Text('Bild ${_at + 1} von ${_pictures.length}. ${p.when}',
            style: _quiet),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (_, box) => Center(
            child: _picture(
              p,
              box.maxWidth.clamp(0, 480).toDouble(),
              BoxFit.contain,
              label: 'Bild ${_at + 1}',
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(p.frage.isEmpty ? p.told : p.frage, style: _text),
        const SizedBox(height: 12),
        if (_guess == null)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in const ['Echt', 'Gefälscht', 'Weiß nicht'])
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: () => _choose(g),
                  child: Text(g),
                ),
            ],
          )
        else ...[
          Text('Lösung: ${p.loesung}',
              style: _text.copyWith(color: const Color(0xFFE8D6A0))),
          const SizedBox(height: 4),
          Text(p.known, style: _text),
          const SizedBox(height: 8),
          ListenableBuilder(
            listenable: _others!,
            builder: (_, __) {
              final o = _others!;
              if (o.all.isEmpty) return const SizedBox.shrink();
              return Text(
                'So haben Mitglieder getippt: ${o.count('Echt')} echt, '
                '${o.count('Gefälscht')} gefälscht, '
                '${o.count('Weiß nicht')} unsicher.',
                style: _quiet,
              );
            },
          ),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFEBBE3A),
              foregroundColor: Colors.black,
              minimumSize: const Size(48, 48),
            ),
            onPressed: _next,
            child: const Text('Nächstes Bild'),
          ),
        ],
      ],
    );
  }
}

/// Films, audio books, files or books of the Internet Archive.
class ArchiveItemsScreen extends StatelessWidget {
  const ArchiveItemsScreen({
    super.key,
    required this.title,
    required this.items,
  });

  final String title;
  final List<ArchiveItem> items;

  void _tap(BuildContext context, ArchiveItem item) {
    if (item.seiten > 0) {
      _go(context, ArchiveReadScreen(item: item));
    } else if (item.parts.isEmpty) {
      _open(context, Uri.https('archive.org', '/details/${item.id}'));
    } else {
      _go(
        context,
        identical(items, archiveFilms)
            ? ArchiveFilmScreen(item: item)
            : ArchiveListenScreen(item: item),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WBSubPage(
      world: WBWorld.vorhang,
      title: title,
      children: [
        for (final i in items)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 6),
            leading: _cover(i, 48, 64),
            title: Text(i.title, style: _text),
            subtitle: Text(
              i.seiten > 0 ? i.sub : '${i.sub}\n${i.text}',
              style: _quiet,
            ),
            trailing: Icon(
              i.seiten > 0
                  ? Icons.chevron_right
                  : i.parts.isEmpty
                      ? Icons.open_in_new
                      : Icons.play_arrow,
              color: Colors.white54,
            ),
            onTap: () => _tap(context, i),
          ),
      ],
    );
  }
}

/// Scanned file or book: what it says, then every page to leaf through.
class ArchiveReadScreen extends StatefulWidget {
  const ArchiveReadScreen({super.key, required this.item});

  final ArchiveItem item;

  @override
  State<ArchiveReadScreen> createState() => _ArchiveReadScreenState();
}

class _ArchiveReadScreenState extends State<ArchiveReadScreen> {
  int _at = 0;

  void _to(int n) => setState(() => _at = n.clamp(0, widget.item.seiten - 1));

  @override
  Widget build(BuildContext context) {
    final i = widget.item;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: i.title,
      children: [
        Text(i.sub, style: _quiet),
        const SizedBox(height: 8),
        Text(i.text, style: _text),
        const SizedBox(height: 16),
        Semantics(
          image: true,
          label: 'Original, Seite ${_at + 1} von ${i.seiten}',
          child: AspectRatio(
            aspectRatio: 0.77,
            child: ColoredBox(
              color: const Color(0xFF15161A),
              child: InteractiveViewer(
                key: ValueKey(_at),
                maxScale: 5,
                child: Image.network(
                  i.seite(_at),
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                  loadingBuilder: (_, child, p) => p == null
                      ? child
                      : const Center(child: CircularProgressIndicator()),
                  errorBuilder: (_, __, ___) => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(_offline, style: _quiet),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Row(
          children: [
            IconButton(
              tooltip: 'Seite zurück',
              color: Colors.white,
              icon: const Icon(Icons.chevron_left),
              onPressed: _at == 0 ? null : () => _to(_at - 1),
            ),
            Expanded(
              child: Text(
                'Seite ${_at + 1} von ${i.seiten}',
                textAlign: TextAlign.center,
                style: _quiet,
              ),
            ),
            IconButton(
              tooltip: 'Seite vor',
              color: Colors.white,
              icon: const Icon(Icons.chevron_right),
              onPressed: _at == i.seiten - 1 ? null : () => _to(_at + 1),
            ),
          ],
        ),
        if (i.seiten > 12)
          Slider(
            value: _at.toDouble(),
            max: i.seiten - 1,
            divisions: i.seiten - 1,
            label: '${_at + 1}',
            activeColor: const Color(0xFFEBBE3A),
            onChanged: (v) => _to(v.round()),
          ),
        const Text('Mit zwei Fingern wird die Seite größer.', style: _quiet),
        _Origin(id: i.id),
      ],
    );
  }
}

const _offline = 'Das lädt gerade nicht. Bitte später noch einmal versuchen.';

class ArchiveFilmScreen extends StatefulWidget {
  const ArchiveFilmScreen({super.key, required this.item});

  final ArchiveItem item;

  @override
  State<ArchiveFilmScreen> createState() => _ArchiveFilmScreenState();
}

class _ArchiveFilmScreenState extends State<ArchiveFilmScreen> {
  VideoPlayerController? _film;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    VideoPlayerController? film;
    try {
      film = VideoPlayerController.networkUrl(
        widget.item.address(widget.item.parts.first.$2),
      );
      await film.initialize();
      if (!mounted) {
        await film.dispose();
        return;
      }
      setState(() => _film = film);
      // A browser may refuse to start by itself, the button still works.
      await film.play();
    } catch (_) {
      if (_film == null) {
        unawaited(film?.dispose());
        if (mounted) setState(() => _failed = true);
      }
    }
  }

  @override
  void dispose() {
    _film?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final film = _film;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: widget.item.title,
      children: [
        if (_failed)
          const Text(_offline, style: _text)
        else if (film == null)
          const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: AspectRatio(
                aspectRatio: film.value.aspectRatio,
                child: VideoPlayer(film),
              ),
            ),
          ),
          VideoProgressIndicator(
            film,
            allowScrubbing: true,
            padding: const EdgeInsets.symmetric(vertical: 14),
            colors: const VideoProgressColors(playedColor: Color(0xFFEBBE3A)),
          ),
          ValueListenableBuilder(
            valueListenable: film,
            builder: (_, v, __) => IconButton(
              iconSize: 40,
              color: Colors.white,
              tooltip: v.isPlaying ? 'Anhalten' : 'Abspielen',
              icon: Icon(v.isPlaying ? Icons.pause : Icons.play_arrow),
              onPressed: () => v.isPlaying ? film.pause() : film.play(),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(widget.item.sub, style: _quiet),
        const SizedBox(height: 4),
        Text(widget.item.text, style: _text),
        _Origin(id: widget.item.id),
      ],
    );
  }
}

class _Origin extends StatelessWidget {
  const _Origin({required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () =>
              _open(context, Uri.https('archive.org', '/details/$id')),
          icon: const Icon(Icons.open_in_new, size: 18),
          label: const Text('Herkunft: Internet Archive'),
        ),
      );
}

/// Audio book with its parts.
class ArchiveListenScreen extends StatelessWidget {
  const ArchiveListenScreen({super.key, required this.item});

  final ArchiveItem item;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: item.title,
        children: [
          Center(child: _cover(item, 160, 160)),
          const SizedBox(height: 12),
          Text(item.sub, style: _quiet),
          Text(item.text, style: _text),
          const SizedBox(height: 8),
          _PlayList(
            parts: [for (final p in item.parts) (p.$1, item.address(p.$2))],
          ),
          const Text('Vorgelesen von Freiwilligen bei LibriVox, gemeinfrei.',
              style: _quiet),
          _Origin(id: item.id),
        ],
      );
}

class _PlayList extends StatefulWidget {
  const _PlayList({required this.parts});

  final List<(String, Uri)> parts;

  @override
  State<_PlayList> createState() => _PlayListState();
}

class _PlayListState extends State<_PlayList> {
  final _player = AudioPlayer();
  StreamSubscription<PlayerState>? _states;
  int? _at;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _states = _player.playerStateStream.listen((s) {
      if (!mounted) return;
      if (s.processingState == ProcessingState.completed && !_busy) {
        final next = (_at ?? 0) + 1;
        if (next < widget.parts.length) {
          _play(next);
          return;
        }
        _at = null;
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _states?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _play(int n) async {
    if (_busy) return;
    if (_at == n) {
      _player.playing ? await _player.pause() : unawaited(_player.play());
      return;
    }
    setState(() {
      _busy = true;
      _at = n;
    });
    try {
      await _player.setUrl('${widget.parts[n].$2}');
      unawaited(_player.play());
    } catch (_) {
      _at = null;
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text(_offline)));
      }
    }
    _busy = false;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (final (n, part) in widget.parts.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: _busy && _at == n
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      _at == n && _player.playing
                          ? Icons.pause
                          : Icons.play_arrow,
                      color: const Color(0xFFE8D6A0),
                    ),
              title: PlainText(part.$1, style: _text),
              onTap: () => _play(n),
            ),
        ],
      );
}

class ArchiveSoundsScreen extends StatelessWidget {
  const ArchiveSoundsScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Rätselhafte Töne',
        children: [
          for (final s in archiveSounds) ...[
            _PlayList(parts: [(s.title, Uri.parse(s.url))]),
            Text(s.sub, style: _quiet),
            Text(s.text, style: _text),
            Text('Aufnahme: ${s.by}, über Wikimedia Commons', style: _quiet),
            const SizedBox(height: 20),
          ],
        ],
      );
}

/// Newest papers about near-death experiences from Europe PMC.
class NearDeathStudiesScreen extends StatefulWidget {
  const NearDeathStudiesScreen({super.key});

  @override
  State<NearDeathStudiesScreen> createState() => _NearDeathStudiesScreenState();
}

class _NearDeathStudiesScreenState extends State<NearDeathStudiesScreen> {
  late final Future<List<Map<String, dynamic>>> _papers = _search();

  Future<List<Map<String, dynamic>>> _search() async {
    final r = await http
        .get(
          Uri.https('www.ebi.ac.uk', '/europepmc/webservices/rest/search', {
            'query': 'TITLE:"near-death experience" OR '
                'TITLE:"near-death experiences" sort_date:y',
            'format': 'json',
            'pageSize': '25',
          }),
        )
        .timeout(const Duration(seconds: 20));
    final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    return ((data['resultList'] as Map)['result'] as List)
        .cast<Map<String, dynamic>>();
  }

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Neue Nahtod-Studien',
        children: [
          const Text(
            'Die neuesten Fachartikel, meist auf Englisch. Sie erforschen, was '
            'Menschen in Todesnähe erleben.',
            style: _text,
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _papers,
            builder: (context, s) {
              if (s.hasError) return const Text(_offline, style: _text);
              if (s.data == null) {
                return const WBListLoading();
              }
              return Column(
                children: [
                  for (final p in s.data!)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: PlainText('${p['title']}', style: _text),
                      subtitle: PlainText(
                        '${p['journalTitle'] ?? 'Vorabdruck oder Buch'}, '
                        '${p['pubYear'] ?? ''}',
                        style: _quiet,
                      ),
                      trailing:
                          const Icon(Icons.open_in_new, color: Colors.white54),
                      onTap: () => _open(
                        context,
                        Uri.https('europepmc.org',
                            '/article/${p['source']}/${p['id']}'),
                      ),
                    ),
                ],
              );
            },
          ),
          const Text('Quelle: Europe PMC', style: _quiet),
        ],
      );
}
