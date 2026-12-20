import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../config/meldungsfarben.dart';
import '../../services/cloudflare_api_service.dart';
import '../../services/geplante_nachrichten.dart';
import '../wb/wb_box_decoration.dart';

/// "Heute, 18:30", "Morgen, 07:00" or "23.12., 18:00".
String planZeit(DateTime t, [DateTime? jetzt]) {
  final n = jetzt ?? DateTime.now();
  final tage = DateTime(t.year, t.month, t.day)
      .difference(DateTime(n.year, n.month, n.day))
      .inHours;
  String z(int v) => v.toString().padLeft(2, '0');
  final tag = tage == 0
      ? 'Heute'
      : (tage > 0 && tage <= 25 ? 'Morgen' : '${z(t.day)}.${z(t.month)}.');
  return '$tag, ${z(t.hour)}:${z(t.minute)}';
}

/// Plan the typed [text] for later and see or take back what is planned.
/// True when the text was planned and the field can be emptied.
Future<bool> nachrichtPlanen(
  BuildContext context, {
  required String text,
  required Color farbe,
  required Color flaeche,
  required Future<void> Function(DateTime um) planen,
  required Future<List<GeplanteNachricht>> Function() laden,
  required Future<void> Function(String id) loeschen,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: flaeche,
      shape: const WBSlabShape(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => PlanenBlatt(
        text: text,
        farbe: farbe,
        planen: planen,
        laden: laden,
        loeschen: loeschen,
      ),
    ) ??
    false;

class PlanenBlatt extends StatefulWidget {
  const PlanenBlatt({
    super.key,
    required this.text,
    required this.farbe,
    required this.planen,
    required this.laden,
    required this.loeschen,
  });

  final String text;
  final Color farbe;
  final Future<void> Function(DateTime um) planen;
  final Future<List<GeplanteNachricht>> Function() laden;
  final Future<void> Function(String id) loeschen;

  @override
  State<PlanenBlatt> createState() => _PlanenBlattState();
}

class _PlanenBlattState extends State<PlanenBlatt> {
  List<GeplanteNachricht>? _liste;
  String? _fehler;
  bool _laeuft = false;

  static const _bald = {
    'In 15 Minuten': Duration(minutes: 15),
    'In 1 Stunde': Duration(hours: 1),
    'In 3 Stunden': Duration(hours: 3),
  };

  @override
  void initState() {
    super.initState();
    _laden();
  }

  Future<void> _laden() async {
    try {
      final l = await widget.laden();
      if (mounted) setState(() => _liste = l);
    } on ChatSendRefused catch (e) {
      if (mounted) setState(() => _fehler = e.message);
    }
  }

  Future<void> _plane(DateTime um) async {
    setState(() {
      _laeuft = true;
      _fehler = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.planen(um);
      if (!mounted) return;
      Navigator.pop(context, true);
      messenger.showSnackBar(SnackBar(
        backgroundColor: meldungErfolg,
        content: Text('Geplant: ${planZeit(um)}. Die Nachricht geht auch '
            'raus, wenn die App zu ist.'),
      ));
    } on ChatSendRefused catch (e) {
      if (mounted) {
        setState(() {
          _laeuft = false;
          _fehler = e.message;
        });
      }
    }
  }

  Future<void> _andereZeit() async {
    final n = DateTime.now();
    final tag = await showDatePicker(
      context: context,
      initialDate: n,
      firstDate: n,
      lastDate: n.add(const Duration(days: 7)),
      helpText: 'An welchem Tag?',
    );
    if (tag == null || !mounted) return;
    final zeit = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(n.add(const Duration(hours: 1))),
      helpText: 'Um wie viel Uhr?',
    );
    if (zeit == null || !mounted) return;
    await _plane(
        DateTime(tag.year, tag.month, tag.day, zeit.hour, zeit.minute));
  }

  Future<void> _loesche(GeplanteNachricht m) async {
    try {
      await widget.loeschen(m.id);
      if (mounted) setState(() => _liste?.remove(m));
    } on ChatSendRefused catch (e) {
      if (mounted) setState(() => _fehler = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    const hell = TextStyle(color: Colors.white, fontSize: 16);
    final liste = _liste;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Später senden',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w700)),
            if (widget.text.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('„${widget.text}“',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 15)),
              const SizedBox(height: 16),
              for (final MapEntry(key: name, value: dauer) in _bald.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _knopf(name, planZeit(DateTime.now().add(dauer)),
                      () => _plane(DateTime.now().add(dauer))),
                ),
              _knopf('Tag und Uhrzeit wählen', 'Bis zu sieben Tage voraus',
                  _andereZeit),
              const SizedBox(height: 10),
              const Text('Sie kann bis zu fünf Minuten später ankommen.',
                  style: TextStyle(color: Colors.white60, fontSize: 13)),
            ],
            if (_fehler != null) ...[
              const SizedBox(height: 14),
              Text(_fehler!,
                  style:
                      const TextStyle(color: Color(0xFFFFB4A6), fontSize: 15)),
            ],
            if (liste != null && liste.isNotEmpty) ...[
              const SizedBox(height: 22),
              const Text('Schon geplant',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              for (final m in liste)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(m.text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: hell),
                  subtitle: Text(planZeit(m.um),
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 14)),
                  trailing: IconButton(
                    tooltip: 'Nicht senden',
                    icon:
                        const Icon(Icons.delete_outline, color: Colors.white70),
                    onPressed: () => _loesche(m),
                  ),
                ),
            ] else if (widget.text.isEmpty && liste != null) ...[
              const SizedBox(height: 12),
              const Text(
                  'Hier ist nichts geplant. Schreibe eine Nachricht und halte '
                  'dann den Senden-Knopf gedrückt.',
                  style: TextStyle(color: Colors.white70, fontSize: 15)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _knopf(String name, String unter, VoidCallback tun) => Material(
        color: widget.farbe.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: _laeuft ? null : tun,
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(children: [
              Expanded(
                child: Text(name,
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(unter,
                    textAlign: TextAlign.end,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 14)),
              ),
            ]),
          ),
        ),
      );
}
