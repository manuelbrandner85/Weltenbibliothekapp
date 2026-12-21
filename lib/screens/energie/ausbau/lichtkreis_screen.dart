// The circle of lights: a globe at night and every light people lit for
// somebody. Reading is open to all, lighting needs a profile.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/lichtkreis_orte.dart';
import '../../../services/energie/lichtkreis.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/profile_editor_screen.dart';
import 'lichtkreis_erde_screen.dart';
import 'lichtkreis_neu_screen.dart';

/// Reasons the report desk knows, in plain words.
const _gruende = <String, String>{
  'hate': 'Beleidigung oder Hass',
  'abuse': 'Belästigt oder verrät jemanden',
  'spam': 'Werbung',
  'misinfo': 'Falsche Angaben',
  'other': 'Etwas anderes',
};

const _blicke = <String, (double, double)>{
  'Europa': (48, 10),
  'Afrika': (5, 20),
  'Asien': (28, 95),
  'Australien': (-22, 140),
  'Nordamerika': (38, -95),
  'Südamerika': (-12, -60),
};

class LichtkreisScreen extends StatefulWidget {
  const LichtkreisScreen({super.key, this.quelle, this.jetzt, this.gewaehlt});

  /// Own source, fixed moment and chosen light for pictures and tests.
  final LichtkreisQuelle? quelle;
  final DateTime? jetzt;
  final String? gewaehlt;

  @override
  State<LichtkreisScreen> createState() => _LichtkreisScreenState();
}

class _LichtkreisScreenState extends State<LichtkreisScreen> {
  late final Lichtkreis _kreis;
  (double, double) _ziel = const (38, 12);
  int _anstoss = 0;
  double _nah = 1;
  late String? _gewaehlt = widget.gewaehlt;
  final _tut = <String>{};

  static final _leise = TextButton.styleFrom(
      foregroundColor: geburtAkzent, minimumSize: const Size(48, 48));

  @override
  void initState() {
    super.initState();
    _kreis = Lichtkreis(widget.quelle ?? const LichtkreisServer());
  }

  @override
  void dispose() {
    _kreis.dispose();
    super.dispose();
  }

