// One written dialogue, question by question, and the page to read it again.

import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/energie/fruehere_leben_ablage.dart';
import '../../../services/energie/fruehere_leben_reise.dart';
import '../../../services/eigene_worte.dart';
import '../../../services/energie/inneres_kind_gespraech.dart';
import '../../../utils/entwurf.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fruehere_leben_teile_screen.dart';

/// A calm line about somebody to talk to, without a lecture.
class JemandDa extends StatelessWidget {
  const JemandDa({super.key});

  @override
  Widget build(BuildContext context) => const TeilKarte(children: [
        Text('Wenn es zu schwer wird', style: teilMarke),
        SizedBox(height: 4),
        Text(
            'Bei der Telefonseelsorge hört dir Tag und Nacht jemand zu, '
            'kostenlos und ohne deinen Namen: 0800 1110111.',
            style: geburtText),
        QuelleLink('Telefonseelsorge', 'https://www.telefonseelsorge.de/'),
      ]);
}

const _entwurf = 'inneres_kind_antwort_';

/// Removes texts that were typed but never saved.
Future<void> loescheKindEntwuerfe() async {
  final p = await SharedPreferences.getInstance();
  for (final k in p.getKeys().toList()) {
    if (k.startsWith('entwurf_inneres_kind_')) await p.remove(k);
  }
}

class SitzungScreen extends StatefulWidget {
  const SitzungScreen(this.sitzung, {super.key, this.offen});
  final Sitzung sitzung;

  /// Dialogue to go on with.
  final Gespraech? offen;

  @override
  State<SitzungScreen> createState() => _SitzungScreenState();
}

class _SitzungScreenState extends State<SitzungScreen> {
  late final DialogLauf _lauf = switch (widget.offen) {
    null => DialogLauf(widget.sitzung),
    final g => DialogLauf.aus(widget.sitzung, g),
  };
  late final String _id = widget.offen?.id ?? neueId();
  late final DateTime _am = widget.offen?.am ?? DateTime.now();
  late EntwurfController _text;
  bool _beschaeftigt = false;

  @override
  void initState() {
    super.initState();
    _text = _neuesFeld();
  }

  EntwurfController _neuesFeld() {
    final c = EntwurfController(
        '$_entwurf${widget.sitzung.id}_${_lauf.jetzt?.id ?? 'ende'}');
    unawaited(c.laden());
    return c;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// Stores the state after every step, so that nothing is lost.
  Future<void> _schritt(VoidCallback tun, {String vorher = ''}) async {
    if (_beschaeftigt) return;
    setState(() => _beschaeftigt = true);
    tun();
    var ok = false;
    try {
      ok = await gespraecheAblage.speichere(Gespraech(
        id: _id,
        am: _am,
        sitzung: widget.sitzung.id,
        antworten: _lauf.antworten,
        bei: _lauf.jetzt?.id,
      ));
      if (ok) await _text.fertig();
    } catch (e) {
      debugPrint('dialogue not saved: $e');
    }
    if (!mounted) return;
    final alt = _text;
    setState(() {
      _text = _neuesFeld();
      if (vorher.isNotEmpty) _text.text = vorher;
      _beschaeftigt = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => alt.dispose());
    if (!ok) sagKurz(context, nichtGespeichert);
  }

  void _weiter() {
    final t = _text.text.trim();
    if (t.isEmpty) {
      sagKurz(context, 'Ein Wort genügt. Oder tippe auf „Überspringen“.');
      return;
    }
    FocusScope.of(context).unfocus();
    unawaited(_schritt(() => _lauf.antworte(t)));
  }

  void _zurueck() {
    var alt = '';
    final vorige = _lauf.antworten.last;
    final war = widget.sitzung.frage(vorige.id);
    if (war.wahl.isEmpty) alt = vorige.antwort;
    unawaited(_schritt(_lauf.zurueck, vorher: alt));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.sitzung;
    final f = _lauf.jetzt;
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: s.titel,
        children: [
          if (!_lauf.kannZurueck) ...[
            Text(s.kurz, style: geburtText),
            const SizedBox(height: 16),
          ],
          for (final a in _lauf.antworten)
            if (a.antwort.isNotEmpty) _Paar(a),
          if (f != null) ..._frage(f) else ..._ende(s),
          if (s.schwer) ...[
            const SizedBox(height: 20),
            const JemandDa(),
          ],
        ],
      ),
    );
  }

