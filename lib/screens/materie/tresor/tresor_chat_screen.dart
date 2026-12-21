// Chat of the Tresor: only for people who may open it. A message can point
// to an entry; everybody can delete their own messages, the root admin all.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_interaktiv.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'tresor_bausteine.dart';
import 'tresor_raum.dart';
import 'tresor_screen.dart';

class TresorChatScreen extends StatefulWidget {
  const TresorChatScreen(
      {super.key,
      this.akten,
      this.service,
      this.zuAkte,
      this.nachrichten,
      this.ich,
      this.root = false});
  final List<TresorAkte>? akten;
  final TresorService? service;

  /// Entry the first message is about.
  final TresorAkte? zuAkte;

  /// Messages and own id for preview pictures.
  final List<TresorNachricht>? nachrichten;
  final String? ich;
  final bool root;

  @override
  State<TresorChatScreen> createState() => _TresorChatScreenState();
}

class _TresorChatScreenState extends State<TresorChatScreen> {
  TresorService get _service => widget.service ?? TresorService.instance;
  bool get _vorschau => widget.nachrichten != null;
  final _feld = TextEditingController();
  final _liste = ScrollController();
  StreamSubscription<List<TresorNachricht>>? _abo;
  List<TresorNachricht>? _nachrichten;
  Map<String, TresorAkte> _akten = const {};
  late TresorAkte? _bezug = widget.zuAkte;
  String _ich = '';
  bool _root = false;
  bool _sendet = false;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    if (_vorschau) {
      _nachrichten = widget.nachrichten;
      _ich = widget.ich ?? '';
      _root = widget.root;
    } else {
      unawaited(_wer());
      _abo = _service.chatStrom().listen((n) {
        if (!mounted) return;
        setState(() {
          _nachrichten = n;
          _fehler = null;
        });
        _nachUnten();
      }, onError: (Object _) {
        if (mounted) {
          setState(() => _fehler =
              'Der Chat ist gerade nicht erreichbar. Bitte prüfe dein Internet.');
        }
      });
    }
    unawaited(_aktenLaden());
  }

  Future<void> _wer() async {
    final st = await _service.status();
    if (mounted) {
      setState(() {
        _ich = st.ich;
        _root = st.root;
      });
    }
  }

  Future<void> _aktenLaden() async {
    try {
      final a = widget.akten ?? await _service.eintraege();
      if (mounted) setState(() => _akten = {for (final x in a) x.id: x});
    } on TresorFehler {
      // Messages still show; the entry chip then stays away.
    }
  }

  void _nachUnten() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_liste.hasClients) {
        unawaited(_liste.animateTo(_liste.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut));
      }
    });
  }

  @override
  void dispose() {
    unawaited(_abo?.cancel());
    _feld.dispose();
    _liste.dispose();
    super.dispose();
  }

  Future<void> _senden() async {
    final t = _feld.text.trim();
    if (t.isEmpty || _sendet) return;
    if (_vorschau) return;
    setState(() => _sendet = true);
    try {
      await _service.chatSenden(t, akteId: _bezug?.id);
      _feld.clear();
      setState(() => _bezug = null);
    } on TresorFehler catch (e) {
      if (mounted) tresorMeldung(context, e.text);
    } finally {
      if (mounted) setState(() => _sendet = false);
    }
  }

  Future<void> _loeschen(TresorNachricht n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Nachricht löschen?'),
        content: const Text('Sie verschwindet für alle.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Behalten')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Löschen')),
        ],
      ),
    );
    if (ok != true || _vorschau) return;
    try {
      await _service.chatLoeschen(n.id);
    } on TresorFehler catch (e) {
      if (mounted) tresorMeldung(context, e.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = _nachrichten;
    return WBScaffold(
      world: WBWorld.materie,
      appBar: WBGlassAppBar(world: WBWorld.materie, title: 'Tresor-Chat'),
      body: TresorWand(
          child: SafeArea(
        child: Column(children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
                'Nur sichtbar für alle, die den Tresor öffnen dürfen. Bitte '
                'keine Namen von Opfern und nichts über Kinder.',
                style: verborgenSub),
          ),
          Expanded(
            child: _fehler != null
                ? Center(
                    child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(_fehler!, style: verborgenText)))
                : n == null
                    ? tresorLaden
                    : n.isEmpty
                        ? const Center(
                            child: Text('Noch ist es still hier. Fang an.',
                                style: verborgenSub))
                        : ListView.builder(
                            controller: _liste,
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                            itemCount: n.length,
                            itemBuilder: (context, i) =>
                                _blase(n[i], i > 0 ? n[i - 1] : null),
                          ),
          ),
          _eingabe(),
        ]),
      )),
    );
  }

  Widget _blase(TresorNachricht m, TresorNachricht? davor) {
    final meins = m.autor == _ich && _ich.isNotEmpty;
    final akte = m.akteId == null ? null : _akten[m.akteId];
    final gleich = davor != null && davor.autor == m.autor;
    return Align(
      alignment: meins ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
        child: GestureDetector(
          onLongPress: meins || _root ? () => unawaited(_loeschen(m)) : null,
          child: Container(
            margin: EdgeInsets.only(top: gleich ? 3 : 12),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            decoration: BoxDecoration(
              color: meins ? const Color(0x33EBBE3A) : const Color(0x1AFFFFFF),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(meins ? 16 : 4),
                bottomRight: Radius.circular(meins ? 4 : 16),
              ),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (!meins && !gleich)
                Text(m.autorName,
                    style: verborgenSub.copyWith(
                        color: verborgenGold, fontWeight: FontWeight.w700)),
              if (akte != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 4),
                  child: ActionChip(
                    avatar: const Icon(Icons.description_rounded, size: 16),
                    label: Text(akte.titel,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    onPressed: () => verborgenGeh(context,
                        TresorAkteScreen(akte, service: widget.service)),
                  ),
                ),
              Text(m.text, style: verborgenText),
              const SizedBox(height: 2),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Text(_zeit(m.zeit), style: verborgenSub.copyWith(fontSize: 11)),
                if (meins || _root) ...[
                  const SizedBox(width: 6),
                  Semantics(
                    button: true,
                    label: 'Nachricht löschen',
                    child: InkWell(
                      onTap: () => unawaited(_loeschen(m)),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.delete_outline_rounded,
                            size: 15, color: Colors.white38),
                      ),
                    ),
                  ),
                ],
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  String _zeit(DateTime? t) {
    if (t == null) return '';
    String zwei(int n) => n.toString().padLeft(2, '0');
    return '${zwei(t.day)}.${zwei(t.month)}. ${zwei(t.hour)}:${zwei(t.minute)}';
  }

  Widget _eingabe() => Container(
        padding: const EdgeInsets.fromLTRB(12, 6, 8, 8),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0x1FFFFFFF))),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (_bezug != null)
            Row(children: [
              const Icon(Icons.description_rounded,
                  size: 16, color: verborgenGold),
              const SizedBox(width: 6),
              Expanded(
                child: Text('Zu: ${_bezug!.titel}',
                    style: verborgenSub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
              IconButton(
                tooltip: 'Bezug entfernen',
                onPressed: () => setState(() => _bezug = null),
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
            ]),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _feld,
                minLines: 1,
                maxLines: 4,
                maxLength: 2000,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => unawaited(_senden()),
                decoration: const InputDecoration(
                  hintText: 'Schreib etwas …',
                  counterText: '',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Senden',
              onPressed: _sendet ? null : () => unawaited(_senden()),
              icon: const Icon(Icons.send_rounded, color: verborgenGold),
            ),
          ]),
        ]),
      );
}
