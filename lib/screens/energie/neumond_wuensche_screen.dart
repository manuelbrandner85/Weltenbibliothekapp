// Wishes for the new moon. They stay on this phone and come back at full
// moon.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/moon_calculator.dart';
import '../../services/neumond_wuensche.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../utils/entwurf.dart';
import '../../widgets/energie/geburt_seite.dart';
import '../../widgets/restriction_gate.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../settings/push_preferences_screen.dart';
import 'erinnerungen_screen.dart';
import 'wuensche_rueckblick_screen.dart';

const _titel = 'Neumond-Wünsche';

InputDecoration _feld(String label, {String? hint}) => InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white54),
      hintMaxLines: 2,
      alignLabelWithHint: true,
      counterText: '',
      filled: true,
      fillColor: const Color(0xFF15161A),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );

final _knopf = FilledButton.styleFrom(
  backgroundColor: geburtAkzent,
  foregroundColor: const Color(0xFF16121C),
  minimumSize: const Size(0, 48),
);

class NeumondWuenscheScreen extends StatefulWidget {
  const NeumondWuenscheScreen({super.key, this.jetzt});

  /// For pictures and tests.
  final DateTime? jetzt;

  @override
  State<NeumondWuenscheScreen> createState() => _NeumondWuenscheScreenState();
}

class _NeumondWuenscheScreenState extends State<NeumondWuenscheScreen> {
  final _neu = EntwurfController('neumond_wunsch');

  /// Null while loading.
  List<Wunsch>? _wuensche;
  bool _fehler = false;
  bool _an = false;
  bool _blockiert = false;
  bool _speichert = false;

