// "Weltblick" (point 39, Interaktives Weltobservatorium): the earth and the
// sky right now, from free open sources: earthquakes (USGS), space weather
// (NOAA), the ISS, natural events (NASA EONET), the weather at one's own
// place (Open-Meteo, only after a tap) and "In den Nachrichten" from
// Wikipedia. Every panel names its source and time and says honestly when
// it could not load. The full picture with the map stays in "Welt heute".

import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/device_location_service.dart';
import '../../services/mein_wissen/weltblick.dart';
import '../../services/world_today.dart'
    show EarthPicture, loadEarthPicture, dayAndTime;
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../materie/world_today_screen.dart';
import 'mw_teile.dart';

class WeltblickScreen extends StatefulWidget {
  const WeltblickScreen({super.key, this.dienst, this.erdbild = true});

  final WeltblickService? dienst;

  /// Load the NASA photo of the earth (off in tests).
  final bool erdbild;

  @override
  State<WeltblickScreen> createState() => _WeltblickScreenState();
}

/// One panel: data, error text, or still loading.
class _Teil<T> {
  T? daten;
  String? fehler;
  bool get laedt => daten == null && fehler == null;
}

class _WeltblickScreenState extends State<WeltblickScreen> {
  late final WeltblickService _d = widget.dienst ?? WeltblickService.instance;
  final _beben = _Teil<List<Beben>>();
  final _kp = _Teil<Weltraumwetter>();
  final _iss = _Teil<IssPosition>();
  final _natur = _Teil<List<Naturereignis>>();
  final _wiki = _Teil<WikiTagesblick>();
  final _wetter = _Teil<Wetter>();
  bool _wetterGefragt = false;
  EarthPicture? _erde;

  @override
  void initState() {
    super.initState();
    _alles();
  }

  Future<void> _lade<T>(_Teil<T> t, Future<T> Function() f) async {
    try {
      final d = await f();
      if (mounted) setState(() => t.daten = d);
    } on WeltblickFehler catch (e) {
      if (mounted) setState(() => t.fehler = e.text);
    } catch (_) {
      if (mounted)
        setState(() => t.fehler = 'Das ließ sich gerade nicht laden.');
    }
  }

  Future<void> _alles() async {
    for (final t in [_beben, _kp, _iss, _natur, _wiki]) {
      t
        ..daten = null
        ..fehler = null;
    }
    if (mounted) setState(() {});
    if (widget.erdbild) {
      loadEarthPicture().then((p) {
        if (mounted && p != null) setState(() => _erde = p);
      });
    }
    await Future.wait([
      _lade(_beben, _d.beben),
      _lade(_kp, _d.weltraumwetter),
      _lade(_iss, _d.iss),
      _lade(_natur, _d.ereignisse),
      _lade(_wiki, _d.wikipedia),
      if (_wetterGefragt) _ladeWetter(),
    ]);
  }

  Future<void> _ladeWetter() async {
    setState(() {
      _wetterGefragt = true;
      _wetter
        ..daten = null
        ..fehler = null;
    });
    final ort = await DeviceLocationService.instance.getCurrent();
    if (ort == null) {
      if (mounted) {
        setState(() => _wetter.fehler =
            'Dein Standort ist nicht freigegeben. Erlaube ihn in den Einstellungen des Handys.');
      }
      return;
    }
    await _lade(_wetter, () => _d.wetter(ort.lat, ort.lng));
  }

