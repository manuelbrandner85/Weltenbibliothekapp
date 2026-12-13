// Werkstatt-Bericht: was sich geaendert hat (vorher, jetzt, wo) und ob jeder
// Wunsch erfuellt ist. Alltagssprache, keine Dateinamen.
import 'package:flutter/material.dart';

import '../../services/godmode_service.dart';
import '../wb/wb_box_decoration.dart';
import 'werkstatt_live.dart';

String _norm(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r'\.(png|jpe?g|webp)$'), '')
    .replaceAll(RegExp(r'[_\-\s]+'), ' ')
    .trim();

/// Das Bild mit diesem Namen, sonst null. [vorher] sucht den alten Stand.
WerkstattBild? werkstattBild(List<WerkstattBild> shots, String name,
    {bool vorher = false}) {
  if (_norm(name).isEmpty) return null;
  for (final s in shots) {
    if (s.vorher == vorher && _norm(s.name) == _norm(name)) return s;
  }
  return null;
}

class WerkstattAenderungen extends StatelessWidget {
  final List<WerkstattAenderung> changes;
  final List<WerkstattBild> shots;
  final Color accent;
  final Widget Function(String path, BoxFit fit) bild;
  final void Function(WerkstattBild) gross;
  const WerkstattAenderungen({
    super.key,
    required this.changes,
    required this.shots,
    required this.accent,
    required this.bild,
    required this.gross,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      for (final a in changes)
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            color: Colors.white.withValues(alpha: 0.035),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a.titel,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    height: 1.3)),
            if (a.wo.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Zu finden: ${a.wo}',
                  style: TextStyle(color: accent, fontSize: 12, height: 1.4)),
            ],
            const SizedBox(height: 8),
            if (a.vorher.isNotEmpty) _zeile('Vorher', a.vorher, Colors.white60),
            if (a.jetzt.isNotEmpty) _zeile('Jetzt', a.jetzt, Colors.white),
            _bilder(a),
          ]),
        ),
    ]);
  }

  Widget _zeile(String wann, String text, Color col) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 58,
              child: Text(wann,
                  style: const TextStyle(
                      color: Colors.white54, fontSize: 12, height: 1.6))),
          Expanded(
              child: Text(text,
                  style: TextStyle(color: col, fontSize: 13, height: 1.45))),
        ]),
      );

  Widget _bilder(WerkstattAenderung a) {
    final alt = werkstattBild(shots, a.bild, vorher: true);
    final neu = werkstattBild(shots, a.bild);
    if (neu == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(children: [
        if (alt != null) ...[
          Expanded(child: _foto(alt, 'Vorher')),
          const SizedBox(width: 10),
        ],
        Expanded(child: _foto(neu, 'Jetzt')),
        if (alt == null) const Spacer(),
      ]),
    );
  }

  Widget _foto(WerkstattBild b, String unter) => Semantics(
        button: true,
        label: '$unter: ${b.name}, groß ansehen',
        child: GestureDetector(
          onTap: () => gross(b),
          child: Column(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AspectRatio(
                  aspectRatio: 0.62, child: bild(b.path, BoxFit.cover)),
            ),
            const SizedBox(height: 4),
            Text(unter,
                style: const TextStyle(color: Colors.white54, fontSize: 11.5)),
          ]),
        ),
      );
}

class WerkstattWuensche extends StatelessWidget {
  final List<WerkstattWunsch> wishes;
  final List<WerkstattBild> shots;
  final Color accent;
  final void Function(WerkstattBild) gross;
  const WerkstattWuensche({
    super.key,
    required this.wishes,
    required this.shots,
    required this.accent,
    required this.gross,
  });

  static String _stand(WerkstattWunsch w) => [
        if (!w.erledigt)
          w.status == 'teilweise'
              ? 'Nur zum Teil erfüllt.'
              : 'Noch nicht erfüllt.',
        if (w.grund.isNotEmpty) w.grund,
      ].join(' ');

  @override
  Widget build(BuildContext context) {
    return Column(children: [for (final w in wishes) _wunsch(w)]);
  }

  Widget _wunsch(WerkstattWunsch w) {
    final b = werkstattBild(shots, w.bild);
    final stand = _stand(w);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(
            w.erledigt
                ? Icons.check_circle_rounded
                : Icons.error_outline_rounded,
            semanticLabel: w.erledigt ? 'Erfüllt' : 'Nicht ganz erfüllt',
            size: 18,
            color: w.erledigt ? werkstattGruen : const Color(0xFFF2C66D)),
        const SizedBox(width: 10),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(w.wunsch,
                style: const TextStyle(
                    color: Colors.white, fontSize: 13.5, height: 1.4)),
            if (stand.isNotEmpty)
              Text(stand,
                  style: const TextStyle(
                      color: Colors.white60, fontSize: 12, height: 1.45)),
          ]),
        ),
        if (b != null)
          TextButton(
            onPressed: () => gross(b),
            style: TextButton.styleFrom(
                foregroundColor: accent, minimumSize: const Size(48, 44)),
            child: const Text('Bild'),
          ),
      ]),
    );
  }
}
