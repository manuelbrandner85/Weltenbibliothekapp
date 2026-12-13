// One great question with its five levels, and the trail through all of them.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/ursprung/grosse_fragen.dart';
import '../../data/ursprung/grosse_fragen_modell.dart';
import '../../services/fragen_spur.dart';
import '../../services/mentor_kontext.dart';
import '../../widgets/merk_knopf.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../../widgets/wissen/lese_begleiter.dart'
    show AussageEinordnen, BrueckenKarte;
import '../../widgets/wissen/mentor_begleiter.dart' show oeffneMentor;
import '../shared/akten/akten_screen.dart';
import '../shared/erklaert/erklaert_screen.dart';
import '../shared/erklaert/verweis_zeile.dart';
import '../wissen/wissen_screen.dart';

GrosseFrage? grosseFrage(String id) {
  for (final f in grosseFragen) {
    if (f.id == id) return f;
  }
  return null;
}

class GrosseFrageScreen extends StatefulWidget {
  const GrosseFrageScreen({super.key, required this.frage, this.ebene = 1});

  final GrosseFrage frage;

  /// 1 to 5.
  final int ebene;

  @override
  State<GrosseFrageScreen> createState() => _GrosseFrageScreenState();
}

class _GrosseFrageScreenState extends State<GrosseFrageScreen> {
  late GrosseFrage _frage = widget.frage;
  late int _ebene = widget.ebene.clamp(1, 5);
  final _spur = FragenSpur.instance;

  @override
  void initState() {
    super.initState();
    _spur.addListener(_neu);
    _spur.besuche(_frage.id, _ebene);
  }

  @override
  void dispose() {
    _spur.removeListener(_neu);
    super.dispose();
  }

  void _neu() {
    if (mounted) setState(() {});
  }

  void _geh(GrosseFrage f, int ebene) {
    setState(() {
      _frage = f;
      _ebene = ebene;
    });
    _spur.besuche(f.id, ebene);
  }

  @override
  Widget build(BuildContext context) {
    final a = _frage.ebenen[_ebene - 1];
    final spruenge = [
      for (final s in _frage.spruenge)
        if (s.ab <= _ebene && grosseFrage(s.frage) != null) s,
    ];
    // The next level first, then those not read yet.
    final offen = [
      for (var i = 1; i < 5; i++)
        if ((_ebene - 1 + i) % 5 + 1 case final e
            when e == _ebene + 1 || !_spur.warSchon(_frage.id, e))
          e,
    ];
    final titelbild = _frage.titelbild;
    final alles = '${a.titel}. ${a.text}';
    return WBSubPage(
      // A new level starts at the top.
      key: ValueKey('${_frage.id}/$_ebene'),
      world: WBWorld.ursprung,
      title: _frage.titel,
      children: [
        EbenenLeiter(
          frage: _frage.id,
          aktiv: _ebene,
          onWahl: (e) => _geh(_frage, e),
        ),
        const SizedBox(height: 8),
        Text('Ebene $_ebene von 5: ${ebenenNamen[_ebene - 1]}',
            style: const TextStyle(color: erklaertGold, fontSize: 15)),
        if (_ebene == 1) ...[
          MerkKnopf(quelle: 'frage', id: _frage.id),
          if (titelbild != null) ...[
            const SizedBox(height: 10),
            AktenBildKarte(WBWorld.ursprung, titelbild),
          ],
        ],
        AbschnittBlock(WBWorld.ursprung, a),
        const SizedBox(height: 10),
        SpurNotiz(schluessel: '${_frage.id}/$_ebene'),
        const WissenTitel('Wohin willst du weiter?'),
        for (final e in offen)
          WegZeile(
            titel: _frage.ebenen[e - 1].titel,
            unter: 'Ebene $e: ${ebenenNamen[e - 1]}',
            icon: Icons.arrow_downward_rounded,
            onTap: () => _geh(_frage, e),
          ),
        for (final s in spruenge)
          WegZeile(
            titel: s.text,
            unter: 'Andere Frage: ${grosseFrage(s.frage)!.titel}',
            icon: Icons.swap_horiz,
            onTap: () => _geh(grosseFrage(s.frage)!, s.ebene),
          ),
        WegZeile(
          titel: 'Eine eigene Frage stellen',
          unter: 'Die Bibliothek antwortet mit Fundstellen.',
          icon: Icons.forum_outlined,
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute(
                builder: (_) => const WissenScreen(welt: 'ursprung')),
          ),
        ),
        WegZeile(
          titel: 'Deine Spurenkarte',
          unter: 'Wo du warst und was du notiert hast',
          icon: Icons.timeline_rounded,
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute(builder: (_) => const SpurenkarteScreen()),
          ),
        ),
        if (_ebene >= 3)
          VerweisListe(_frage.verweise, titel: 'In der App weiterlesen'),
        const SizedBox(height: 16),
        AussageEinordnen(
            key: ValueKey('einordnen ${_frage.id}/$_ebene'),
            aussage: alles,
            quelle: a.quellen.isEmpty ? '' : a.quellen.first.url),
        MentorFrage(titel: _frage.titel, text: alles),
        BrueckenKarte(
          key: ValueKey('bruecke ${_frage.id}/$_ebene'),
          welt: 'ursprung',
          text: alles,
        ),
      ],
    );
  }
}

