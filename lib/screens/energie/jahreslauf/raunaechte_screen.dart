// The twelve nights: choice of counting, list, reminder, origin and the
// entries of earlier winters.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/raunaechte.dart';
import '../../../services/jahreslauf.dart';
import '../../../services/raunacht_tagebuch.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart' show AktenBildKarte;
import '../../settings/push_preferences_screen.dart';
import '../../vorhang/unseen/unseen_screen.dart';
import 'jahreslauf_teile.dart';
import 'raunacht_screen.dart';

class RaunaechteScreen extends StatefulWidget {
  const RaunaechteScreen({super.key, this.jetzt});

  /// Only set by tests.
  final DateTime? jetzt;

  @override
  State<RaunaechteScreen> createState() => _RaunaechteScreenState();
}

class _RaunaechteScreenState extends State<RaunaechteScreen> {
  RaunachtZaehlung _zaehlung = RaunachtZaehlung.heiligabend;
  bool _an = false;
  bool _blockiert = false;
  int _minute = 18 * 60;
  Set<String> _geschrieben = {};
  List<int> _jahre = [];

  DateTime get _jetzt => widget.jetzt ?? DateTime.now();

  int get _saison => raunachtJahr(_jetzt);

  @override
  void initState() {
    super.initState();
    _lade();
  }

  Future<void> _lade() async {
    final z = await RaunachtTagebuch.zaehlung();
    final an = await RaunachtErinnerung.an();
    final minute = await RaunachtErinnerung.minute();
    final texte = await RaunachtTagebuch.saison(_saison);
    final jahre = await RaunachtTagebuch.jahre();
    // Also tells whether the phone allows notifications by now.
    final ok = !an || await RaunachtErinnerung.plane();
    if (!mounted) return;
    setState(() {
      _zaehlung = z;
      _an = an;
      _minute = minute;
      _geschrieben = {for (final (n, _) in texte) n.id};
      _jahre = jahre;
      _blockiert = !ok;
    });
  }

  Future<void> _waehle(RaunachtZaehlung z) async {
    setState(() => _zaehlung = z);
    await RaunachtTagebuch.setZaehlung(z);
    final ok = await RaunachtErinnerung.plane();
    if (mounted) setState(() => _blockiert = !ok);
  }

  Future<void> _schalte(bool an) async {
    setState(() => _an = an);
    final ok = await RaunachtErinnerung.setze(an: an);
    if (mounted) setState(() => _blockiert = !ok);
  }