  void _sag(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  /// True when the person has a profile; otherwise offers to make one.
  Future<bool> _mitKonto() async {
    if (_kreis.konto) return true;
    final ja = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Dafür brauchst du ein Profil'),
        content: const Text(
            'Ansehen kannst du alle Lichter auch so. Zum Anzünden und '
            'Mitleuchten brauchst du ein Profil mit Namen.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Später')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Profil anlegen')),
        ],
      ),
    );
    if (ja != true || !mounted) return false;
    await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
            builder: (_) => const ProfileEditorScreen(world: 'energie')));
    if (!mounted) return false;
    await _kreis.lade();
    return mounted && _kreis.konto;
  }

  Future<void> _neu() async {
    if (!await _mitKonto() || !mounted) return;
    final ja = await Navigator.push<bool>(
        context,
        MaterialPageRoute<bool>(builder: (_) => LichtkreisNeuScreen(_kreis)));
    if (ja != true || !mounted) return;
    for (final l in _kreis.lichter ?? const <KreisLicht>[]) {
      if (l.mein) {
        _zeige(l);
        break;
      }
    }
    _sag('Dein Licht brennt.');
  }

  void _zeige(KreisLicht l) {
    final p = l.punkt;
    setState(() {
      _gewaehlt = l.id;
      if (p != null) {
        _ziel = p;
        _anstoss++;
      }
    });
    // The globe and the chosen light are at the top.
    final s = PrimaryScrollController.maybeOf(context);
    if (s == null || !s.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      s.jumpTo(0);
    } else {
      unawaited(s.animateTo(0,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut));
    }
  }

  /// Runs one action on a light, never twice at once.
  Future<void> _tu(KreisLicht l, Future<void> Function() was,
      [String fertig = '']) async {
    if (!mounted || !_tut.add(l.id)) return;
    setState(() {});
    var sag = fertig;
    try {
      await was();
    } on LichtkreisFehler catch (e) {
      sag = e.text;
    }
    _tut.remove(l.id);
    if (!mounted) return;
    setState(() {});
    if (sag.isNotEmpty) _sag(sag);
  }

  Future<void> _mit(KreisLicht l) async {
    if (!await _mitKonto()) return;
    await _tu(l, () => _kreis.leuchteMit(l));
  }

  Future<void> _entferne(KreisLicht l) async {
    final ja = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.mein ? 'Licht löschen?' : 'Dieses Licht entfernen?'),
        content: const Text('Es verschwindet dann für alle.'),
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
    if (ja == true) await _tu(l, () => _kreis.entferne(l), 'Gelöscht.');
  }

  Future<void> _melde(KreisLicht l) async {
    final grund = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF16121C),
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Was stimmt nicht?',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              for (final g in _gruende.entries)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(g.value, style: geburtText),
                  onTap: () => Navigator.pop(c, g.key),
                ),
            ],
          ),
        ),
      ),
    );
    if (grund == null) return;
    await _tu(l, () => _kreis.melde(l, grund, ''),
        'Danke. Wir sehen es uns an. Für dich ist das Licht jetzt weg.');
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: ListenableBuilder(
          listenable: _kreis,
          builder: (context, _) => WBSubPage(
            world: WBWorld.energie,
            title: 'Lichtkreis',
            onRefresh: _kreis.lade,
            children: _inhalt(),
          ),
        ),
      );

  List<Widget> _inhalt() {
    final lichter = _kreis.lichter;
    final n = lichter?.length ?? 0;
    KreisLicht? da;
    for (final l in lichter ?? const <KreisLicht>[]) {
      if (l.id == _gewaehlt) da = l;
    }
    return [
      LayoutBuilder(
        builder: (context, c) => LichtkreisErde(
          lichter: lichter ?? const [],
          breite: c.maxWidth,
          gewaehlt: _gewaehlt,
          nah: _nah,
          ziel: _ziel,
          anstoss: _anstoss,
          onLicht: _zeige,
        ),
      ),
      Row(children: [
        Expanded(
          child: Text(
              lichter == null
                  ? 'Zieh die Erde zur Seite, um sie zu drehen.'
                  : n == 0
                      ? 'Gerade brennt kein Licht.'
                      : n == 1
                          ? 'Gerade brennt ein Licht.'
                          : 'Gerade brennen $n Lichter.',
              style: geburtText),
        ),
        IconButton(
          tooltip: 'Näher heran',
          onPressed: _nah >= 2.5 ? null : () => setState(() => _nah += .8),
          icon: const Icon(Icons.zoom_in),
        ),
        IconButton(
          tooltip: 'Weiter weg',
          onPressed: _nah <= 1 ? null : () => setState(() => _nah -= .8),
          icon: const Icon(Icons.zoom_out),
        ),
      ]),
      Wrap(spacing: 8, children: [
        for (final b in _blicke.entries)
          ActionChip(
              label: Text(b.key),
              onPressed: () => setState(() {
                    _ziel = b.value;
                    _anstoss++;
                  })),
      ]),
      const SizedBox(height: 12),
      if (da != null) _karte(da, gross: true),
      FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: geburtAkzent,
          foregroundColor: const Color(0xFF16121C),
          minimumSize: const Size.fromHeight(50),
        ),
        onPressed: lichter == null ? null : _neu,
        icon: const Icon(Icons.local_fire_department),
        label: const Text('Ein Licht anzünden'),
      ),
      const WissenTitel('Alle Lichter'),
      if (_kreis.fehler)
        WissenFehler('Die Lichter ließen sich gerade nicht laden.',
            onRetry: _kreis.lade)
      else if (lichter == null)
        const WissenLaden('Die Lichter kommen …')
      else if (lichter.isEmpty)
        const Text('Zünde das erste an, für einen Menschen oder einen Anlass.',
            style: geburtText)
      else
        for (final l in lichter)
          if (l.id != da?.id) _karte(l),
      const SizedBox(height: 14),
      const SpiritForYou(
        meaning: 'Ein Licht ändert nicht, was geschieht. Es zeigt einem '
            'Menschen, dass jemand an ihn denkt.',
        today: 'Sag oder schreib dem Menschen, für den du ein Licht anzündest, '
            'dass du an ihn denkst.',
      ),
      const SizedBox(height: 10),
      const OffenHinweis(
          'Andere sehen nur Vorname oder Anlass, deinen Text und das Land oder '
          'die Region, deinen Profilnamen nur, wenn du das möchtest. Der Punkt '
          'auf der Erde ist nur ungefähr.'),
      const SizedBox(height: 8),
      const QuelleLink(
          'Erde bei Nacht: NASA Earth Observatory, Satellit Suomi NPP, 2012',
          'https://commons.wikimedia.org/wiki/File:The_earth_at_night.jpg',
          lizenz: 'gemeinfrei'),
    ];
  }

  Widget _karte(KreisLicht l, {bool gross = false}) {
    final jetzt = widget.jetzt ?? DateTime.now();
    final wartet = _tut.contains(l.id);
    // The person who lit it counts as well.
    final alle = l.mit + 1;
    return Padding(
      key: ValueKey('${l.id}$gross'),
      padding: const EdgeInsets.only(bottom: 10),
      child: WBPanel(
        world: WBWorld.energie,
        onTap: gross ? null : () => _zeige(l),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                  child: Text('Für ${l.fuer}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w700)),
                ),
                if (gross)
                  IconButton(
                    tooltip: 'Schließen',
                    onPressed: () => setState(() => _gewaehlt = null),
                    icon: const Icon(Icons.close, color: Colors.white70),
                  ),
              ]),
              if (l.gruss.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(l.gruss, style: geburtText),
              ],
              const SizedBox(height: 6),
              Text(
                  [
                    if (l.mein)
                      'von dir'
                    else if (l.name.isEmpty)
                      'von jemandem'
                    else
                      'von ${l.name}',
                    lichtOrt(l.ort)?.ganz ?? '',
                    lichtRest(l.bis, jetzt),
                  ].where((t) => t.isNotEmpty).join(' · '),
                  style: geburtKlein),
              Text(
                  alle == 1 ? 'Ein Mensch leuchtet' : '$alle Menschen leuchten',
                  style: geburtKlein),
              Wrap(spacing: 4, children: [
                if (!l.mein)
                  TextButton.icon(
                    style: _leise,
                    onPressed: wartet ? null : () => _mit(l),
                    icon: Icon(l.dabei ? Icons.check_circle : Icons.light_mode,
                        size: 20),
                    label: Text(l.dabei ? 'Du leuchtest mit' : 'Mitleuchten'),
                  ),
                if (l.entfernbar)
                  TextButton(
                    style: _leise,
                    onPressed: wartet ? null : () => _entferne(l),
                    child: const Text('Löschen'),
                  ),
                if (!l.mein)
                  TextButton(
                    style: _leise,
                    onPressed: wartet ? null : () => _melde(l),
                    child: const Text('Melden'),
                  ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
