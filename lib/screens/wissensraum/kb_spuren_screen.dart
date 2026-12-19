// Weltenbibliothek 7.0, item 30 "Kaninchenbau 3.0": the trails of the dig.
//
//   KbSpurenScreen   all saved trails on this phone: open, share, delete
//   KbSpurScreen     one trail as a tree with every branch, the reason of
//                    each step, its sources and a note; tap a step to dig
//                    on from there
//
// Data: KbSpur / KbSpurSpeicher (lib/services/wissensraum/kb_spurbaum.dart).

import 'dart:async';

import 'package:share_plus/share_plus.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/wissensraum/kb_spurbaum.dart';
import '../materie/kaninchenbau/kaninchenbau_screen.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart' show oeffneQuelle;
import 'wr_stil.dart';

/// A trail and the step to dig on from.
class KbSpurWahl {
  const KbSpurWahl(this.spur, this.knoten);
  final KbSpur spur;
  final SpurKnoten knoten;
}

String _datum(DateTime t) =>
    '${t.day.toString().padLeft(2, '0')}.${t.month.toString().padLeft(2, '0')}.${t.year}';

class KbSpurenScreen extends StatefulWidget {
  const KbSpurenScreen({super.key, this.laden, this.graben});

  /// Source of the trails; the phone's store by default (tests replace it).
  final Future<List<KbSpur>> Function()? laden;

  /// Opened outside the rabbit hole: digs on at the chosen step itself
  /// instead of returning it.
  final void Function(KbSpurWahl wahl)? graben;

  @override
  State<KbSpurenScreen> createState() => _KbSpurenScreenState();
}

class _KbSpurenScreenState extends State<KbSpurenScreen> {
  List<KbSpur>? _spuren;

  @override
  void initState() {
    super.initState();
    unawaited(_neu());
  }

  Future<void> _neu() async {
    final l = await (widget.laden ?? KbSpurSpeicher.alle)();
    if (mounted) setState(() => _spuren = l);
  }

  Future<void> _loeschen(KbSpur s) async {
    final ja = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Spur löschen?'),
        content: Text('„${s.titel}“ mit ${s.knoten.length} Schritten wird von '
            'diesem Handy gelöscht.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Behalten')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Löschen')),
        ],
      ),
    );
    if (ja != true) return;
    await KbSpurSpeicher.loeschen(s.id);
    await _neu();
  }

  Future<void> _oeffnen(KbSpur s) async {
    final knoten = await Navigator.of(context).push<SpurKnoten>(
      MaterialPageRoute(builder: (_) => KbSpurScreen(spur: s, waehlen: true)),
    );
    if (knoten != null && mounted) {
      final wahl = KbSpurWahl(s, knoten);
      final graben = widget.graben;
      if (graben != null) {
        graben(wahl);
      } else {
        Navigator.of(context).pop(wahl);
      }
    } else {
      await _neu();
    }
  }

  @override
  Widget build(BuildContext context) {
    final spuren = _spuren;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Meine Spuren',
      children: [
        const WrKopf(
          foto: 'assets/images/tools/materie_hase.webp',
          text: 'Jede Recherche im Kaninchenbau wird zur Spur mit allen '
              'Abzweigungen, Gründen und Quellen. Sie liegt nur auf diesem '
              'Handy. Öffne eine Spur und grabe an jeder Stelle weiter.',
        ),
        if (spuren == null)
          const Text('Spuren werden geladen ...', style: wrLeise),
        if (spuren != null && spuren.isEmpty)
          const WrHinweis('Noch keine Spur. Sobald du im Kaninchenbau von '
              'einem Thema zum nächsten gehst, entsteht hier deine erste.'),
        if (widget.graben != null)
          WrWeiter(
            icon: Icons.travel_explore,
            text: 'Neue Recherche im Kaninchenbau beginnen',
            onTap: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                  builder: (_) => const KaninchenbauScreen()),
            ),
          ),
        for (final s in spuren ?? const <KbSpur>[])
          WrKarte(
            welt: 'materie',
            onTap: () => _oeffnen(s),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.titel, style: wrTitel),
                      const SizedBox(height: 2),
                      Text(
                        '${s.knoten.length} Schritte · ${s.aeste} '
                        '${s.aeste == 1 ? 'Weg' : 'Wege'} · '
                        '${_quellen(s.knoten.fold<int>(0, (n, k) => n + k.quellen.length))} · '
                        '${_datum(s.geaendert)}',
                        style: wrLeise,
                      ),
                    ]),
              ),
              IconButton(
                tooltip: 'Spur teilen',
                onPressed: () => Share.share(s.alsText(),
                    subject: 'Kaninchenbau-Spur: ${s.titel}'),
                icon: const Icon(Icons.share_rounded, color: Colors.white54),
              ),
              IconButton(
                tooltip: 'Spur löschen',
                onPressed: () => _loeschen(s),
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Colors.white54),
              ),
            ]),
          ),
      ],
    );
  }
}