/// Asks the mentor about exactly this text.
class MentorFrage extends StatelessWidget {
  const MentorFrage({super.key, required this.titel, required this.text});
  final String titel;
  final String text;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          icon: const Icon(Icons.psychology_outlined,
              color: erklaertGold, size: 20),
          label: const Text('Den Mentor dazu fragen',
              style: TextStyle(color: erklaertGold, fontSize: 15)),
          onPressed: () {
            MentorKontext.setzen(welt: 'ursprung', titel: titel, text: text);
            oeffneMentor(context, WBWorld.ursprung);
          },
        ),
      );
}

/// The five levels; a filled circle was read already.
class EbenenLeiter extends StatelessWidget {
  const EbenenLeiter({
    super.key,
    required this.frage,
    required this.aktiv,
    required this.onWahl,
  });

  final String frage;

  /// 0 when none is open.
  final int aktiv;
  final ValueChanged<int> onWahl;

  @override
  Widget build(BuildContext context) => Row(children: [
        for (var e = 1; e <= 5; e++)
          Expanded(
            child: Semantics(
              button: true,
              selected: e == aktiv,
              label: 'Ebene $e: ${ebenenNamen[e - 1]}',
              excludeSemantics: true,
              child: InkWell(
                onTap: () => onWahl(e),
                child: SizedBox(
                  height: 48,
                  child: Center(child: _kreis(e)),
                ),
              ),
            ),
          ),
      ]);

  Widget _kreis(int e) {
    final da = e == aktiv || FragenSpur.instance.warSchon(frage, e);
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: e == aktiv
            ? erklaertGold
            : da
                ? erklaertGold.withValues(alpha: 0.22)
                : Colors.transparent,
        border: Border.all(
            color: da ? erklaertGold : Colors.white38,
            width: e == aktiv ? 2 : 1),
      ),
      child: Text('$e',
          textScaler: TextScaler.noScaling,
          style: TextStyle(
              color: e == aktiv ? Colors.black : Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600)),
    );
  }
}

class WegZeile extends StatelessWidget {
  const WegZeile({
    super.key,
    required this.titel,
    required this.unter,
    required this.icon,
    required this.onTap,
  });

  final String titel;
  final String unter;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0x1FFFFFFF))),
            ),
            child: Row(children: [
              Icon(icon, size: 20, color: erklaertGold),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titel,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 16, height: 1.3)),
                    const SizedBox(height: 2),
                    Text(unter, style: erklaertSub),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ]),
          ),
        ),
      );
}

/// Note to one place of the trail, saved on the phone.
class SpurNotiz extends StatelessWidget {
  const SpurNotiz({super.key, required this.schluessel});
  final String schluessel;

  @override
  Widget build(BuildContext context) {
    final notiz = FragenSpur.instance.punkt(schluessel)?.notiz ?? '';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (notiz.isNotEmpty)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.only(left: 12),
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: Colors.white38, width: 2)),
          ),
          child: Text(notiz, style: erklaertText),
        ),
      TextButton.icon(
        onPressed: () => _schreibe(context, notiz),
        icon: const Icon(Icons.edit, color: erklaertGold, size: 18),
        label: Text(notiz.isEmpty ? 'Notiz schreiben' : 'Notiz ändern',
            style: const TextStyle(color: erklaertGold, fontSize: 14)),
      ),
    ]);
  }

  Future<void> _schreibe(BuildContext context, String alt) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _NotizDialog(alt: alt),
    );
    if (text != null) await FragenSpur.instance.notiere(schluessel, text);
  }
}

class _NotizDialog extends StatefulWidget {
  const _NotizDialog({required this.alt});
  final String alt;

  @override
  State<_NotizDialog> createState() => _NotizDialogState();
}

