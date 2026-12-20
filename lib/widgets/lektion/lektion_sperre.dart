// What is still missing: for a closed lesson and for the final test of an
// area. Shown in the list and again, with the way there, on tap.
//
// Lessons of Vorhang and Ursprung are open from the start. Only the team can
// close one for a person, so the text never promises that points or other
// lessons open it. The final test needs every lesson of its area.

import '../wb/wb_box_decoration.dart';
import '../wb/wb_material.dart';

typedef ModulZeile = Map<String, dynamic>;

String _code(ModulZeile m) => '${m['module_code'] ?? ''}';
String _titel(ModulZeile m) => '${m['title'] ?? ''}';

bool lektionFertig(ModulZeile m) => m['is_completed'] == true;

/// Finished lessons stay open, also when the team closed them later.
bool lektionGesperrt(ModulZeile m) =>
    m['is_unlocked'] == false && !lektionFertig(m);

/// Lessons before [m] that are not finished: the ones it names as its base,
/// otherwise the earlier ones of the same area. [alle] in the order shown.
List<ModulZeile> offenDavor(ModulZeile m, Iterable<ModulZeile> alle) {
  final basis = m['prerequisites'];
  final codes = basis is List
      ? {
          for (final c in basis)
            if (c is String && c != _code(m)) c
        }
      : const <String>{};
  if (codes.isNotEmpty) {
    return [
      for (final l in alle)
        if (codes.contains(_code(l)) && !lektionFertig(l)) l,
    ];
  }
  final davor = <ModulZeile>[];
  for (final l in alle) {
    if (_code(l) == _code(m)) return davor;
    if (l['branch'] == m['branch'] && !lektionFertig(l)) davor.add(l);
  }
  return davor;
}

/// "A", "A" und "B", at most [hoechstens] names.
String lektionsNamen(List<ModulZeile> liste, {int hoechstens = 2}) {
  final namen = [for (final l in liste.take(hoechstens)) '„${_titel(l)}“'];
  final rest = liste.length - namen.length;
  if (rest > 0) namen.add(rest == 1 ? 'eine weitere' : '$rest weitere');
  if (namen.length < 2) return namen.join();
  return '${namen.sublist(0, namen.length - 1).join(', ')} und ${namen.last}';
}

/// One line for the row of a closed lesson.
String sperrZeile(ModulZeile m, Iterable<ModulZeile> alle) {
  final davor = offenDavor(m, alle);
  return davor.isEmpty
      ? 'Geschlossen: Freigabe vom Team fehlt'
      : 'Freigabe vom Team fehlt. '
          'Davor offen: ${lektionsNamen(davor, hoechstens: 1)}';
}

/// One line for the final test of an area.
String pruefungFehlt(List<ModulZeile> fehlend, int gesamt) =>
    fehlend.length == 1
        ? 'Dir fehlt noch eine Lektion: ${lektionsNamen(fehlend)}.'
        : 'Dir fehlen noch ${fehlend.length} von $gesamt Lektionen: '
            '${lektionsNamen(fehlend)}.';

/// Says why [m] is closed and leads to the lessons before it.
Future<void> zeigeLektionSperre(
  BuildContext context, {
  required ModulZeile m,
  required Iterable<ModulZeile> alle,
  required ValueChanged<ModulZeile> oeffnen,
}) {
  final davor = offenDavor(m, alle);
  return _zeige(
    context,
    titel: 'Noch geschlossen',
    text: 'Das Team hat „${_titel(m)}“ für dich geschlossen. Was fehlt, ist '
        'die Freigabe vom Team. Punkte oder andere Lektionen öffnen sie '
        'nicht.'
        '${davor.isEmpty ? '' : '\n\nBis dahin kannst du hier weitermachen:'}',
    liste: davor,
    oeffnen: oeffnen,
  );
}

/// Says which lessons the final test still needs.
Future<void> zeigePruefungFehlt(
  BuildContext context, {
  required String titel,
  required List<ModulZeile> fehlend,
  required ValueChanged<ModulZeile> oeffnen,
}) =>
    _zeige(
      context,
      titel: 'Abschlussprüfung „$titel“',
      text: 'Die Prüfung öffnet sich, sobald du alle Lektionen des Bereichs '
          'geschafft hast. '
          '${fehlend.length == 1 ? 'Diese fehlt noch:' : 'Diese ${fehlend.length} fehlen noch:'}',
      liste: fehlend,
      oeffnen: oeffnen,
    );

Future<void> _zeige(
  BuildContext context, {
  required String titel,
  required String text,
  required List<ModulZeile> liste,
  required ValueChanged<ModulZeile> oeffnen,
}) =>
    showDialog<void>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF15161A),
        title: Text(titel,
            style: const TextStyle(color: Colors.white, fontSize: 18)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 15, height: 1.45)),
              for (final l in liste)
                Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      lektionGesperrt(l)
                          ? Icons.lock_outline_rounded
                          : Icons.play_circle_outline_rounded,
                      color: Colors.white70,
                    ),
                    title: Text(_titel(l),
                        style:
                            const TextStyle(color: Colors.white, fontSize: 16)),
                    subtitle: lektionGesperrt(l)
                        ? const Text('Vom Team geschlossen',
                            style:
                                TextStyle(color: Colors.white60, fontSize: 14))
                        : null,
                    onTap: lektionGesperrt(l)
                        ? null
                        : () {
                            Navigator.pop(ctx);
                            oeffnen(l);
                          },
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Schließen',
                style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
