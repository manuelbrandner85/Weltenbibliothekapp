// The whole Epstein archive of jmail.world inside the Tresor. Every page is
// put into German while it is read; one tap shows the English words again.

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:webview_flutter/webview_flutter.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_archiv.dart';
import '../../../services/tresor_archiv_service.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'tresor_raum.dart';

const _icons = <String, IconData>{
  'mails': Icons.mail_rounded,
  'chats': Icons.chat_bubble_outline,
  'fotos': Icons.photo_library_outlined,
  'dokumente': Icons.folder_open,
  'fluege': Icons.flight,
  'kontakte': Icons.people_outline,
  'bestellungen': Icons.description_outlined,
  'videos': Icons.play_circle_outline,
  'lexikon': Icons.menu_book,
  'ton': Icons.headphones,
  'kalender': Icons.calendar_today,
};

/// Choice of the sections, with what the archive is and where it comes from.
class TresorArchivScreen extends StatelessWidget {
  const TresorArchivScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.materie,
        title: 'Epstein-Archiv',
        grund: tresorGrund,
        children: [
          const Text(
              'Das ganze Archiv von jmail.world, auf Deutsch. Jede Seite wird '
              'beim Lesen übersetzt. Mit einem Tipp siehst du wieder das '
              'englische Original.',
              style: verborgenText),
          const SizedBox(height: 14),
          for (final t in tresorArchivTeile)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Semantics(
                button: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => verborgenGeh(context, TresorArchivSeite(t)),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: verborgenGold.withValues(alpha: 0.6)),
                    ),
                    child: Row(children: [
                      Icon(_icons[t.id], color: verborgenGold, size: 26),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.name, style: verborgenName),
                              const SizedBox(height: 2),
                              Text(t.satz, style: verborgenSub),
                            ]),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          const VerborgenSeite(
              'Woher das kommt',
              'Fast alles haben das US-Justizministerium und ein Ausschuss '
                  'des US-Kongresses freigegeben. Ein kleiner Teil der E-Mails, '
                  'erkennbar am Zeichen „Yahoo“, stammt aus einem Datenleck '
                  'und wurde von Journalisten veröffentlicht. jmail.world ist '
                  'eine private Seite und zeigt das Material nur an.'),
          const VerborgenSeite(
              'Wichtig beim Lesen',
              'Ein Name in einer E-Mail, auf einem Foto oder in einer '
                  'Flugliste beweist keine Straftat. Die Übersetzung macht eine '
                  'KI, sie kann sich irren. Text auf eingescannten Bildern '
                  'bleibt englisch.'),
        ],
      );
}

class TresorArchivSeite extends StatefulWidget {
  const TresorArchivSeite(this.teil, {super.key, this.service});
  final TresorArchivTeil teil;
  final TresorArchivService? service;

  @override
  State<TresorArchivSeite> createState() => _TresorArchivSeiteState();
}

class _TresorArchivSeiteState extends State<TresorArchivSeite> {
  late final TresorArchivService _service =
      widget.service ?? TresorArchivService();
  late final WebViewController _seite;
  final _reihe = <Map>[];
  String _zeichen = '';
  int _laeuft = 0;
  bool _laedt = true;
  bool _deutsch = true;
  bool _kaputt = false;
  String? _hinweis;