class _NotizDialogState extends State<_NotizDialog> {
  late final _ctrl = TextEditingController(text: widget.alt);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: const Color(0xFF15161A),
        title: const Text('Deine Notiz',
            style: TextStyle(color: Colors.white, fontSize: 18)),
        content: TextField(
          controller: _ctrl,
          autofocus: true,
          minLines: 3,
          maxLines: 8,
          maxLength: 1000,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: const InputDecoration(
            hintText: 'Was geht dir durch den Kopf?',
            hintStyle: TextStyle(color: Colors.white38),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, _ctrl.text),
            child: const Text('Speichern'),
          ),
        ],
      );
}

/// Map of the own way: how deep each question went and every stop in order.
class SpurenkarteScreen extends StatefulWidget {
  const SpurenkarteScreen({super.key});

  @override
  State<SpurenkarteScreen> createState() => _SpurenkarteScreenState();
}

class _SpurenkarteScreenState extends State<SpurenkarteScreen> {
  final _spur = FragenSpur.instance;

  @override
  void initState() {
    super.initState();
    _spur.addListener(_neu);
    _spur.lade();
  }

  @override
  void dispose() {
    _spur.removeListener(_neu);
    super.dispose();
  }

  void _neu() {
    if (mounted) setState(() {});
  }

  void _auf(Widget seite) => Navigator.push<void>(
      context, MaterialPageRoute(builder: (_) => seite));

  String _tag(DateTime d) => '${d.day}.${d.month}.${d.year}';

  Future<void> _leeren() async {
    final ja = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF15161A),
        title: const Text('Spurenkarte leeren?',
            style: TextStyle(color: Colors.white, fontSize: 18)),
        content: const Text(
            'Dein Weg und alle Notizen dazu werden von diesem Handy gelöscht. '
            'Das lässt sich nicht zurückholen.',
            style: TextStyle(color: Colors.white70, fontSize: 16)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Behalten')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Löschen')),
        ],
      ),
    );
    if (ja == true) await _spur.leere();
  }

  @override
  Widget build(BuildContext context) {
    final punkte = _spur.punkte;
    final begonnen = [
      for (final f in grosseFragen)
        if (_spur.tiefe(f.id) > 0) f,
    ];
    return WBSubPage(
      world: WBWorld.ursprung,
      title: 'Deine Spurenkarte',
      children: [
        const Text(
            'Jede Ebene, die du gelesen hast, hinterlässt hier eine Spur. Die '
            'Karte bleibt auf deinem Handy.',
            style: erklaertText),
        if (punkte.isEmpty) ...[
          const SizedBox(height: 18),
          const Text(
              'Noch ist sie leer. Öffne eine große Frage, dann beginnt dein '
              'Weg.',
              style: erklaertSub),
        ],
        if (begonnen.isNotEmpty) ...[
          const WissenTitel('Wie tief du schon warst'),
          for (final f in begonnen) ...[
            const SizedBox(height: 6),
            Text(f.titel,
                style: const TextStyle(color: Colors.white, fontSize: 16)),
            EbenenLeiter(
              frage: f.id,
              aktiv: 0,
              onWahl: (e) => _auf(GrosseFrageScreen(frage: f, ebene: e)),
            ),
          ],
        ],
        if (punkte.isNotEmpty) ...[
          const WissenTitel('Dein Weg'),
          for (final p in punkte) _stelle(p),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _leeren,
              icon: const Icon(Icons.delete_outline,
                  color: Colors.white60, size: 18),
              label: const Text('Spurenkarte leeren',
                  style: TextStyle(color: Colors.white60, fontSize: 14)),
            ),
          ),
        ],
      ],
    );
  }

  Widget _stelle(SpurPunkt p) {
    final f = grosseFrage(p.frage);
    if (f == null && p.eigene.isEmpty) return const SizedBox.shrink();
    final ebene = p.ebene.clamp(1, 5);
    return Container(
      padding: const EdgeInsets.only(left: 14),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: Color(0x80EBBE3A), width: 2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        WegZeile(
          titel: f == null ? p.eigene : f.ebenen[ebene - 1].titel,
          unter: f == null
              ? 'Deine eigene Frage, ${_tag(p.wann)}'
              : '${f.titel} Ebene $ebene, ${_tag(p.wann)}',
          icon: f == null ? Icons.forum_outlined : Icons.place_outlined,
          onTap: () => _auf(f == null
              ? WissenScreen(welt: 'ursprung', frage: p.eigene)
              : GrosseFrageScreen(frage: f, ebene: ebene)),
        ),
        SpurNotiz(schluessel: p.schluessel),
      ]),
    );
  }
}
