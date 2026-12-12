// Card "Übung passend zum Tag" for the day page in Energie.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/spirit_ueberlieferung.dart';
import '../../services/device_location_service.dart';
import '../../services/spirit_day.dart';
import '../../services/spirit_muster.dart';
import '../../services/storage_service.dart';
import '../../services/tag_himmel.dart';
import '../../services/uebung_des_tages.dart';
import '../welten/wissen_bausteine.dart';
import '../wb/wb_panel.dart';
import '../wb/wb_box_decoration.dart';

class UebungTagKarte extends StatefulWidget {
  const UebungTagKarte({super.key, this.jetzt, this.ortSuchen = true});

  /// Fixed time for pictures and tests; otherwise now.
  final DateTime? jetzt;

  /// False skips asking the phone for its place.
  final bool ortSuchen;

  @override
  State<UebungTagKarte> createState() => _UebungTagKarteState();
}

class _UebungTagKarteState extends State<UebungTagKarte> {
  HeuteHimmel? _himmel;
  TagesUebung? _uebung;
  int _woche = 0;
  bool _heuteErledigt = false;
  bool _saving = false;

  DateTime get _now => widget.jetzt ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    double? lat;
    double? lng;
    if (widget.ortSuchen) {
      try {
        final place = await DeviceLocationService.instance.getCurrent();
        lat = place?.lat;
        lng = place?.lng;
      } catch (_) {
        // Without a place the hour is computed for the middle of Germany.
      }
    }
    final now = _now;
    final himmel = heuteHimmel(now, lat: lat, lng: lng);
    List<MusterEintrag> muster = const [];
    List<ErledigteUebung> done = const [];
    try {
      muster = await SpiritMusterLog.laden();
      done = await UebungsLog.laden();
    } catch (_) {
      // Fresh start without history.
    }
    final themen = musterAuswerten(muster);
    final top = themen.where((t) => t.wiederkehrend).toList();
    final uebung = uebungFuer(
      mond: mondGruppe(himmel.mond.phaseKey),
      mondText: himmel.mondText,
      planet: himmel.stunde?.planet ?? tagesHerrscher(now.weekday),
      persoenlicherTag:
          spiritDayNumber(StorageService().getEnergieProfile(), now),
      musterThema: top.isEmpty ? null : top.first.thema,
      zuletzt: UebungsLog.kuerzlich(done, now),
    );
    if (!mounted) return;
    setState(() {
      _himmel = himmel;
      _uebung = uebung;
      _woche = done.where((e) => now.difference(e.am).inDays < 7).length;
      _heuteErledigt = done.any((e) =>
          e.titel == uebung.titel &&
          e.am.year == now.year &&
          e.am.month == now.month &&
          e.am.day == now.day);
    });
  }

  Future<void> _done() async {
    final u = _uebung;
    if (u == null) return;
    setState(() => _saving = true);
    try {
      await UebungsLog.erledigt(u.titel, am: _now);
      if (!mounted) return;
      setState(() {
        _heuteErledigt = true;
        _woche++;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Das konnte gerade nicht gespeichert werden. '
                'Bitte versuch es noch einmal.')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _hhmm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    const text = TextStyle(color: Colors.white70, fontSize: 16, height: 1.45);
    const soft = TextStyle(color: Colors.white60, fontSize: 14);
    final u = _uebung;
    final h = _himmel;
    if (u == null || h == null) {
      return const WBPanel(
        world: WBWorld.energie,
        child: WissenLaden('Ich schaue auf Mond und Planetenstunde …'),
      );
    }
    final accent = context.wb.palette(WBWorld.energie).primary;
    final stunde = h.stunde;
    final quelle = ueberlieferungen['planetenstunden']!;
    return WBPanel(
      world: WBWorld.energie,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Übung passend zum Tag', style: soft),
          const SizedBox(height: 4),
          Text('${u.titel} · ${u.dauer}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          for (var i = 0; i < u.schritte.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    child:
                        Text('${i + 1}.', style: text.copyWith(color: accent)),
                  ),
                  Expanded(child: Text(u.schritte[i], style: text)),
                ],
              ),
            ),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 8),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              title: const Text('Warum diese Übung?',
                  style: TextStyle(color: Colors.white, fontSize: 15)),
              children: [
                for (final w in u.warum)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(w, style: text),
                  ),
                if (stunde != null)
                  Text(
                    'Die ${stunde.planet}-Stunde geht von ${_hhmm(stunde.start)} '
                    'bis ${_hhmm(stunde.ende)} Uhr'
                    '${h.ortGenau ? '' : ', berechnet für die Mitte Deutschlands, weil dein Handy keinen Ort teilt'}.',
                    style: soft,
                  ),
                const SizedBox(height: 6),
                Text(quelle.herkunft, style: soft),
                QuelleLink(quelle.quelle, quelle.url),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Row(children: [
            Expanded(
              child: Text(
                _woche == 0
                    ? 'Diese Woche noch keine Übung gemacht.'
                    : 'Diese Woche $_woche ${_woche == 1 ? 'Übung' : 'Übungen'} gemacht.',
                style: soft,
              ),
            ),
            FilledButton.icon(
              onPressed: _heuteErledigt || _saving ? null : _done,
              icon: Icon(_heuteErledigt
                  ? Icons.check_circle_rounded
                  : Icons.check_rounded),
              label: Text(_heuteErledigt ? 'Erledigt' : 'Gemacht'),
            ),
          ]),
        ],
      ),
    );
  }
}
