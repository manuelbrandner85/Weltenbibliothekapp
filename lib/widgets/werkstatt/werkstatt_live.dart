// Werkstatt live: die Schritte zum Abhaken und das Tagebuch, in dem Claude in
// einfachen Saetzen erzaehlt, was er gerade tut. Technisches erst auf Tippen.
import 'package:flutter/material.dart';

import '../../services/godmode_service.dart';
import '../wb/wb_box_decoration.dart';

const werkstattGruen = Color(0xFF8DC48A);
const werkstattRot = Color(0xFFE38B7C);

String werkstattUhr(DateTime? d) => d == null
    ? ''
    : '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';

/// Liste der Schritte. Der laufende Schritt ist hervorgehoben.
class WerkstattSchritte extends StatelessWidget {
  final List<WerkstattSchritt> steps;
  final Color accent;
  const WerkstattSchritte(
      {super.key, required this.steps, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      for (final s in steps)
        Semantics(
          label: '${s.text}, '
              '${s.fertig ? 'fertig' : s.laeuft ? 'läuft gerade' : 'kommt noch'}',
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(
                  s.fertig
                      ? Icons.check_circle_rounded
                      : (s.laeuft
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked_rounded),
                  size: 18,
                  color: s.fertig
                      ? werkstattGruen
                      : (s.laeuft ? accent : Colors.white24)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(s.text,
                    style: TextStyle(
                        color: s.laeuft
                            ? Colors.white
                            : (s.fertig ? Colors.white60 : Colors.white54),
                        fontSize: 13.5,
                        fontWeight:
                            s.laeuft ? FontWeight.w600 : FontWeight.w400,
                        height: 1.35)),
              ),
            ]),
          ),
        ),
    ]);
  }
}

/// Das Tagebuch. Kleine Arbeitsschritte hintereinander stehen in einer Zeile;
/// ein Tipp zeigt sie einzeln mit den technischen Einzelheiten.
class WerkstattTagebuch extends StatefulWidget {
  final List<WerkstattEreignis> events;
  final bool laeuft;
  final Color accent;
  final Widget Function(String path, BoxFit fit) bild;
  final void Function(WerkstattBild) gross;

  /// So viele Eintraege stehen sofort da, aeltere auf Tippen.
  final int sichtbar;

  const WerkstattTagebuch({
    super.key,
    required this.events,
    required this.laeuft,
    required this.accent,
    required this.bild,
    required this.gross,
    this.sichtbar = 8,
  });

  @override
  State<WerkstattTagebuch> createState() => _WerkstattTagebuchState();
}

class _WerkstattTagebuchState extends State<WerkstattTagebuch> {
  bool _alle = false;
  final Set<int> _offen = {};

  List<List<WerkstattEreignis>> _gruppen() {
    final out = <List<WerkstattEreignis>>[];
    for (final e in widget.events) {
      if (e.kind == 'aktiv' &&
          out.isNotEmpty &&
          out.last.first.kind == 'aktiv') {
        out.last.add(e);
      } else {
        out.add([e]);
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final g = _gruppen();
    final ab =
        _alle || g.length <= widget.sichtbar ? 0 : g.length - widget.sichtbar;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (ab > 0)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => setState(() => _alle = true),
            style: TextButton.styleFrom(
                foregroundColor: widget.accent,
                padding: EdgeInsets.zero,
                minimumSize: const Size(48, 44)),
            child: Text(
                ab == 1 ? '1 früherer Eintrag' : '$ab frühere Einträge zeigen'),
          ),
        ),
      for (var i = ab; i < g.length; i++)
        _eintrag(g[i], letzter: i == g.length - 1),
    ]);
  }

  Widget _eintrag(List<WerkstattEreignis> g, {required bool letzter}) {
    final e = g.first;
    switch (e.kind) {
      case 'aktiv':
        return _arbeit(g, jetzt: letzter && widget.laeuft);
      case 'nachricht':
      case 'frage':
        return _vonMir(e);
      case 'bild':
        return _bild(e);
      case 'antwort':
        return _zeile(e, widget.accent, Icons.chat_bubble_outline);
      case 'phase':
        return _zeile(e, widget.accent, Icons.check_rounded);
      case 'fehler':
        return _zeile(e, werkstattRot, Icons.error_outline_rounded);
      default:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                child: Text(e.text,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 13.5, height: 1.45))),
            const SizedBox(width: 8),
            _zeit(e),
          ]),
        );
    }
  }

  Widget _zeit(WerkstattEreignis e) => Text(werkstattUhr(e.wann),
      style: const TextStyle(color: Colors.white54, fontSize: 11, height: 1.8));

  Widget _arbeit(List<WerkstattEreignis> g, {required bool jetzt}) {
    final id = g.first.id;
    final offen = _offen.contains(id);
    final mehr = g.length - 1;
    final text = mehr == 0 || jetzt
        ? g.last.text
        : '${g.last.text} (und $mehr ${mehr == 1 ? 'Handgriff' : 'Handgriffe'} davor)';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Semantics(
        button: true,
        expanded: offen,
        child: InkWell(
          onTap: () =>
              setState(() => offen ? _offen.remove(id) : _offen.add(id)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(children: [
              Icon(jetzt ? Icons.radio_button_checked : Icons.build_rounded,
                  size: 14, color: jetzt ? widget.accent : Colors.white38),
              const SizedBox(width: 9),
              Expanded(
                child: Text(text,
                    style: TextStyle(
                        color: jetzt ? widget.accent : Colors.white54,
                        fontSize: 12.5,
                        height: 1.35)),
              ),
              Icon(
                  offen ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                  size: 18,
                  color: Colors.white38),
            ]),
          ),
        ),
      ),
      if (offen)
        Padding(
          padding: const EdgeInsets.only(left: 23, bottom: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final e in g)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                    '${werkstattUhr(e.wann)}  ${e.text}'
                    '${e.detail.isEmpty ? '' : '\n${e.detail}'}',
                    style: const TextStyle(
                        color: Colors.white54, fontSize: 11.5, height: 1.4)),
              ),
          ]),
        ),
    ]);
  }

  Widget _vonMir(WerkstattEreignis e) => Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.only(left: 40, top: 6, bottom: 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: WBBoxDecoration(
                color: widget.accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(e.text,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 13.5, height: 1.4)),
            ),
            const SizedBox(height: 3),
            Text(e.gelesen ? 'Gelesen' : 'Gesendet',
                style: const TextStyle(color: Colors.white54, fontSize: 11)),
          ]),
        ),
      );

  Widget _bild(WerkstattEreignis e) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Semantics(
          button: true,
          label: 'Bild ${e.text}, groß ansehen',
          child: GestureDetector(
            onTap: () => widget.gross(WerkstattBild(e.text, e.detail)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                    width: 84,
                    height: 150,
                    child: widget.bild(e.detail, BoxFit.cover)),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Text('${e.text}\nAntippen zum Vergrößern',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12.5, height: 1.5))),
            ]),
          ),
        ),
      );

  Widget _zeile(WerkstattEreignis e, Color col, IconData icon) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 16, color: col),
          ),
          const SizedBox(width: 9),
          Expanded(
              child: Text(e.text,
                  style: TextStyle(
                      color: e.kind == 'fehler' ? col : Colors.white,
                      fontSize: 13.5,
                      fontWeight: e.kind == 'phase'
                          ? FontWeight.w600
                          : FontWeight.w400,
                      height: 1.45))),
          const SizedBox(width: 8),
          _zeit(e),
        ]),
      );
}
