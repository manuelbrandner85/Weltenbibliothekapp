// "Deine Praxis": all practices of the Spirit tools in one view. Days in a
// row, minutes per week, favourite practices and what they do to your mood.

import 'dart:async';

import '../../services/spirit_praxis.dart';
import '../../widgets/energie/geburt_seite.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_material.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import 'ausbau/kraftort_heute_teile_screen.dart';

class DeinePraxisScreen extends StatefulWidget {
  const DeinePraxisScreen({super.key, this.vorschau, this.jetzt});

  /// Entries for preview pictures instead of the saved ones.
  final List<PraxisEintrag>? vorschau;

  /// "Today" for preview pictures.
  final DateTime? jetzt;

  @override
  State<DeinePraxisScreen> createState() => _DeinePraxisScreenState();
}

class _DeinePraxisScreenState extends State<DeinePraxisScreen> {
  List<PraxisEintrag>? _alle;

  @override
  void initState() {
    super.initState();
    final v = widget.vorschau;
    if (v != null) {
      _alle = v;
    } else {
      unawaited(_laden());
    }
  }

  Future<void> _laden() async {
    final a = await SpiritPraxis.alle();
    if (mounted) setState(() => _alle = a);
  }

  DateTime get _jetzt => widget.jetzt ?? DateTime.now();

  @override
  Widget build(BuildContext context) {
    final alle = _alle;
    return AusbauSeite(
      titel: 'Deine Praxis',
      children: alle == null
          ? const [
              SizedBox(height: 80),
              Center(child: CircularProgressIndicator()),
            ]
          : alle.isEmpty
              ? _leer()
              : _inhalt(alle),
    );
  }

  List<Widget> _leer() => [
        const Text(
            'Hier siehst du bald, wie oft und wie lange du übst und was dir '
            'guttut.',
            style: geburtText),
        const SizedBox(height: 10),
        const Text(
            'Jede Übung mit Uhr zählt: Meditation, Atemmeister, Atem '
            'anhalten, Atem und Herz, Erdung, Mudras, Mantras, Körperreise, '
            'Qigong und mehr. Vorher und nachher fragt die App kurz nach '
            'deiner Stimmung. Das kannst du auch überspringen.',
            style: geburtKlein),
        const AusbauHinweis(
            'Deine Übungsdaten bleiben auf deinem Handy und gehen nicht ins '
            'Internet.',
            icon: Icons.info_outline),
        const SizedBox(height: 16),
        const SpiritForYou(
          meaning: 'Noch ist hier nichts eingetragen. Das ist ein guter '
              'Anfang: Du entscheidest jetzt, was du ausprobierst.',
          today: 'Nimm dir fünf Minuten für die Meditation oder den '
              'Atemmeister. Danach steht hier dein erster Tag.',
          tool: 'Meditation',
          toolLabel: 'Zur Meditation',
        ),
      ];