  DateTime get _jetzt => widget.jetzt ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _neu.laden();
    _lade();
  }

  @override
  void dispose() {
    _neu.dispose();
    super.dispose();
  }

  Future<void> _lade() async {
    try {
      final w = await NeumondWuensche.alle();
      final an = await NeumondErinnerung.an();
      // Also tells whether the phone allows notifications by now.
      final ok = !an || await NeumondErinnerung.plane();
      if (!mounted) return;
      setState(() {
        _wuensche = w;
        _an = an;
        _blockiert = !ok;
        _fehler = false;
      });
    } catch (e) {
      debugPrint('Neumond-Wünsche: $e');
      if (mounted) setState(() => _fehler = true);
    }
  }

  void _sag(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  /// Runs [tun] and shows the new list. Returns whether it worked.
  Future<bool> _schreibe(Future<bool> Function() tun) async {
    bool ok;
    try {
      ok = await tun();
    } catch (e) {
      debugPrint('Neumond-Wünsche: $e');
      ok = false;
    }
    if (!mounted) return ok;
    if (!ok) {
      _sag('Das Speichern hat nicht geklappt. Bitte versuch es noch einmal.');
    }
    await _lade();
    return ok;
  }

  Future<void> _aufheben() async {
    final text = _neu.text.trim();
    if (text.isEmpty) {
      _sag('Schreib zuerst deinen Wunsch auf.');
      return;
    }
    if (_speichert) return;
    _speichert = true;
    final ok =
        await _schreibe(() => NeumondWuensche.neu(text, jetzt: widget.jetzt));
    _speichert = false;
    if (!ok || !mounted) return;
    _neu.clear();
    FocusScope.of(context).unfocus();
    _sag('Dein Wunsch ist aufgehoben.');
  }

  Future<void> _aendere(Wunsch w) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _TextDialog(w.text),
    );
    if (text == null || text.isEmpty || text == w.text || !mounted) return;
    await _schreibe(() => NeumondWuensche.aendere(w.mit(text: text)));
  }

  Future<void> _loesche(Wunsch w) async {
    final ja = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Wunsch löschen?'),
        content: const Text('Dein Wunsch und dein Rückblick sind dann weg. Das '
            'lässt sich nicht rückgängig machen.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Behalten')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Löschen')),
        ],
      ),
    );
    if (ja != true || !mounted) return;
    if (await _schreibe(() => NeumondWuensche.loesche(w.id)) && mounted) {
      _sag('Der Wunsch ist gelöscht.');
    }
  }

  Future<void> _blick(Wunsch w) async {
    final neu = await showModalBottomSheet<Wunsch>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF16121C),
      showDragHandle: true,
      builder: (_) => _Rueckblick(w, jetzt: _jetzt),
    );
    if (neu == null || !mounted) return;
    if (await _schreibe(() => NeumondWuensche.aendere(neu)) && mounted) {
      _sag(neu.stand == WunschStand.unterwegs
          ? 'Gespeichert. Am nächsten Vollmond schaust du wieder darauf.'
          : 'Dein Rückblick ist gespeichert.');
    }
  }

  Future<void> _schalte(bool an) async {
    setState(() => _an = an);
    bool ok;
    try {
      ok = await NeumondErinnerung.setze(an);
    } catch (e) {
      debugPrint('Neumond-Erinnerung: $e');
      ok = false;
    }
    if (mounted) setState(() => _blockiert = an && !ok);
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _seite(context),
      );

  Widget _seite(BuildContext context) {
    final alle = _wuensche;
    final jetzt = _jetzt;
    final faellig = <Wunsch>[];
    final wartend = <Wunsch>[];
    final frueher = <Wunsch>[];
    for (final w in alle ?? const <Wunsch>[]) {
      if (!w.stand.laeuft) {
        frueher.add(w);
      } else if (w.faellig(jetzt)) {
        faellig.add(w);
      } else {
        wartend.add(w);
      }
    }
    return WBSubPage(
      world: WBWorld.energie,
      title: _titel,
      children: [
        const WerkzeugFoto(_titel),
        const SizedBox(height: 14),
        const Text(
            'Am Neumond ist der Himmel dunkel und der Mond beginnt seine Runde '
            'von vorn. Schreib auf, was du dir wünschst. Am Vollmond schaust '
            'du nach, was daraus geworden ist. Das hilft beim Nachdenken. Dass '
            'der Mond Wünsche erfüllt, ist nicht bewiesen.',
            style: geburtText),
        const SizedBox(height: 14),
        _mond(jetzt),
        if (faellig.isNotEmpty) ...[
          const WissenTitel('Zeit zum Zurückschauen'),
          for (final w in faellig) _karte(w, faellig: true),
        ],
        const WissenTitel('Was wünschst du dir?'),
        TextField(
          controller: _neu,
          minLines: 2,
          maxLines: null,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
          style: geburtText,
          decoration: _feld('Dein Wunsch',
              hint: 'Zum Beispiel: Ich nehme mir mehr Zeit für mich.'),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
            style: _knopf,
            onPressed: _aufheben,
            child: const Text('Wunsch aufheben'),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
            'Das geht an jedem Tag. Viele schreiben am Neumond oder in den '
            'drei Tagen danach.',
            style: geburtKlein),
        const WissenTitel('Deine Wünsche'),
        if (_fehler) ...[
          const Text('Deine Wünsche ließen sich gerade nicht öffnen.',
              style: geburtText),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                  foregroundColor: geburtAkzent,
                  minimumSize: const Size(0, 48)),
              onPressed: _lade,
              child: const Text('Noch einmal versuchen'),
            ),
          ),
        ] else if (alle == null)
          const Text('Wird geöffnet …', style: geburtKlein)
        else if (wartend.isEmpty)
          Text(
              faellig.isEmpty
                  ? 'Hier steht gerade nichts. Dein nächster Wunsch erscheint '
                      'an dieser Stelle.'
                  : 'Alle offenen Wünsche warten oben auf deinen Rückblick.',
              style: geburtText)
        else
          for (final w in wartend) _karte(w),
        if (frueher.isNotEmpty) ...[
          const WissenTitel('Frühere Wünsche'),
          for (final w in frueher) _karte(w),
        ],
        const WuenscheRueckblickLink(),
        const SizedBox(height: 14),
        _erinnerung(),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            style: TextButton.styleFrom(
                foregroundColor: geburtAkzent, minimumSize: const Size(0, 48)),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const ErinnerungenScreen())),
            child: const Text('Weitere Erinnerungen wählen'),
          ),
        ),
        const SizedBox(height: 14),
        const SpiritForYou(
          meaning: 'Ein Wunsch wird klarer, wenn er vor dir steht. Beim '
              'Zurückschauen merkst du, was dir noch wichtig ist und was du '
              'loslassen kannst.',
          today: 'Schreib einen Wunsch auf, für den du selbst einen kleinen '
              'ersten Schritt tun kannst.',
        ),
        const SizedBox(height: 14),
        const OffenHinweis(
            'Deine Wünsche liegen nur auf diesem Handy. Wir schicken sie '
            'nirgendwohin und können sie nicht lesen. Wenn du die App löschst, '
            'sind sie weg.'),
      ],
    );
  }

  Widget _mond(DateTime jetzt) {
    final heute = DateTime(jetzt.year, jetzt.month, jetzt.day);
    final neumond = nextMoonPhase(heute.toUtc(), 0).toLocal();
    final vollmond = nextMoonPhase(heute.toUtc(), 180).toLocal();
    // Counted in calendar days, a clock change must not lose one.
    int tage(DateTime d) => DateTime.utc(d.year, d.month, d.day)
        .difference(DateTime.utc(heute.year, heute.month, heute.day))
        .inDays;
    String wann(DateTime d) => switch (tage(d)) {
          0 => 'Das ist heute.',
          1 => 'Das ist morgen.',
          final n => 'Das ist in $n Tagen.',
        };
    return ZeichenKarte(
      titel: tage(neumond) == 0 ? 'Heute ist Neumond' : 'Nächster Neumond',
      wert: datumLang(neumond),
      children: [
        Text('Um ${uhrzeit(neumond)} Uhr. ${wann(neumond)}', style: geburtText),
        Text(
            'Nächster Vollmond: ${datumLang(vollmond)} um '
            '${uhrzeit(vollmond)} Uhr. ${wann(vollmond)}',
            style: geburtText),
      ],
    );
  }

  Widget _karte(Wunsch w, {bool faellig = false}) {
    final laeuft = w.stand.laeuft;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: WBPanel(
        world: WBWorld.energie,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(w.text, style: geburtText),
              const SizedBox(height: 6),
              Text(
                  [
                    'Aufgeschrieben am ${datumLang(w.am)}.',
                    if (w.stand != WunschStand.offen) '${w.stand.titel}.',
                    if (laeuft && !faellig)
                      'Rückblick am Vollmond, '
                          '${datumLang(w.vollmond.toLocal())}.',
                  ].join(' '),
                  style: geburtKlein),
              if (w.gedanke.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text('Dein Gedanke dazu: ${w.gedanke}', style: geburtText),
              ],
              const SizedBox(height: 6),
              Row(
                children: [
                  if (faellig || !laeuft)
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          style: TextButton.styleFrom(
                              foregroundColor: geburtAkzent,
                              minimumSize: const Size(0, 48),
                              padding: EdgeInsets.zero),
                          onPressed: () => _blick(w),
                          child: Text(
                              faellig ? 'Zurückschauen' : 'Rückblick ändern'),
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  IconButton(
                    tooltip: 'Wunsch ändern',
                    onPressed: () => _aendere(w),
                    icon: const Icon(Icons.edit, color: Colors.white70),
                  ),
                  IconButton(
                    tooltip: 'Wunsch löschen',
                    onPressed: () => _loesche(w),
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _erinnerung() => WBPanel(
        world: WBWorld.energie,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MergeSemantics(
                child: Row(children: [
                  const Expanded(
                    child: Text('An Neumond und Vollmond erinnern',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600)),
                  ),
                  Switch(
                      value: _an,
                      onChanged: _schalte,
                      activeColor: geburtAkzent),
                ]),
              ),
              const Text(
                  'Dein Handy meldet sich am Neumond um 18 Uhr. Am Vollmond '
                  'nur, wenn du offene Wünsche hast. Es kann ein paar Minuten '
                  'später werden, damit der Akku geschont wird.',
                  style: geburtKlein),
              if (_an && _blockiert) ...[
                const SizedBox(height: 6),
                const Text(
                    'Im Moment kann keine Erinnerung kommen, weil '
                    'Benachrichtigungen ausgeschaltet oder auf dem Handy nicht '
                    'erlaubt sind.',
                    style: geburtText),
                TextButton.icon(
                  style: TextButton.styleFrom(
                      foregroundColor: geburtAkzent,
                      minimumSize: const Size(0, 48)),
                  onPressed: () async {
                    await Navigator.push<void>(
                        context,
                        MaterialPageRoute<void>(
                            builder: (_) => const PushPreferencesScreen()));
                    await _lade();
                  },
                  icon: const Icon(Icons.notifications_active_rounded),
                  label: const Text('Benachrichtigungen öffnen'),
                ),
              ],
            ],
          ),
        ),
      );
}

