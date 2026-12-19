// "Ohne Internet" (point 42, Bibliothek ohne Internet): which complete books
// are stored on this phone, how much space they take, load more for the
// road, remove one or all. Says honestly what works offline anyway
// (lessons, files, symbols, timeline ship inside the app) and what needs
// the internet (AI answers, live data, chat).

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/buecher/buch_katalog.dart';
import '../../services/buecher_service.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'mw_teile.dart';

/// "1,4 MB" or "820 KB".
String speicherText(int bytes) {
  if (bytes >= 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1).replaceAll('.', ',')} MB';
  }
  return '${(bytes / 1024).ceil()} KB';
}

class OhneInternetScreen extends StatefulWidget {
  const OhneInternetScreen({super.key, this.dienst, this.start});

  final BuecherService? dienst;

  /// Book id -> bytes on the phone, shown right away (tests and pictures).
  final Map<String, int>? start;

  @override
  State<OhneInternetScreen> createState() => _OhneInternetScreenState();
}

class _OhneInternetScreenState extends State<OhneInternetScreen> {
  late final BuecherService _b = widget.dienst ?? BuecherService.instance;
  Map<String, int>? _da;
  final Set<String> _laedt = {};
  String? _fehler;

  @override
  void initState() {
    super.initState();
    _da = widget.start;
    if (_da == null)
      WidgetsBinding.instance.addPostFrameCallback((_) => _laden());
  }

  Future<void> _laden() async {
    final m = <String, int>{};
    for (final id in await _b.aufDemHandy()) {
      m[id] = await _b.groesseAufDemHandy(id);
    }
    if (mounted) setState(() => _da = m);
  }

  Future<void> _holen(Buch b) async {
    setState(() {
      _laedt.add(b.id);
      _fehler = null;
    });
    try {
      await _b.laden(b.id);
      await _laden();
    } on BuchFehler catch (e) {
      if (mounted) setState(() => _fehler = '${b.titel}: ${e.meldung}');
    } catch (_) {
      if (mounted)
        setState(() => _fehler = '${b.titel} ließ sich gerade nicht laden.');
    } finally {
      if (mounted) setState(() => _laedt.remove(b.id));
    }
  }

  Future<void> _entfernen(Buch b) async {
    await _b.vomHandyEntfernen(b.id);
    await _laden();
    if (mounted) {
      mwMeldung(context,
          '${b.titel} ist vom Handy entfernt. Lesestand und Lesezeichen bleiben.');
    }
  }

  Future<void> _alleEntfernen() async {
    final ok = await mwFrageLoeschen(
        context,
        'Alle Bücher vom Handy entfernen? Lesestand und Lesezeichen bleiben. '
        'Zum Lesen werden sie dann wieder geladen.',
        ja: 'Alle entfernen');
    if (!ok) return;
    for (final id in [...?_da?.keys]) {
      await _b.vomHandyEntfernen(id);
    }
    await _laden();
  }

  @override
  Widget build(BuildContext context) {
    final da = _da;
    final summe = da?.values.fold<int>(0, (a, b) => a + b) ?? 0;
    final aufHandy = [
      for (final b in buchKatalog)
        if (da?.containsKey(b.id) ?? false) b
    ];
    final nochNicht = [
      for (final b in buchKatalog)
        if (!(da?.containsKey(b.id) ?? false)) b
    ];
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Ohne Internet',
      onRefresh: _laden,
      children: [
        const MwTitel('Geht immer, auch ohne Netz'),
        const MwHinweis(
            'Lektionen, Akten, Symbole, Zeitleiste, Begriffe und deine Merkliste '
            'stecken in der App. Sie gehen auch im Flugmodus.',
            icon: Icons.check_rounded),
        const MwHinweis(
            'Braucht Internet: Antworten der KI, Live-Daten wie Erdbeben, Chat und Livestreams.',
            icon: Icons.cloud_off_rounded),
        const MwTitel('Bücher auf diesem Handy'),
        if (da == null)
          const LinearProgressIndicator()
        else ...[
          Text(
              aufHandy.isEmpty
                  ? 'Noch kein Buch gespeichert. Ein Buch bleibt auf dem Handy, sobald du es einmal öffnest oder hier lädst.'
                  : '${aufHandy.length} von ${buchKatalog.length} Büchern, zusammen ${speicherText(summe)}.',
              style: mwGrau),
          const SizedBox(height: 8),
          for (final b in aufHandy)
            _zeile(b,
                rechts: IconButton(
                  tooltip: '${b.titel} vom Handy entfernen',
                  onPressed: () => _entfernen(b),
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.white70),
                ),
                unter: '${b.autor} · ${speicherText(da[b.id] ?? 0)}'),
          if (aufHandy.length > 1)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _alleEntfernen,
                icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                label: const Text('Alle vom Handy entfernen'),
              ),
            ),
          if (_fehler != null)
            MwHinweis(_fehler!, icon: Icons.error_outline_rounded),
          if (nochNicht.isNotEmpty) ...[
            const MwTitel('Für unterwegs laden',
                unter:
                    'Lädt den ganzen Text einmal, dann liest er sich ohne Netz.'),
            for (final b in nochNicht)
              _zeile(b,
                  unter: '${b.autor}, ${b.jahr}',
                  rechts: _laedt.contains(b.id)
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2)))
                      : IconButton(
                          tooltip: '${b.titel} aufs Handy laden',
                          onPressed: () => _holen(b),
                          icon:
                              const Icon(Icons.download_rounded, color: mwGold),
                        )),
          ],
        ],
      ],
    );
  }

  Widget _zeile(Buch b, {required String unter, required Widget rechts}) => Row(
        children: [
          Container(
              width: 4,
              height: 36,
              decoration: BoxDecoration(
                  color: weltFarbe(b.welt),
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PlainText(b.titel, style: mwText),
                  Text(unter,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 13)),
                ],
              ),
            ),
          ),
          rechts,
        ],
      );
}
