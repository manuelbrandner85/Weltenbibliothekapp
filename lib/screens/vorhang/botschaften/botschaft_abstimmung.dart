// Vote on one case. The numbers stay hidden until the reader has voted.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/botschaften_service.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/welten/wissen_bausteine.dart';

const _gold = Color(0xFFEBBE3A);

class BotschaftAbstimmung extends StatefulWidget {
  const BotschaftAbstimmung({
    super.key,
    required this.fall,
    this.service,
    this.initial,
  });

  final String fall;
  final BotschaftenService? service;

  /// Skips loading, for tests and pictures.
  final BotschaftStimmen? initial;

  @override
  State<BotschaftAbstimmung> createState() => _BotschaftAbstimmungState();
}

class _BotschaftAbstimmungState extends State<BotschaftAbstimmung> {
  late final BotschaftenService _svc = widget.service ?? BotschaftenService();
  late BotschaftStimmen? _stimmen = widget.initial;
  String? _error;
  String? _sending;

  @override
  void initState() {
    super.initState();
    if (_stimmen == null) _load();
  }

  Future<void> _load() async {
    try {
      final s = await _svc.laden(widget.fall);
      if (mounted) setState(() => _stimmen = s);
    } on BotschaftFehler catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _retry() {
    setState(() => _error = null);
    _load();
  }

  Future<void> _vote(String antwort) async {
    if (_sending != null || _stimmen?.eigene == antwort) return;
    setState(() {
      _sending = antwort;
      _error = null;
    });
    try {
      final s = await _svc.abstimmen(widget.fall, antwort);
      if (mounted) setState(() => _stimmen = s);
    } on BotschaftFehler catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _stimmen;
    return WBPanel(
      world: WBWorld.vorhang,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Was meinst du?',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text(
          s?.eigene == null
              ? 'Wie die anderen abgestimmt haben, siehst du nach deiner '
                  'eigenen Stimme.'
              : 'Du kannst deine Stimme jederzeit ändern.',
          style: const TextStyle(
              color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4),
        ),
        const SizedBox(height: 8),
        if (s == null && _error == null)
          const WissenLaden('Die Abstimmung wird geladen …')
        else if (s != null) ...[
          for (final e in botschaftAntworten.entries)
            _Antwort(
              label: e.value,
              chosen: (_sending ?? s.eigene) == e.key,
              count: s.eigene == null ? null : s.summen[e.key] ?? 0,
              total: s.gesamt,
              onTap: _sending == null ? () => _vote(e.key) : null,
            ),
          if (s.eigene != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                s.gesamt == 1
                    ? 'Bisher hat eine Person abgestimmt: du.'
                    : '${s.gesamt} Stimmen. Das ist eine Umfrage unter '
                        'Lesern, kein Beweis.',
                style: const TextStyle(
                    color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4),
              ),
            ),
        ],
        if (_error != null)
          WissenFehler(_error!, onRetry: s == null ? _retry : null),
      ]),
    );
  }
}

class _Antwort extends StatelessWidget {
  const _Antwort({
    required this.label,
    required this.chosen,
    required this.count,
    required this.total,
    required this.onTap,
  });

  final String label;
  final bool chosen;

  /// Null hides the result.
  final int? count;
  final int total;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = count;
    final share = c == null || total == 0 ? 0.0 : c / total;
    final percent = '${(share * 100).round()} %';
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: chosen,
      label: c == null ? label : '$label, $percent',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              Icon(
                chosen
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 22,
                color: chosen ? _gold : Colors.white54,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(label,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 16)),
                      ),
                      if (c != null)
                        Text(percent,
                            style: const TextStyle(
                                color: Color(0xFFB9B6BE), fontSize: 15)),
                    ]),
                    if (c != null) ...[
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: SizedBox(
                          height: 5,
                          width: double.infinity,
                          child: Stack(fit: StackFit.expand, children: [
                            const ColoredBox(color: Color(0xFF2A2B31)),
                            FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: share.clamp(0.0, 1.0),
                              child: ColoredBox(
                                  color: chosen ? _gold : Colors.white54),
                            ),
                          ]),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