  @override
  void initState() {
    super.initState();
    _seite = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('WbDe', onMessageReceived: _neueTexte)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) => _setze(() {
          _laedt = true;
          _kaputt = false;
          _reihe.clear();
          _zeichen = _neuesZeichen();
        }),
        onPageFinished: (_) {
          _setze(() => _laedt = false);
          if (_deutsch) _einsetzen();
        },
        onWebResourceError: (e) {
          if (e.isForMainFrame ?? false) {
            _setze(() {
              _laedt = false;
              _kaputt = true;
            });
          }
        },
        onNavigationRequest: (r) {
          if (!r.isMainFrame || tresorArchivEigen(r.url)) {
            return NavigationDecision.navigate;
          }
          if (mounted) unawaited(oeffneQuelle(context, r.url));
          return NavigationDecision.prevent;
        },
      ))
      ..loadRequest(Uri.parse('$tresorArchivUrl${widget.teil.pfad}'));
  }

  @override
  void dispose() {
    if (widget.service == null) _service.schliessen();
    super.dispose();
  }

  void _setze(VoidCallback f) {
    if (mounted) setState(f);
  }

  static String _neuesZeichen() {
    final r = Random.secure();
    return [for (var i = 0; i < 16; i++) r.nextInt(256).toRadixString(16)]
        .join();
  }

  void _einsetzen() {
    // Only pages of the archive itself get the script and its mark.
    unawaited(_seite.currentUrl().then((u) async {
      if (tresorArchivEigen(u ?? ''))
        await _js(tresorUebersetzerFuer(_zeichen));
    }));
  }

  Future<void> _js(String code) async {
    try {
      await _seite.runJavaScript(code);
    } catch (_) {
      // The page was left in the meantime.
    }
  }

  void _neueTexte(JavaScriptMessage m) {
    Object? v;
    try {
      v = jsonDecode(m.message);
    } catch (_) {
      return;
    }
    if (_zeichen.isEmpty || tresorSeitenTexte(v, _zeichen) == null) return;
    if (_reihe.length >= 60) return;
    _reihe.add(v! as Map);
    _weiter();
  }

  /// At most two requests at a time, in the order of the page.
  void _weiter() {
    while (mounted && _laeuft < 2 && _reihe.isNotEmpty) {
      final m = _reihe.removeAt(0);
      _setze(() => _laeuft++);
      unawaited(_uebersetze(
              m['id'] as int, [for (final t in m['texte'] as List) '$t'])
          .whenComplete(() {
        _setze(() => _laeuft--);
        _weiter();
      }));
    }
  }

  Future<void> _uebersetze(int id, List<String> texte) async {
    List<String?> de;
    try {
      de = await _service.uebersetzen(texte);
      _setze(() => _hinweis = null);
    } on TresorFehler catch (e) {
      de = List.filled(texte.length, null);
      _setze(() => _hinweis = e.text);
    }
    if (!mounted) return;
    await _js('window.__wbDe && window.__wbDe.fertig('
        '$id, ${jsonEncode(texte)}, ${jsonEncode(de)});');
  }

  void _umschalten() {
    setState(() => _deutsch = !_deutsch);
    if (_deutsch) {
      _einsetzen();
    } else {
      _reihe.clear();
      unawaited(_js('window.__wbDe && window.__wbDe.aus();'));
    }
  }

  Future<void> _zurueck() async {
    final nav = Navigator.of(context);
    if (await _seite.canGoBack()) {
      await _seite.goBack();
    } else if (mounted) {
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final uebersetzt = _deutsch && (_laeuft > 0 || _reihe.isNotEmpty);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (weg, _) {
        if (!weg) unawaited(_zurueck());
      },
      child: WBScaffold(
        world: WBWorld.materie,
        appBar: AppBar(
          backgroundColor: const Color(0xFF14110B),
          foregroundColor: Colors.white,
          leading: IconButton(
            tooltip: 'Archiv schließen',
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(widget.teil.name),
          actions: [
            TextButton.icon(
              onPressed: _umschalten,
              style: TextButton.styleFrom(
                  foregroundColor: verborgenGold,
                  minimumSize: const Size(48, 48)),
              icon: const Icon(Icons.translate_rounded, size: 18),
              label: Text(_deutsch ? 'Original' : 'Deutsch'),
            ),
            IconButton(
              tooltip: 'Neu laden',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () => unawaited(_seite.reload()),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(children: [
            if (_laedt || uebersetzt)
              Semantics(
                label: _laedt ? 'Seite lädt' : 'Seite wird übersetzt',
                child: const LinearProgressIndicator(
                    minHeight: 3, color: verborgenGold),
              ),
            if (_deutsch && _hinweis != null)
              Container(
                width: double.infinity,
                color: const Color(0xFF3A2A10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Text('Noch auf Englisch: $_hinweis',
                    style: verborgenSub.copyWith(color: Colors.white)),
              ),
            Expanded(
              child: _kaputt
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          const Text('Das Archiv ist gerade nicht erreichbar.',
                              textAlign: TextAlign.center,
                              style: verborgenText),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: () => unawaited(_seite.reload()),
                            child: const Text('Noch einmal versuchen'),
                          ),
                        ]),
                      ),
                    )
                  : WebViewWidget(controller: _seite),
            ),
          ]),
        ),
      ),
    );
  }
}
