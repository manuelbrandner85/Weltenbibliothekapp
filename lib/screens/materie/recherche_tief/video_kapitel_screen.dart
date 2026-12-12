// "Kapitel und Aussagen": chapters and key points of a video from freely
// available subtitles, with a jump to the spot, and the factual claims in it
// linked to "Stimmt das?". Sources of the text, in this order: a transcript
// the member pastes, subtitle files in the Internet Archive, chapters from the
// video description. Nothing is recorded or downloaded from YouTube.
//
// Opened from the video card in the Kaninchenbau.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/recherche_tief_service.dart';
import '../../../services/youtube_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/youtube_player_inline.dart';
import '../claim_check_screen.dart' show ClaimCheckView;
import 'rt_staerke.dart';

class VideoKapitelScreen extends StatefulWidget {
  const VideoKapitelScreen({
    super.key,
    required this.video,
    this.archiveId = '',
    this.service,
    this.initial,
    this.player = true,
  });

  final YoutubeVideo video;

  /// Identifier of the same video in the Internet Archive, if known.
  final String archiveId;
  final RechercheTiefService? service;
  final RtVideo? initial;

  /// False in tests: the web player needs a real device.
  final bool player;

  @override
  State<VideoKapitelScreen> createState() => _VideoKapitelScreenState();
}

class _VideoKapitelScreenState extends State<VideoKapitelScreen> {
  late final RechercheTiefService _service =
      widget.service ?? RechercheTiefService();
  final _transcript = TextEditingController();
  RtVideo? _result;
  bool _busy = false;
  String? _message;
  int _start = 0;
  int _jumps = 0;
  final Set<int> _checking = {};
  bool _showPaste = false;

  @override
  void initState() {
    super.initState();
    _result = widget.initial;
    if (_result == null)
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _transcript.dispose();
    super.dispose();
  }

  Future<void> _load({bool withTranscript = false}) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final r = await _service.video(
        youtubeId: widget.video.videoId,
        archiveId: widget.archiveId,
        transcript: withTranscript ? _transcript.text : '',
        title: widget.video.title,
        description: widget.video.description,
      );
      if (!mounted) return;
      setState(() {
        _result = r;
        if (withTranscript && r.from != 'eingefuegt') {
          _message = 'Im eingefügten Text standen keine Zeitmarken wie „1:23“. '
              'Kopier das Transkript mit Zeitangaben.';
        }
      });
    } on RtNetError catch (e) {
      if (mounted) setState(() => _message = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _jump(int second) => setState(() {
        _start = second;
        _jumps++;
      });

  @override
  Widget build(BuildContext context) {
    final r = _result;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Kapitel und Aussagen',
      children: [
        if (widget.player)
          YoutubePlayerInline(
            key: ValueKey('${widget.video.videoId}-$_jumps'),
            video: widget.video,
            start: _start,
          )
        else
          PlainText(widget.video.title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600)),
        const SizedBox(height: 14),
        if (_busy) ...[
          const LinearProgressIndicator(),
          const SizedBox(height: 8),
          const Text('Untertitel und Beschreibung werden gelesen …',
              style: rtGrey),
        ],
        if (_message != null) ...[
          const SizedBox(height: 8),
          Text(_message!, style: rtGrey),
        ],
        if (r != null) ..._resultView(r),
        const RtHeading(Icons.description, 'Transkript einfügen',
            sub:
                'In der YouTube-App: Beschreibung öffnen, „Transkript anzeigen“, '
                'alles markieren und hier einfügen. Die Zeitmarken bleiben dabei erhalten.'),
        if (!_showPaste)
          RtLoadButton(
              label: 'Transkript einfügen',
              busy: false,
              onPressed: () => setState(() => _showPaste = true))
        else ...[
          TextField(
            controller: _transcript,
            minLines: 4,
            maxLines: 10,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: const InputDecoration(
              hintText: '0:00 Willkommen …\n0:42 Heute geht es um …',
              hintStyle: TextStyle(color: Colors.white38),
              filled: true,
              fillColor: rtCard,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          RtLoadButton(
            label: 'Kapitel und Aussagen erstellen',
            busy: _busy,
            onPressed: () => _load(withTranscript: true),
          ),
        ],
      ],
    );
  }

  List<Widget> _resultView(RtVideo r) => [
        if (r.fromLabel.isNotEmpty)
          Text('Kapitel ${r.fromLabel}.',
              style: const TextStyle(color: Colors.white54, fontSize: 13)),
        if (r.note.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(r.note, style: rtGrey),
        ],
        RtHeading(Icons.timeline, 'Kapitel',
            sub: r.chapters.isEmpty
                ? 'Keine Kapitel gefunden.'
                : 'Tippe auf eine Zeit, um dorthin zu springen.'),
        for (final c in r.chapters)
          RtCardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: widget.player ? () => _jump(c.start) : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.play_arrow, color: rtGold, size: 18),
                        const SizedBox(width: 6),
                        Text(c.clock,
                            style: const TextStyle(
                                color: rtGold,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()])),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PlainText(c.title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                ),
                for (final p in c.points)
                  Padding(
                    padding: const EdgeInsets.only(left: 24, top: 4),
                    child: PlainText(p, style: rtGrey),
                  ),
              ],
            ),
          ),
        if (r.claims.isNotEmpty) ...[
          const RtHeading(Icons.fact_check, 'Behauptungen im Video',
              sub:
                  'Tatsachen, die im Video genannt werden. Prüf sie mit „Stimmt das?“.'),
          for (var i = 0; i < r.claims.length; i++) _claimCard(i, r.claims[i]),
        ],
      ];

  Widget _claimCard(int i, RtClaim c) => RtCardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const RtStrengthBadge(RtStrength.offen),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: widget.player ? () => _jump(c.start) : null,
                  child: Text('bei ${c.clock}'),
                ),
              ],
            ),
            PlainText(c.claim, style: rtBody),
            const SizedBox(height: 4),
            PlainText('Im Video: „${c.quote}“',
                style: const TextStyle(
                    color: Colors.white54, fontSize: 13, height: 1.4)),
            if (_checking.contains(i))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ClaimCheckView(c.claim, key: ValueKey('claim-$i')),
              )
            else
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _checking.add(i)),
                  icon: const Icon(Icons.fact_check, size: 16, color: rtGold),
                  label: const Text('Stimmt das?'),
                ),
              ),
          ],
        ),
      );
}
