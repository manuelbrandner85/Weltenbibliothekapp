// One book before it is opened: cover on the shelf, what it is about, source.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/buecher/buch_katalog.dart';
import '../../../services/buecher_service.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_kit.dart';
import '../../../data/lehre/lehre_wege.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/erklaert/verweis_zeile.dart';
import 'einband.dart';
import 'leser.dart';
import 'regal.dart';

class BuchAnsicht extends StatefulWidget {
  const BuchAnsicht(this.buch, {super.key});

  final Buch buch;

  @override
  State<BuchAnsicht> createState() => _BuchAnsichtState();
}

class _BuchAnsichtState extends State<BuchAnsicht> {
  BuchStand? _stand;
  bool _gemerkt = false;
  bool _hier = false;

  BuecherService get _svc => BuecherService.instance;
  Buch get _buch => widget.buch;

  WBWorld get _welt => WBWorld.values.firstWhere(
        (w) => w.name == _buch.welt,
        orElse: () => WBWorld.energie,
      );

  @override
  void initState() {
    super.initState();
    _laden();
  }

  Future<void> _laden() async {
    final stand = await _svc.stand(_buch.id);
    final gemerkt = await _svc.gemerkt();
    if (!mounted) return;
    setState(() {
      _stand = stand;
      _gemerkt = gemerkt.contains(_buch);
    });
    final hier = await _svc.istAufDemHandy(_buch.id);
    if (mounted) setState(() => _hier = hier);
  }

  Future<void> _lesen() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => Leser(_buch)),
    );
    if (mounted) await _laden();
  }

  Future<void> _merken() async {
    unawaited(HapticFeedback.selectionClick());
    setState(() => _gemerkt = !_gemerkt);
    await _svc.setzeGemerkt(_buch.id, _gemerkt);
  }

  Future<void> _entfernen() async {
    await _svc.vomHandyEntfernen(_buch.id);
    if (!mounted) return;
    setState(() => _hier = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Vom Handy entfernt. Lesestand und Lesezeichen bleiben erhalten.',
        ),
      ),
    );
  }

  Future<void> _quelle() async {
    var offen = false;
    try {
      offen = await launchUrl(
        Uri.parse(_buch.quelleUrl),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException catch (e) {
      debugPrint('book source: $e');
    }
    if (!offen && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Die Seite ließ sich nicht öffnen.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final farbe = context.wb.palette(_welt).primary;
    const text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
    const klein = TextStyle(color: Colors.white70, fontSize: 14, height: 1.4);
    return WBScaffold(
      world: _welt,
      backgroundColor: wbPageTone(_welt),
      appBar: WBGlassAppBar(
        world: _welt,
        title: _buch.ruecken,
        actions: [
          IconButton(
            tooltip: _gemerkt ? 'Nicht mehr merken' : 'Merken',
            onPressed: _merken,
            icon: Icon(
              _gemerkt
                  ? Icons.bookmark_added_rounded
                  : Icons.bookmark_border_rounded,
              color: _gemerkt ? farbe : Colors.white,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          _buehne(),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        _buch.titel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('${_buch.autor}, ${_buch.jahr}', style: text),
                    if (_buch.uebersetzer != null)
                      Text(_buch.uebersetzer!, style: klein),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _lesen,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: farbe,
                        foregroundColor: farbe.computeLuminance() > 0.25
                            ? const Color(0xFF14110D)
                            : Colors.white,
                      ),
                      child: Text(
                        _stand == null
                            ? 'Lesen'
                            : 'Weiterlesen bei ${_stand!.prozent}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(_buch.einordnung, style: text),
                    if (_buch.id == 'soldan_hexen_2')
                      const QuelleLink(
                        'Band 1 im Original',
                        'https://archive.org/details/soldansgeschich03soldgoog',
                        lizenz: 'Scan der Ausgabe von 1880, gemeinfrei',
                      ),
                    VerweisListe(
                      lehrenZumBuch(_buch.id),
                      titel: 'Die Lehre dazu in kurzen Lektionen',
                    ),
                    const SizedBox(height: 22),
                    Text('Lesezeit ${_buch.lesezeit}', style: klein),
                    const Text(
                      'Vollständiger Text, gemeinfrei',
                      style: klein,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: _quelle,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(48, 48),
                        ),
                        child: Text(
                          'Quelle: ${_buch.quelle}',
                          style: TextStyle(color: farbe, fontSize: 14),
                        ),
                      ),
                    ),
                    if (_hier)
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Auf dem Handy gespeichert, du kannst es ohne '
                              'Internet lesen.',
                              style: klein,
                            ),
                          ),
                          TextButton(
                            onPressed: _entfernen,
                            style: TextButton.styleFrom(
                              minimumSize: const Size(48, 48),
                            ),
                            child: Text(
                              'Entfernen',
                              style: TextStyle(color: farbe, fontSize: 14),
                            ),
                          ),
                        ],
                      )
                    else
                      const Text(
                        'Beim ersten Öffnen wird das Buch geladen und bleibt '
                        'dann auf dem Handy.',
                        style: klein,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The book on its board, seen from the front.
  Widget _buehne() => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: LayoutBuilder(
            builder: (_, box) {
              final f = math.max(0.4, box.maxWidth / RegalBild.breite);
              final stand = RegalBild.stand * f;
              final hoch = stand * 0.90;
              final breit = hoch / 1.5;
              return RegalFach(
                massstab: f,
                kinder: [
                  Positioned(
                    top: stand - 9,
                    child: Bodenschatten(breite: breit * 1.08, hoehe: 18),
                  ),
                  Positioned(
                    top: stand - hoch,
                    child: Einband(_buch, breite: breit),
                  ),
                ],
              );
            },
          ),
        ),
      );
}