  List<Widget> _frage(DialogFrage f) => [
        const SizedBox(height: 4),
        Text(f.text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                height: 1.45,
                fontWeight: FontWeight.w600)),
        if (f.tipp.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(f.tipp, style: geburtKlein),
        ],
        const SizedBox(height: 14),
        if (f.wahl.isEmpty)
          TextField(
            controller: _text,
            minLines: 3,
            maxLines: 12,
            maxLength: 4000,
            textCapitalization: TextCapitalization.sentences,
            style: geburtText,
            decoration: teilFeld('Deine Antwort'),
          )
        else
          for (final w in f.wahl)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: teilRahmen,
                  onPressed: _beschaeftigt
                      ? null
                      : () => _schritt(() => _lauf.waehle(w)),
                  child: Text(w.text, style: const TextStyle(fontSize: 16)),
                ),
              ),
            ),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 6, children: [
          if (f.wahl.isEmpty) ...[
            FilledButton(
              style: teilKnopf,
              onPressed: _beschaeftigt ? null : _weiter,
              child: Text(f.ende ? 'Abschließen' : 'Weiter'),
            ),
            TextButton(
              style: teilLeise,
              onPressed: _beschaeftigt
                  ? null
                  : () => _schritt(() => _lauf.antworte('')),
              child: const Text('Überspringen'),
            ),
          ],
          if (_lauf.kannZurueck)
            TextButton(
              style: teilLeise,
              onPressed: _beschaeftigt ? null : _zurueck,
              child: const Text('Eine Frage zurück'),
            ),
        ]),
        const SizedBox(height: 10),
        const Text(
            'Du kannst jederzeit aufhören. Es wird gespeichert, und du machst '
            'später an dieser Stelle weiter.',
            style: geburtKlein),
      ];

  /// Free answers only: a chosen button is no own sentence.
  List<String> get _eigeneAntworten => [
        for (final a in _lauf.antworten)
          if (widget.sitzung.fragen
              .any((f) => f.id == a.id && f.wahl.isEmpty))
            a.antwort
      ];

  List<Widget> _ende(Sitzung s) {
    final zitat = eigenesZitat(_eigeneAntworten);
    final gewaehlt = [
      for (final a in _lauf.antworten)
        if (a.antwort.isNotEmpty &&
            widget.sitzung.fragen
                .any((f) => f.id == a.id && f.wahl.isNotEmpty))
          a.antwort
    ];
    return [
        const SizedBox(height: 4),
        TeilKarte(children: [
          const Text('Das heißt für dich', style: teilMarke),
          const SizedBox(height: 4),
          if (zitat != null) ...[
            Text('Du hast geschrieben: „$zitat“', style: geburtText),
            const SizedBox(height: 8),
          ],
          if (gewaehlt.isNotEmpty) ...[
            Text('Und du hast dich für „${gewaehlt.last}“ entschieden.',
                style: geburtText),
            const SizedBox(height: 8),
          ],
          Text(s.bedeutet, style: geburtText),
          const SizedBox(height: 14),
          const Text('Das kannst du heute tun', style: teilMarke),
          const SizedBox(height: 4),
          Text(s.heute, style: geburtText),
          if (zitat != null) ...[
            const SizedBox(height: 8),
            Text(
                'Lies deinen Satz heute Abend noch einmal laut. Frag dich, '
                'was das Kind in dir darauf antworten würde.',
                style: geburtText),
          ] else ...[
            const SizedBox(height: 8),
            const Text(
                'Du hast diesmal nichts aufgeschrieben, das ist in Ordnung. '
                'Wenn du magst, schreib heute einen einzigen Satz an dein '
                'jüngeres Ich.',
                style: geburtText),
          ],
        ]),
        Wrap(spacing: 10, children: [
          FilledButton(
            style: teilKnopf,
            onPressed: () => Navigator.pop(context),
            child: const Text('Fertig'),
          ),
          TextButton(
            style: teilLeise,
            onPressed: _beschaeftigt ? null : _zurueck,
            child: const Text('Letzte Antwort ändern'),
          ),
        ]),
      ];
  }
}

/// Question and answer of a dialogue.
class _Paar extends StatelessWidget {
  const _Paar(this.a);
  final DialogAntwort a;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(a.frage, style: geburtKlein),
            const SizedBox(height: 4),
            Text(a.antwort, style: geburtText),
          ],
        ),
      );
}

class GespraechLesenScreen extends StatelessWidget {
  const GespraechLesenScreen(this.gespraech, {super.key});
  final Gespraech gespraech;

  Future<void> _loesche(BuildContext context) async {
    if (!await frageLoeschen(context, 'Gespräch löschen?',
        'Es verschwindet für immer von diesem Handy.')) {
      return;
    }
    var ok = false;
    try {
      ok = await gespraecheAblage.loesche(gespraech.id);
    } catch (e) {
      debugPrint('dialogue not deleted: $e');
    }
    if (!context.mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      sagKurz(context, 'Das Löschen hat nicht geklappt.');
    }
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Dein Gespräch',
          children: [
            Text(datumLang(gespraech.am), style: teilMarke),
            const SizedBox(height: 14),
            for (final a in gespraech.antworten)
              if (a.antwort.isNotEmpty) _Paar(a),
            TextButton.icon(
              style: teilLeise,
              onPressed: () => _loesche(context),
              icon: const Icon(Icons.delete_outline, size: 20),
              label: const Text('Löschen'),
            ),
          ],
        ),
      );
}