  Future<void> _uhrzeit() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _minute ~/ 60, minute: _minute % 60),
      helpText: 'Wann sollen wir dich erinnern?',
      cancelText: 'Abbrechen',
      confirmText: 'Übernehmen',
    );
    if (t == null || !mounted) return;
    setState(() => _minute = t.hour * 60 + t.minute);
    final ok = await RaunachtErinnerung.setze(minute: _minute);
    if (mounted) setState(() => _blockiert = !ok);
  }

  Future<void> _geh(Widget seite) async {
    await Navigator.push<void>(
        context, MaterialPageRoute<void>(builder: (_) => seite));
    await _lade();
  }

  @override
  Widget build(BuildContext context) {
    final jetzt = raunachtJetzt(_zaehlung, _jetzt);
    final fruehere = _jahre.where((j) => j != _saison).toList();
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Die zwölf Raunächte',
      children: [
        const Text(raunachtEinleitung, style: jlText),
        const WissenTitel('Welche Zählung passt zu dir?'),
        const Text(
            'Es gab nie eine Regel für alle Gegenden. Deine Einträge im '
            'Tagebuch bleiben beim Datum, auch wenn du hier wechselst.',
            style: jlSub),
        const SizedBox(height: 4),
        for (final z in RaunachtZaehlung.values) _wahl(z),
        WissenTitel('Winter $_saison auf ${_saison + 1}'),
        for (final n in raunaechte(_zaehlung, _saison))
          _zeile(n, n.nummer == jetzt?.nummer),
        const SizedBox(height: 16),
        _erinnerung(),
        const SizedBox(height: 16),
        WBPanel(
          world: WBWorld.energie,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: Column(children: [
            if (_geschrieben.isNotEmpty)
              WBLinkRow(
                accent: jlGold,
                link: WBTodayLink(
                  icon: Icons.edit_note_rounded,
                  label: 'Alles Geschriebene lesen',
                  sub: 'Deine Einträge aus diesem Winter',
                  onTap: () => _geh(RaunachtRueckblickScreen(saison: _saison)),
                ),
              ),
            for (final j in fruehere)
              WBLinkRow(
                accent: jlGold,
                link: WBTodayLink(
                  icon: Icons.menu_book_rounded,
                  label: 'Dein Winter $j auf ${j + 1}',
                  sub: 'Nachlesen, was du geschrieben hast',
                  onTap: () => _geh(RaunachtRueckblickScreen(saison: j)),
                ),
              ),
            WBLinkRow(
              accent: jlGold,
              link: WBTodayLink(
                icon: Icons.menu_book_rounded,
                label: 'Sagen aus den Raunächten',
                sub: 'Frau Percht und die Wilde Jagd, in der Welt Vorhang',
                onTap: () => _geh(const UnseenScreen()),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        for (final a in raunachtGeschichte)
          JlAufklappen(a.titel, children: [
            Text(a.text, style: jlText),
            const SizedBox(height: 6),
            for (final q in a.quellen) QuelleLink(q.name, q.url),
          ]),
        JlAufklappen('Räuchern, wie es früher war', children: [
          const AktenBildKarte(WBWorld.energie, raunachtRaeuchernBild),
          const Text(raunachtRaeuchern, style: jlText),
          const SizedBox(height: 6),
          for (final q in raunachtRaeuchernQuellen) QuelleLink(q.name, q.url),
        ]),
        const JlAufklappen('Wo dein Tagebuch liegt', children: [
          Text(
              'Deine Einträge liegen nur in dieser App auf deinem Handy. Wir '
              'schicken sie nirgendwohin und können sie nicht lesen. Wenn du '
              'die App löschst, sind sie weg. Hast du in den Einstellungen '
              'deines Handys die Datensicherung eingeschaltet, kann eine Kopie '
              'in deiner eigenen Sicherung liegen.',
              style: jlText),
        ]),
      ],
    );
  }

  Widget _wahl(RaunachtZaehlung z) {
    final gewaehlt = z == _zaehlung;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: gewaehlt,
      child: InkWell(
        onTap: () => _waehle(z),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                gewaehlt
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: gewaehlt ? jlGold : Colors.white54,
                size: 22,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(z.titel,
                        style: jlText.copyWith(fontWeight: FontWeight.w600)),
                    Text(z.text, style: jlSub),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _zeile(Raunacht n, bool jetzt) => Semantics(
        button: true,
        child: InkWell(
          onTap: () => _geh(RaunachtScreen(nacht: n, saison: _saison)),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 36,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text('${n.nummer}',
                        style: const TextStyle(
                            color: jlGold,
                            fontSize: 22,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n.nacht.name,
                          style: jlText.copyWith(fontWeight: FontWeight.w600)),
                      Text('${nachtText(n)}, für den ${n.monat.monat}',
                          style: jlSub),
                      if (jetzt)
                        Text('Diese Nacht ist jetzt',
                            style: jlSub.copyWith(color: jlGold)),
                      if (_geschrieben.contains(n.nacht.id))
                        const Text('Du hast etwas geschrieben', style: jlSub),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white38),
              ],
            ),
          ),
        ),
      );

  Widget _erinnerung() {
    final zeit =
        '${_minute ~/ 60}:${(_minute % 60).toString().padLeft(2, '0')}';
    return JlKarte(children: [
      MergeSemantics(
        child: Row(children: [
          const Expanded(
            child: Text('An jede Nacht erinnern',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
          ),
          Switch(value: _an, onChanged: _schalte, activeColor: jlGold),
        ]),
      ),
      const Text(
          'Dein Handy meldet sich an den zwölf Abenden. Es kann ein paar '
          'Minuten später werden, damit der Akku geschont wird.',
          style: jlSub),
      if (_an) ...[
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: _uhrzeit,
          icon: const Icon(Icons.schedule_rounded),
          label: Text('Um $zeit Uhr, ändern'),
        ),
      ],
      if (_an && _blockiert) ...[
        const SizedBox(height: 6),
        const Text(
            'Im Moment kann keine Erinnerung kommen, weil Benachrichtigungen '
            'ausgeschaltet oder auf dem Handy nicht erlaubt sind.',
            style: jlText),
        TextButton.icon(
          onPressed: () => _geh(const PushPreferencesScreen()),
          icon: const Icon(Icons.notifications_active_rounded),
          label: const Text('Benachrichtigungen öffnen'),
        ),
      ],
    ]);
  }
}

/// All written entries of one winter.
class RaunachtRueckblickScreen extends StatefulWidget {
  const RaunachtRueckblickScreen({super.key, required this.saison});
  final int saison;

  @override
  State<RaunachtRueckblickScreen> createState() =>
      _RaunachtRueckblickScreenState();
}

class _RaunachtRueckblickScreenState extends State<RaunachtRueckblickScreen> {
  List<(Kalendernacht, RaunachtEintrag)>? _texte;

  @override
  void initState() {
    super.initState();
    _lade();
  }

  Future<void> _lade() async {
    final t = await RaunachtTagebuch.saison(widget.saison);
    if (mounted) setState(() => _texte = t);
  }

  @override
  Widget build(BuildContext context) {
    final texte = _texte;
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Winter ${widget.saison} auf ${widget.saison + 1}',
      children: [
        if (texte != null && texte.isEmpty)
          const Text('Hier steht noch nichts.', style: jlText),
        if (texte != null)
          for (final (n, e) in texte) ...[
            JlKarte(children: [
              Text(n.name,
                  style: const TextStyle(
                      color: jlGold,
                      fontSize: 17,
                      fontWeight: FontWeight.w600)),
              Text('${n.tag}. ${monatsnamen[n.monat - 1]}', style: jlSub),
              if (e.wichtig.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                PlainText(e.wichtig, style: jlText),
              ],
              if (e.traum.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text('Geträumt', style: jlSub),
                PlainText(e.traum, style: jlText),
              ],
            ]),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}
