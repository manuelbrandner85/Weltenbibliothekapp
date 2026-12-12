// "Passende Gesprächspartner": members who dig into the same topics. Off by
// default; both sides must switch it on. Switching it off deletes the stored
// topics at once. Only the name and the shared topics are shown.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/recherche_abo_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'rt_staerke.dart';

class PartnerScreen extends StatefulWidget {
  const PartnerScreen(
      {super.key, this.store, this.initialInterests, this.initialPartners});

  final RechercheAboStore? store;
  final RtInterests? initialInterests;
  final List<RtPartner>? initialPartners;

  @override
  State<PartnerScreen> createState() => _PartnerScreenState();
}

class _PartnerScreenState extends State<PartnerScreen> {
  late final RechercheAboStore _store =
      widget.store ?? RechercheAboService.instance;
  final _input = TextEditingController();
  bool _optedIn = false;
  List<String> _topics = [];
  List<RtPartner>? _partners;
  bool _loaded = false;
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    final i = widget.initialInterests;
    if (i != null) {
      _optedIn = i.optedIn;
      _topics = [...i.topics];
      _partners = widget.initialPartners;
      _loaded = true;
    } else {
      // After the first frame: _load may call setState right away.
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    if (!_store.signedIn) {
      setState(() {
        _loaded = true;
        _message = 'Dafür musst du angemeldet sein.';
      });
      return;
    }
    try {
      final i = await _store.interests();
      var topics = i.topics;
      // Suggest the watched topics the first time.
      if (!i.optedIn && topics.isEmpty) {
        topics = rtCleanTopics(
            (await _store.watches()).map((w) => w.topic).toList());
      }
      final p = i.optedIn ? await _store.partners() : null;
      if (!mounted) return;
      setState(() {
        _optedIn = i.optedIn;
        _topics = topics;
        _partners = p;
        _loaded = true;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loaded = true;
          _message = 'Das ließ sich gerade nicht laden.';
        });
      }
    }
  }

  Future<void> _save(bool optedIn) async {
    if (optedIn && _topics.isEmpty) {
      setState(() => _message = 'Trag zuerst mindestens ein Thema ein.');
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await _store.setInterests(optedIn, _topics);
      final p = optedIn ? await _store.partners() : null;
      if (!mounted) return;
      setState(() {
        _optedIn = optedIn;
        _partners = p;
        if (!optedIn) _message = 'Aus. Deine Themen sind gelöscht.';
      });
    } catch (_) {
      if (mounted) setState(() => _message = 'Speichern ging gerade nicht.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _addTopic() {
    final t = _input.text.trim();
    final next = rtCleanTopics([..._topics, t]);
    if (next.length == _topics.length) {
      setState(() => _message =
          'Ein Thema braucht 3 bis 60 Zeichen, höchstens zehn Themen.');
      return;
    }
    _input.clear();
    setState(() {
      _topics = next;
      _message = null;
    });
    if (_optedIn) _save(true);
  }

  void _removeTopic(String t) {
    setState(() => _topics = [..._topics]..remove(t));
    if (_optedIn) _save(_topics.isNotEmpty);
  }

  @override
  Widget build(BuildContext context) {
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Gesprächspartner',
      children: [
        const Text(
          'Finde Mitglieder, die zu denselben Themen recherchieren. Das klappt nur, '
          'wenn ihr beide hier zustimmt. Andere sehen dann deinen Namen und eure '
          'gemeinsamen Themen, sonst nichts.',
          style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.45),
        ),
        const SizedBox(height: 14),
        if (!_loaded)
          const LinearProgressIndicator()
        else ...[
          RtCardBox(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _optedIn,
              onChanged: _busy || !_store.signedIn ? null : _save,
              title: const Text('Ich möchte gefunden werden',
                  style: TextStyle(color: Colors.white, fontSize: 15)),
              subtitle: Text(
                  _optedIn ? 'An' : 'Aus. Ausschalten löscht deine Themen.',
                  style: rtGrey),
            ),
          ),
          const RtHeading(Icons.source, 'Meine Themen', sub: 'Höchstens zehn.'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in _topics)
                InputChip(
                  label: PlainText(t),
                  onDeleted: () => _removeTopic(t),
                  deleteButtonTooltipMessage: 'Thema entfernen',
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  onSubmitted: (_) => _addTopic(),
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Thema hinzufügen',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Hinzufügen',
                icon: const Icon(Icons.add, color: rtGold),
                onPressed: _addTopic,
              ),
            ],
          ),
          if (_message != null) ...[
            const SizedBox(height: 10),
            Text(_message!, style: rtGrey),
          ],
          if (_optedIn) ...[
            const RtHeading(Icons.people_outline, 'Passende Mitglieder'),
            if (_partners == null || _partners!.isEmpty)
              const Text(
                'Noch niemand mit denselben Themen hat zugestimmt. Schau später wieder vorbei.',
                style: rtGrey,
              )
            else
              for (final p in _partners!)
                RtCardBox(
                  child: Row(
                    children: [
                      const Icon(Icons.person_outline, color: rtGold, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PlainText(p.name,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600)),
                            PlainText('Gemeinsam: ${p.shared.join(', ')}',
                                style: rtGrey),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 8),
            const Text(
              'Schreib sie im Welt-Chat an, zum Beispiel mit @Name.',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
          ],
        ],
      ],
    );
  }
}