class KbSpurScreen extends StatefulWidget {
  const KbSpurScreen({super.key, required this.spur, this.waehlen = false});

  final KbSpur spur;

  /// Tapping a step returns it (to dig on from there).
  final bool waehlen;

  @override
  State<KbSpurScreen> createState() => _KbSpurScreenState();
}

class _KbSpurScreenState extends State<KbSpurScreen> {
  final _offen = <String>{};

  KbSpur get _spur => widget.spur;

  Future<void> _notiz(SpurKnoten k) async {
    final c = TextEditingController(text: k.notiz);
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Notiz zu „${k.thema}“'),
        content: TextField(
          controller: c,
          maxLines: 4,
          maxLength: 500,
          autofocus: true,
          decoration:
              const InputDecoration(hintText: 'Was hast du hier gefunden?'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, c.text.trim()),
              child: const Text('Speichern')),
        ],
      ),
    );
    c.dispose();
    if (text == null) return;
    setState(() => k.notiz = text);
    await KbSpurSpeicher.sichern(_spur);
  }

  @override
  Widget build(BuildContext context) {
    final zeilen = <Widget>[];
    void baue(SpurKnoten k, int tiefe) {
      zeilen.add(_zeile(k, tiefe));
      for (final c in _spur.kinder(k.id)) {
        baue(c, tiefe + 1);
      }
    }

    baue(_spur.start, 0);
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Spurbaum',
      children: [
        Text(_spur.titel,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(
          '${_spur.knoten.length} Schritte · ${_spur.aeste} '
          '${_spur.aeste == 1 ? 'Weg' : 'Wege'}'
          '${widget.waehlen ? ' · Tippe auf einen Schritt, um dort weiterzugraben.' : ''}',
          style: wrLeise,
        ),
        const SizedBox(height: 14),
        ...zeilen,
        const SizedBox(height: 8),
        WrWeiter(
          icon: Icons.share_rounded,
          text: 'Spur mit allen Quellen teilen',
          onTap: () => Share.share(_spur.alsText(),
              subject: 'Kaninchenbau-Spur: ${_spur.titel}'),
        ),
      ],
    );
  }

  Widget _zeile(SpurKnoten k, int tiefe) {
    final aktiv = k.id == _spur.aktiv;
    final offen = _offen.contains(k.id);
    const farbe = Color(0xFF6FA4FF);
    return Padding(
      padding: EdgeInsets.only(left: 18.0 * (tiefe > 6 ? 6 : tiefe)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF15161A),
          borderRadius: BorderRadius.circular(12),
          border: Border(
            left: BorderSide(
                color: aktiv ? farbe : const Color(0x33FFFFFF), width: 3),
          ),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: widget.waehlen ? () => Navigator.of(context).pop(k) : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 4, 6),
              child: Row(children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(k.thema,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight:
                                    aktiv ? FontWeight.w600 : FontWeight.w400)),
                        Text(
                          [
                            if (k.grund.isNotEmpty) k.grund,
                            if (aktiv) 'Hier bist du zuletzt',
                          ].join(' · '),
                          style: wrLeise,
                        ),
                        if (k.notiz.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text('Notiz: ${k.notiz}',
                                style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic)),
                          ),
                      ]),
                ),
                IconButton(
                  tooltip: 'Notiz',
                  onPressed: () => _notiz(k),
                  icon: const Icon(Icons.edit_note_rounded,
                      color: Colors.white54, size: 22),
                ),
                if (k.quellen.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(
                        () => offen ? _offen.remove(k.id) : _offen.add(k.id)),
                    child: Text(_quellen(k.quellen.length),
                        style: const TextStyle(color: farbe, fontSize: 13)),
                  ),
              ]),
            ),
          ),
          if (offen)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: Column(children: [
                for (final q in k.quellen)
                  InkWell(
                    onTap: () => oeffneQuelle(context, q.url),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(children: [
                        const Icon(Icons.link_rounded,
                            color: Colors.white38, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${q.titel} · ${Uri.parse(q.url).host}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13.5),
                          ),
                        ),
                      ]),
                    ),
                  ),
              ]),
            ),
        ]),
      ),
    );
  }
}

String _quellen(int n) => n == 1 ? '1 Quelle' : '$n Quellen';
