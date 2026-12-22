// "Deine Muster": themes that come up again and again across the reader's own
// Spirit results. Only on this phone, deletable one by one or all at once.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/spirit_muster.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';

const _world = WBWorld.energie;
const _text = TextStyle(color: Colors.white70, fontSize: 16, height: 1.45);
const _soft = TextStyle(color: Colors.white60, fontSize: 14);

/// What a theme means, in everyday words.
const musterBedeutung = {
  'Neubeginn': 'Anfangen, selbst führen, eigene Wege gehen.',
  'Verbindung': 'Nähe, Zusammenarbeit, Ausgleich zwischen Menschen.',
  'Ausdruck': 'Sprechen, gestalten, sich zeigen.',
  'Ordnung': 'Halt, Struktur, verlässliche Grundlagen.',
  'Freiheit': 'Wechsel, Reisen, Neues ausprobieren.',
  'Fürsorge': 'Für andere da sein, Familie, Zuhause.',
  'Innenschau': 'Nachdenken, lernen, allein sein können.',
  'Kraft': 'Leistung, Verantwortung, eigene Stärke.',
  'Abschluss': 'Loslassen, Mitgefühl, etwas zu Ende bringen.',
  'Eingebung': 'Gespür, Ahnungen, Träume.',
  'Aufbau': 'Große Vorhaben Schritt für Schritt umsetzen.',
  'Hingabe': 'Dienen, heilen, sich einer Sache widmen.',
  'Wandel': 'Tiefe Veränderung, Ende und Neuanfang.',
};

class DeineMusterScreen extends StatefulWidget {
  const DeineMusterScreen({super.key, this.eintraege});

  /// Entries to show without reading the phone (pictures, tests).
  final List<MusterEintrag>? eintraege;

  @override
  State<DeineMusterScreen> createState() => _DeineMusterScreenState();
}

class _DeineMusterScreenState extends State<DeineMusterScreen> {
  List<MusterEintrag>? _all;
  String? _error;

  @override
  void initState() {
    super.initState();
    final given = widget.eintraege;
    if (given != null) {
      _all = given;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final all = await SpiritMusterLog.laden();
      if (mounted) setState(() => _all = all);
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'Deine Muster konnten nicht gelesen werden. Bitte öffne die Seite '
                'noch einmal.');
      }
    }
  }

  Future<void> _remove(MusterEintrag e) async {
    if (widget.eintraege != null) {
      setState(() => _all = [...?_all]..remove(e));
      return;
    }
    await SpiritMusterLog.entfernen(e);
    await _load();
  }

  Future<void> _clearAll() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Alle Muster löschen?'),
        content: const Text('Alle gemerkten Ergebnisse auf diesem Handy werden '
            'gelöscht. Deine Berechnungen selbst bleiben.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Alle löschen')),
        ],
      ),
    );
    if (sure != true) return;
    if (widget.eintraege == null) await SpiritMusterLog.alleLoeschen();
    if (mounted) setState(() => _all = []);
  }

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  @override
  Widget build(BuildContext context) {
    final all = _all;
    final accent = context.wb.palette(_world).primary;
    return WBSubPage(
      world: _world,
      title: 'Deine Muster',
      children: [
        const Text(
          'Hier kommen die Ergebnisse deiner Spirit-Werkzeuge zusammen. '
          'Themen, die in mehreren Werkzeugen auftauchen, stehen oben. '
          'Gespeichert wird nur auf diesem Handy. Der Götter-Dialog nutzt '
          'die Ergebnisse nur, wenn du dort „Profil mitschicken“ erlaubst.',
          style: _text,
        ),
        if (_error != null) WissenFehler(_error!, onRetry: _load),
        if (all == null && _error == null)
          const WissenLaden('Ich lese deine Ergebnisse …'),
        if (all != null && all.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 18),
            child: Text(
              'Noch nichts gemerkt. Öffne zum Beispiel Numerologie, '
              'Geburtshoroskop oder Biorhythmus. Was dort unter „Rechenweg“ '
              'steht, erscheint danach hier.',
              style: _text,
            ),
          ),
        if (all != null && all.isNotEmpty) ..._content(all, accent),
      ],
    );
  }

  List<Widget> _content(List<MusterEintrag> all, Color accent) {
    final themen = musterAuswerten(all);
    final repeat = themen.where((t) => t.wiederkehrend).toList();
    final latest = [...all]..sort((a, b) => b.am.compareTo(a.am));
    return [
      const WissenTitel('Was immer wieder vorkommt'),
      if (repeat.isEmpty)
        const Text(
          'Noch kein Thema taucht in zwei Werkzeugen auf. Je mehr du '
          'berechnest, desto deutlicher wird das Bild.',
          style: _soft,
        ),
      for (final t in repeat)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: WBPanel(
            world: _world,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.thema,
                    style: TextStyle(
                        color: accent,
                        fontSize: 19,
                        fontWeight: FontWeight.w600)),
                if (musterBedeutung[t.thema] case final String m)
                  Text(m, style: _text),
                const SizedBox(height: 6),
                Text(
                  '${t.anzahl}-mal in ${t.tools.length} Werkzeugen: '
                  '${[
                    for (final e in t.eintraege)
                      '${e.tool} (${e.label} ${e.wert})'
                  ].join(', ')}.',
                  style: _soft,
                ),
              ],
            ),
          ),
        ),
      if (themen.any((t) => !t.wiederkehrend)) ...[
        const WissenTitel('Einzelne Themen'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final t in themen.where((t) => !t.wiederkehrend))
            Chip(label: Text('${t.thema} · ${t.eintraege.first.tool}')),
        ]),
      ],
      const WissenTitel('Gemerkte Ergebnisse'),
      for (final e in latest.take(60))
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('${e.tool}: ${e.label} ${e.wert}',
              style: const TextStyle(color: Colors.white, fontSize: 15)),
          subtitle: Text(
              '${_date(e.am)}${musterThemaVon(e).isEmpty ? '' : ' · ${musterThemaVon(e)}'}',
              style: _soft),
          trailing: IconButton(
            tooltip: 'Dieses Ergebnis löschen',
            icon: const Icon(Icons.delete_outline, color: Colors.white54),
            onPressed: () => _remove(e),
          ),
        ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _clearAll,
        icon: const Icon(Icons.delete_sweep_outlined),
        label: const Text('Alle Muster löschen'),
      ),
      const SizedBox(height: 8),
      const Text(
        'Jede Lehre behält ihre eigene Bedeutung: Zahlen bekommen nur in der '
        'Zahlenlehre ein Zahlenthema. Beim Maya-Tag zählt das Zeichen, beim '
        'Feng Shui der Stern, in China das Element deines Tages. Die Themen '
        'zeigen, was die Überlieferung in deinen Ergebnissen sieht, keine '
        'Vorhersage. Alles zusammen steht in „Dein Überblick“.',
        style: _soft,
      ),
    ];
  }
}
