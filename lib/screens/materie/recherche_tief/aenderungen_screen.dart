// "Was hat sich geändert?": two archived versions of a web page from the
// Wayback Machine, compared sentence by sentence. Opened from the Wayback card
// in the Kaninchenbau. The worker loads one version after the other, so the
// archive is never asked twice at the same time.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/recherche_tief_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'rt_staerke.dart';

/// One archived version: 14-digit stamp and day.
class RtVersion {
  const RtVersion(this.stamp, this.day);
  final String stamp;
  final DateTime day;
}

String rtDay(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

class AenderungenScreen extends StatefulWidget {
  const AenderungenScreen({
    super.key,
    required this.url,
    required this.versions,
    this.service,
    this.initial,
  });

  final String url;

  /// Newest first, as the Wayback card lists them.
  final List<RtVersion> versions;
  final RechercheTiefService? service;
  final RtDiff? initial;

  @override
  State<AenderungenScreen> createState() => _AenderungenScreenState();
}

class _AenderungenScreenState extends State<AenderungenScreen> {
  late final RechercheTiefService _service =
      widget.service ?? RechercheTiefService();
  late String _from;
  late String _to;
  RtDiff? _diff;
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    final v = widget.versions;
    _from = v.isEmpty ? '' : v.last.stamp;
    _to = v.length > 1 ? v.first.stamp : 'live';
    _diff = widget.initial;
  }

  Future<void> _compare() async {
    if (_from.isEmpty || _from == _to) {
      setState(() => _message = 'Bitte zwei verschiedene Stände wählen.');
      return;
    }
    // The older one always goes first.
    var a = _from;
    var b = _to;
    if (b != 'live' && b.compareTo(a) < 0) {
      final t = a;
      a = b;
      b = t;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final d = await _service.vergleich(widget.url, a, b);
      if (mounted) setState(() => _diff = d);
    } on RtNetError catch (e) {
      if (mounted) setState(() => _message = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  List<DropdownMenuItem<String>> _items({bool live = false}) => [
        if (live)
          const DropdownMenuItem(
              value: 'live', child: Text('Heute (Live-Seite)')),
        for (final v in widget.versions)
          DropdownMenuItem(value: v.stamp, child: Text(rtDay(v.day))),
      ];

  Widget _picker(String label, String value, ValueChanged<String> onChanged,
          {bool live = false}) =>
      Expanded(
        child: DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          dropdownColor: rtCard,
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(color: Colors.white70),
          ),
          items: _items(live: live),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    final d = _diff;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Was hat sich geändert?',
      children: [
        PlainText(widget.url,
            style: const TextStyle(
                color: rtGold, fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        const Text(
          'Zwei Stände der Seite aus der Wayback Machine, Satz für Satz verglichen. '
          'Gestrichenes, Neues und Umformuliertes steht nebeneinander.',
          style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.45),
        ),
        const SizedBox(height: 14),
        if (widget.versions.isEmpty)
          const Text('Für diese Seite gibt es keine archivierten Stände.',
              style: rtGrey)
        else ...[
          Row(
            children: [
              _picker('Älterer Stand', _from, (v) => setState(() => _from = v)),
              const SizedBox(width: 12),
              _picker('Neuerer Stand', _to, (v) => setState(() => _to = v),
                  live: true),
            ],
          ),
          const SizedBox(height: 12),
          RtLoadButton(label: 'Vergleichen', busy: _busy, onPressed: _compare),
        ],
        if (_busy) ...[
          const SizedBox(height: 10),
          const LinearProgressIndicator(),
          const SizedBox(height: 6),
          const Text('Das Archiv wird nacheinander gefragt, das dauert etwas.',
              style: rtGrey),
        ],
        if (_message != null) ...[
          const SizedBox(height: 10),
          Text(_message!, style: rtGrey),
        ],
        if (d != null) ..._result(d),
      ],
    );
  }

  List<Widget> _result(RtDiff d) {
    if (d.error.isNotEmpty)
      return [const SizedBox(height: 12), Text(d.error, style: rtGrey)];
    return [
      const SizedBox(height: 18),
      Text(
        '${d.count('entfernt')} gestrichen · ${d.count('neu')} neu · '
        '${d.count('geaendert')} umformuliert · ${d.same} gleich geblieben',
        style: const TextStyle(
            color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
      ),
      RtSourceLine('Älterer Stand im Archiv', d.fromUrl),
      RtSourceLine('Neuerer Stand', d.toUrl),
      if (d.truncated)
        const Text(
            'Die Seite ist sehr lang, verglichen wurden die ersten 1000 Sätze.',
            style: rtGrey),
      if (d.ops.length <
          d.count('entfernt') + d.count('neu') + d.count('geaendert'))
        Text('Hier stehen die ersten ${d.ops.length} Änderungen.',
            style: rtGrey),
      const SizedBox(height: 10),
      if (d.ops.isEmpty)
        const Text('Der Text ist gleich geblieben.', style: rtGrey),
      for (final o in d.ops) _op(o),
    ];
  }

  Widget _op(RtDiffOp o) {
    final (label, color) = switch (o.op) {
      'entfernt' => ('Gestrichen', const Color(0xFFD9A28C)),
      'neu' => ('Neu', rtGold),
      _ => ('Umformuliert', const Color(0xFFD8D2C4)),
    };
    return RtCardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          if (o.op == 'geaendert')
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _text('Vorher', o.before, strike: true)),
                  const VerticalDivider(color: Colors.white12, width: 18),
                  Expanded(child: _text('Nachher', o.after)),
                ],
              ),
            )
          else
            _text('', o.op == 'entfernt' ? o.before : o.after,
                strike: o.op == 'entfernt'),
        ],
      ),
    );
  }

  Widget _text(String label, String text, {bool strike = false}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty)
            Text(label,
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
          PlainText(
            text,
            style: TextStyle(
              color: strike ? Colors.white60 : Colors.white,
              fontSize: 14,
              height: 1.4,
              decoration: strike ? TextDecoration.lineThrough : null,
              decorationColor: Colors.white38,
            ),
          ),
        ],
      );
}