  void _link(String url) {
    final u = Uri.tryParse(url);
    if (u != null && (u.scheme == 'https' || u.scheme == 'http')) {
      launchUrl(u, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Weltblick',
      onRefresh: _alles,
      children: [
        _kopf(),
        const SizedBox(height: 12),
        _panel(
          icon: Icons.waves,
          titel: 'Erdbeben heute',
          quelle: 'USGS, Stärke ab 4,5, letzte 24 Stunden',
          teil: _beben,
          inhalt: (b) => b.isEmpty
              ? [const Text('Heute kein Beben ab Stärke 4,5.', style: mwText)]
              : [
                  for (final x in b.take(5))
                    _zeile(
                      links: x.staerke.toStringAsFixed(1).replaceAll('.', ','),
                      farbe: x.staerke >= 6 ? const Color(0xFFFF8A65) : mwGold,
                      titel: x.ort,
                      unter: [
                        dayAndTime(x.zeit),
                        if (x.tiefeKm != null) '${x.tiefeKm!.round()} km tief',
                        if (x.tsunami) 'Tsunami-Hinweis',
                      ].join(' · '),
                      url: x.url,
                    ),
                  if (b.length > 5)
                    Text('und ${b.length - 5} weitere', style: mwGrau),
                ],
        ),
        _panel(
          icon: Icons.wb_sunny_rounded,
          titel: 'Weltraumwetter',
          quelle: 'NOAA SWPC, planetarer Kp-Index',
          teil: _kp,
          inhalt: (w) => [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Kp ${w.kp.toStringAsFixed(1).replaceAll('.', ',')}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w600)),
                const SizedBox(width: 10),
                Expanded(child: _KpBalken(werte: w.verlauf)),
              ],
            ),
            const SizedBox(height: 6),
            Text(w.bedeutung, style: mwText),
            Text('Gemessen ${w.zeit} Weltzeit',
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
          ],
        ),
        _panel(
          icon: Icons.satellite,
          titel: 'Die Raumstation ISS',
          quelle: 'wheretheiss.at, gerade eben',
          teil: _iss,
          inhalt: (p) => [
            Text('Gerade ${p.gebiet}', style: mwText),
            Text(
                [
                  koordinaten(p.lat, p.lon),
                  if (p.hoeheKm != null) '${p.hoeheKm!.round()} km hoch',
                  if (p.kmh != null)
                    '${(p.kmh! / 1000).toStringAsFixed(1).replaceAll('.', ',')} Tausend km/h',
                  p.imSchatten ? 'im Erdschatten' : 'im Sonnenlicht',
                ].join(' · '),
                style: mwGrau),
          ],
        ),
        _panel(
          icon: Icons.public_rounded,
          titel: 'Naturereignisse',
          quelle: 'NASA EONET, offene Ereignisse',
          teil: _natur,
          inhalt: (n) => n.isEmpty
              ? [const Text('Gerade nichts gemeldet.', style: mwText)]
              : [
                  for (final e in n.take(5))
                    _zeile(
                      titel: e.titel,
                      unter: [
                        e.art,
                        if (e.datum.length >= 10) e.datum.substring(0, 10)
                      ].where((s) => s.isNotEmpty).join(' · '),
                      url: e.url,
                    ),
                ],
        ),
        _wetterPanel(),
        _panel(
          icon: Icons.newspaper,
          titel: 'In den Nachrichten',
          quelle: 'Wikipedia, heute',
          teil: _wiki,
          inhalt: (w) => w.nachrichten.isEmpty
              ? [
                  const Text('Wikipedia meldet heute nichts Neues.',
                      style: mwText)
                ]
              : [
                  for (final n in w.nachrichten.take(5))
                    _zeile(titel: n.text, url: n.url, zeilen: 4),
                ],
        ),
        const SizedBox(height: 6),
        WBLinkRow(
          link: WBTodayLink(
            icon: Icons.map_rounded,
            label: 'Mehr auf der Karte',
            sub: 'Alles von heute auf einer Weltkarte, in „Welt heute“.',
            onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const WorldTodayScreen())),
          ),
          accent: mwGold,
        ),
      ],
    );
  }

  Widget _kopf() {
    final e = _erde;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (e != null)
              Image.network(e.url,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  errorBuilder: (_, __, ___) => Image.asset(
                      'assets/images/tools/ursprung_sterne.webp',
                      fit: BoxFit.cover))
            else
              Image.asset('assets/images/tools/ursprung_sterne.webp',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const ColoredBox(color: mwKarte)),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xCC000000)],
                  stops: [0.5, 1],
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 12,
              child: Text(
                e == null
                    ? 'Erde und Himmel, gerade jetzt'
                    : 'Die Erde, fotografiert ${dayAndTime(e.taken)} (NASA EPIC)',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    shadows: [Shadow(color: Color(0xE6000000), blurRadius: 6)]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wetterPanel() {
    if (!_wetterGefragt) {
      return MwKarte(
        child: Row(
          children: [
            const Icon(Icons.wb_sunny_rounded, color: mwGold),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Wetter an deinem Ort',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
            MwKnopf('Zeigen', onPressed: _ladeWetter),
          ],
        ),
      );
    }
    return _panel(
      icon: Icons.wb_sunny_rounded,
      titel: 'Wetter an deinem Ort',
      quelle: 'Open-Meteo, jetzt. Dein Ort wird nicht gespeichert.',
      teil: _wetter,
      inhalt: (w) => [
        Text(
            '${w.temperatur.toStringAsFixed(1).replaceAll('.', ',')} °C, ${w.beschreibung}',
            style: const TextStyle(color: Colors.white, fontSize: 20)),
        Text('Wind ${w.wind.round()} km/h · ${w.tag ? 'Tag' : 'Nacht'}',
            style: mwGrau),
      ],
    );
  }

  Widget _panel<T>({
    required IconData icon,
    required String titel,
    required String quelle,
    required _Teil<T> teil,
    required List<Widget> Function(T) inhalt,
  }) {
    final d = teil.daten;
    return MwKarte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: mwGold, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(titel,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (teil.laedt)
            const LinearProgressIndicator()
          else if (d == null)
            MwHinweis(teil.fehler ?? '', icon: Icons.cloud_off_rounded)
          else
            ...inhalt(d),
          const SizedBox(height: 8),
          Text('Quelle: $quelle',
              style: const TextStyle(color: Colors.white60, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _zeile({
    String? links,
    Color farbe = mwGold,
    required String titel,
    String unter = '',
    String url = '',
    int zeilen = 2,
  }) =>
      InkWell(
        onTap: url.isEmpty ? null : () => _link(url),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (links != null)
                SizedBox(
                  width: 44,
                  child: Text(links,
                      style: TextStyle(
                          color: farbe,
                          fontSize: 17,
                          fontWeight: FontWeight.w700)),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlainText(titel,
                        maxLines: zeilen,
                        overflow: TextOverflow.ellipsis,
                        style: mwText),
                    if (unter.isNotEmpty)
                      Text(unter,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 13)),
                  ],
                ),
              ),
              if (url.isNotEmpty)
                const Icon(Icons.chevron_right_rounded,
                    color: Colors.white38, size: 20),
            ],
          ),
        ),
      );
}

/// Small bars of the last Kp values; green calm, gold unsettled, red storm.
class _KpBalken extends StatelessWidget {
  const _KpBalken({required this.werte});
  final List<double> werte;

  @override
  Widget build(BuildContext context) {
    final w = werte.length > 24 ? werte.sublist(werte.length - 24) : werte;
    return Semantics(
      label: 'Verlauf der letzten Messungen',
      child: SizedBox(
        height: 32,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final v in w)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: Container(
                    height: 4 + (v.clamp(0, 9) / 9) * 28,
                    decoration: BoxDecoration(
                      color: v >= 5
                          ? const Color(0xFFFF8A65)
                          : v >= 4
                              ? mwGold
                              : const Color(0xFF6FCF97),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