  List<Widget> _inhalt(List<PraxisEintrag> alle) {
    final jetzt = _jetzt;
    final serie = praxisSerie(alle, jetzt);
    final heute = alle.any((e) =>
        e.wann.year == jetzt.year &&
        e.wann.month == jetzt.month &&
        e.wann.day == jetzt.day);
    final wochen = minutenJeWoche(alle, jetzt);
    final diese = wochen.last.minuten;
    final liebste = lieblingsUebungen(alle);
    final wirkung = stimmungsWirkung(alle);
    final gesamt = alle.fold<int>(0, (s, e) => s + e.minuten);
    final besteWirkung = wirkung.where((w) => (w.schnitt ?? 0) > 0.05);
    return [
      Row(
        children: [
          Expanded(
              child: _zahl(
                  serie == 1 ? '1 Tag' : '$serie Tage', 'in Folge geübt')),
          const SizedBox(width: 10),
          Expanded(child: _zahl(minutenText(diese), 'diese Woche')),
        ],
      ),
      const SizedBox(height: 8),
      Text(
          heute
              ? 'Heute hast du schon geübt.'
              : serie > 0
                  ? 'Heute ist noch offen. Eine kurze Übung hält deine Serie.'
                  : 'Heute ist noch offen.',
          style: geburtKlein),
      Text(
          'Insgesamt ${alle.length == 1 ? '1 Übung' : '${alle.length} Übungen'}'
          ', ${minutenText(gesamt).replaceFirst(RegExp(r'\.$'), '')}.',
          style: geburtKlein),
      const WissenTitel('Minuten je Woche'),
      _wochenBalken(wochen),
      const WissenTitel('Deine liebsten Übungen'),
      for (final l in liebste)
        _zeile(
          l.werkzeug,
          '${l.anzahl == 1 ? '1 Mal' : '${l.anzahl} Mal'}, '
          '${minutenText(l.minuten)}',
        ),
      const WissenTitel('Was dir guttut'),
      const Text(
          'Vorher und nachher fragt die App nach deiner Stimmung, von 1 '
          '(sehr schwer) bis 5 (sehr gut). Hier steht der Durchschnitt '
          'nachher minus vorher. Ab drei Übungen mit beiden Antworten.',
          style: geburtKlein),
      const SizedBox(height: 6),
      if (wirkung.isEmpty)
        const Text(
            'Noch keine Übung mit Stimmung vorher und nachher. Beantworte '
            'die kurze Frage beim nächsten Mal.',
            style: geburtText),
      for (final w in wirkung)
        _zeile(
          w.werkzeug,
          w.schnitt == null
              ? 'Noch zu wenig Daten (${w.anzahl} von $stimmungMindestens)'
              : 'Im Schnitt ${stimmungsText(w.schnitt!)} '
                  '(${w.anzahl} Mal)',
        ),
      const WissenTitel('Zuletzt'),
      for (final e in alle.reversed.take(10))
        _zeile(
          e.werkzeug,
          '${datumLang(e.wann)}, ${uhrzeit(e.wann)} Uhr · '
          '${minutenText(e.minuten)}',
        ),
      const AusbauHinweis(
          'Deine Übungsdaten bleiben auf deinem Handy. Was du unten ins '
          'Tagebuch schreibst, wird bei Anmeldung mit deinem Konto '
          'gesichert.'),
      const SizedBox(height: 16),
      SpiritForYou(
        meaning: besteWirkung.isNotEmpty
            ? '${besteWirkung.first.werkzeug} hebt deine Stimmung bisher am '
                'meisten: ${stimmungsText(besteWirkung.first.schnitt!)}. Das '
                'ist deine eigene Erfahrung, keine Regel für alle.'
            : serie >= 3
                ? 'Du übst seit $serie Tagen ohne Pause. Regelmäßig und kurz '
                    'bringt meist mehr als selten und lang.'
                : 'Du hast schon angefangen. Je öfter du die Stimmung '
                    'angibst, desto besser siehst du hier, was dir hilft.',
        today: liebste.isNotEmpty
            ? 'Mach heute ${heute ? 'noch einmal ' : ''}fünf Minuten '
                '${liebste.first.werkzeug}.'
            : 'Mach heute fünf Minuten eine Übung deiner Wahl.',
        tool: liebste.isNotEmpty
            ? praxisWerkzeugKachel[liebste.first.werkzeug]
            : null,
        toolLabel: 'Jetzt öffnen',
        question: 'Welche Übung möchtest du nächste Woche öfter machen?',
        source: 'Deine Praxis',
      ),
    ];
  }

  Widget _zahl(String wert, String text) => WBPanel(
        world: WBWorld.energie,
        child: Semantics(
          label: '$wert $text',
          excludeSemantics: true,
          child: Column(
            children: [
              Text(wert,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700)),
              Text(text, textAlign: TextAlign.center, style: geburtKlein),
            ],
          ),
        ),
      );

  Widget _wochenBalken(List<PraxisWoche> wochen) {
    final hoechst =
        wochen.fold<int>(0, (m, w) => w.minuten > m ? w.minuten : m);
    return Semantics(
      label: [
        for (final w in wochen)
          'Woche ab ${w.beginn.day}.${w.beginn.month}.: '
              '${minutenText(w.minuten)}',
      ].join(', '),
      excludeSemantics: true,
      child: SizedBox(
        height: 150,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < wochen.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('${wochen[i].minuten}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14)),
                      const SizedBox(height: 4),
                      Container(
                        height: hoechst == 0
                            ? 4
                            : 4 + 86 * wochen[i].minuten / hoechst,
                        decoration: BoxDecoration(
                          color: i == wochen.length - 1
                              ? geburtAkzent
                              : geburtAkzent.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                          i == wochen.length - 1
                              ? 'jetzt'
                              : 'ab ${wochen[i].beginn.day}.'
                                  '${wochen[i].beginn.month}.',
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 13)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _zeile(String titel, String text) {
    final kachel = praxisWerkzeugKachel[titel];
    final open = kachel == null ? null : openSpiritTool;
    return InkWell(
      onTap: open == null ? null : () => open(context, kachel!),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titel,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                  Text(text, style: geburtKlein),
                ],
              ),
            ),
            if (open != null)
              const Icon(Icons.chevron_right, color: Colors.white38),
          ],
        ),
      ),
    );
  }
}