/// Changes the words of a wish.
class _TextDialog extends StatefulWidget {
  const _TextDialog(this.text);
  final String text;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Wunsch ändern'),
        content: TextField(
          controller: _text,
          minLines: 2,
          maxLines: 6,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
          style: geburtText,
          decoration: _feld('Dein Wunsch'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(context, _text.text.trim()),
              child: const Text('Speichern')),
        ],
      );
}

/// Look back at a wish: what became of it and a thought about it.
class _Rueckblick extends StatefulWidget {
  const _Rueckblick(this.wunsch, {required this.jetzt});
  final Wunsch wunsch;
  final DateTime jetzt;

  @override
  State<_Rueckblick> createState() => _RueckblickState();
}

class _RueckblickState extends State<_Rueckblick> {
  late final _gedanke = TextEditingController(text: widget.wunsch.gedanke);
  late WunschStand _stand = widget.wunsch.stand;

  @override
  void dispose() {
    _gedanke.dispose();
    super.dispose();
  }

  Widget _wahl(WunschStand s) {
    final an = s == _stand;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: an,
      child: InkWell(
        onTap: () => setState(() => _stand = s),
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(children: [
            Icon(an ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: an ? geburtAkzent : Colors.white54),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                  switch (s) {
                    WunschStand.erfuellt => 'Er hat sich erfüllt',
                    WunschStand.unterwegs => 'Er ist noch unterwegs',
                    _ => 'Ich lasse ihn los',
                  },
                  style: geburtText),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
              24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Was ist daraus geworden?',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(widget.wunsch.text, style: geburtText),
              const SizedBox(height: 10),
              for (final s in const [
                WunschStand.erfuellt,
                WunschStand.unterwegs,
                WunschStand.losgelassen,
              ])
                _wahl(s),
              const SizedBox(height: 10),
              TextField(
                controller: _gedanke,
                minLines: 2,
                maxLines: 6,
                maxLength: 1000,
                textCapitalization: TextCapitalization.sentences,
                style: geburtText,
                decoration: _feld('Dein Gedanke dazu, wenn du magst'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                style: _knopf,
                onPressed: _stand == WunschStand.offen
                    ? null
                    : () => Navigator.pop(
                          context,
                          widget.wunsch.mit(
                            stand: _stand,
                            gedanke: _gedanke.text.trim(),
                            zuletzt: widget.jetzt,
                          ),
                        ),
                child: const Text('Speichern'),
              ),
            ],
          ),
        ),
      );
}
