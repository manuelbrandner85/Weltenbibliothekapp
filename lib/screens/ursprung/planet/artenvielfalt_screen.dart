// Artenvielfalt – Welt Ursprung, Bereich „Lebendiger Planet“.
//
// A1 Steckbrief je Art (Liste/Raster mit Foto, Detailseite mit Fotos,
//    Bildnachweis, Wikipedia-Kurztext, Beobachtungen weltweit)
// A2 Gefährdung (Rote Liste als Farbband) und Stammbaum Reich → Art
// A3 Suche, „In meiner Nähe“ (Standort nur nach Tippen), Umkreis, Gruppen
// A4 Weltkarte der Sichtungen mit Clustern und kleiner Vorschaukarte
// Daten: Weltenbibliothek-Worker → iNaturalist und Wikipedia.

import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:weltenbibliothek/widgets/wb/wb_satellite_map.dart';

import '../../../utils/map_clustering_helper.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/materie/osint_source_banner.dart';
import '../../../widgets/wb/wb_kit.dart';
import 'artenvielfalt_daten.dart';

const Color _kCyan = Color(0xFF00E9BB);
const Color _kSurface = Color(0xFF0E0A08);
const Color _kBg = Color(0xFF090705);
const Color _kText = Color(0xFFF3EFEA);
const Color _kMuted = Color(0xC2FFFFFF);
const Color _kPlatz = Color(0xFF1B1613);
const Color _kLinie = Color(0x4D00E9BB);

const String _kQuelleStart = 'https://www.inaturalist.org';

Color _gruppenFarbe(String g) {
  switch (g) {
    case 'Pflanzen':
      return const Color(0xFF7FB77E);
    case 'Vögel':
      return const Color(0xFF7AA7D6);
    case 'Säugetiere':
      return const Color(0xFFC9A27A);
    case 'Insekten':
      return const Color(0xFFD8B95B);
    case 'Pilze':
      return const Color(0xFFB9977A);
    case 'Reptilien':
      return const Color(0xFF93B37C);
    case 'Amphibien':
      return const Color(0xFF6FB3A8);
    case 'Fische':
      return const Color(0xFF6E9FC4);
    case 'Weichtiere':
      return const Color(0xFFB59AC2);
    case 'Spinnentiere':
      return const Color(0xFFB08F80);
    default:
      return const Color(0xFF9AA0A6);
  }
}

IconData _gruppenIcon(String g) {
  switch (g) {
    case 'Pflanzen':
      return Icons.eco_rounded;
    case 'Pilze':
      return Icons.spa_rounded;
    case 'Insekten':
    case 'Spinnentiere':
      return Icons.bug_report_rounded;
    case 'Fische':
    case 'Amphibien':
      return Icons.water_drop;
    default:
      return Icons.pets_rounded;
  }
}

/// Öffnet nur echte Web-Links; meldet, wenn es nicht klappt.
Future<void> _oeffnen(BuildContext context, String url) async {
  if (!artIstWebLink(url)) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  var ok = false;
  try {
    ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (!ok) {
    messenger?.showSnackBar(
      const SnackBar(content: Text('Der Link ließ sich nicht öffnen.')),
    );
  }
}

/// Foto aus dem Netz mit ruhigem Platzhalter und Ersatz bei Fehlern.
class _NetzFoto extends StatelessWidget {
  const _NetzFoto(this.url, {this.fit = BoxFit.cover});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (!artIstWebLink(url)) return const _FotoErsatz();
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (_, __) => const ColoredBox(color: _kPlatz),
      errorWidget: (_, __, ___) => const _FotoErsatz(),
    );
  }
}

class _FotoErsatz extends StatelessWidget {
  const _FotoErsatz();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: _kPlatz,
      child: Center(
        child: Icon(Icons.image_not_supported_outlined,
            color: _kMuted, size: 18, semanticLabel: 'Kein Foto'),
      ),
    );
  }
}

Widget _kasten({required Widget child, EdgeInsets? margin}) => Container(
      margin: margin ?? const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.ursprung,
        color: _kSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kLinie),
      ),
      child: child,
    );

Widget _fehlerKasten(String text, VoidCallback onRetry) => _kasten(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.error_outline, color: _kCyan, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(text,
                    style: const TextStyle(
                        color: _kText, fontSize: 15, height: 1.4)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Erneut versuchen'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _kCyan,
              minimumSize: const Size(48, 48),
              side: const BorderSide(color: _kLinie),
              textStyle:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

class _Gruppenmarke extends StatelessWidget {
  const _Gruppenmarke(this.gruppe);
  final String gruppe;

  @override
  Widget build(BuildContext context) {
    final c = _gruppenFarbe(gruppe);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: WBBoxDecoration(
        world: WBWorld.ursprung,
        color: c.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: c.withValues(alpha: 0.45)),
      ),
      child: Text(gruppe,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              color: Color.lerp(c, Colors.white, 0.35),
              fontSize: 14,
              fontWeight: FontWeight.w600)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Übersicht
// ─────────────────────────────────────────────────────────────────────────────

/// Artenvielfalt – aktuelle Sichtungen weltweit oder in der Nähe.
class BiodiversityScreen extends StatefulWidget {
  const BiodiversityScreen({super.key, this.suche = ''});

  /// Species to look for first.
  final String suche;

  @override
  State<BiodiversityScreen> createState() => _BiodiversityScreenState();
}

class _BiodiversityScreenState extends State<BiodiversityScreen> {
  final ArtenvielfaltApi _api = ArtenvielfaltApi();
  final TextEditingController _suche = TextEditingController();

  List<ArtBeobachtung> _items = const [];
  int _count = 0;
  int _page = 1;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  String? _moreError;
  String _source = 'iNaturalist';
  String _sourceUrl = _kQuelleStart;
  int _req = 0;

  String _query = '';
  double? _lat;
  double? _lon;
  int _radius = 50;
  bool _locating = false;
  String? _ortHinweis;
  bool _ortEinstellungen = false;

  String? _gruppe;
  bool _karte = false;
  ArtBeobachtung? _gewaehlt;

  bool get _nah => _lat != null && _lon != null;

  List<ArtBeobachtung> get _sichtbar {
    final g = _gruppe;
    return g == null ? _items : _items.where((e) => e.group == g).toList();
  }

  @override
  void initState() {
    super.initState();
    _suche.text = _query = widget.suche;
    unawaited(_load());
  }

  @override
  void dispose() {
    _suche.dispose();
    super.dispose();
  }

  Future<void> _load({bool more = false}) async {
    final id = ++_req;
    final page = more ? _page + 1 : 1;
    setState(() {
      if (more) {
        _loadingMore = true;
        _moreError = null;
      } else {
        _loading = true;
        _error = null;
        _moreError = null;
        _gewaehlt = null;
      }
    });
    try {
      final s = await _api.beobachtungen(
        query: _query,
        lat: _lat,
        lon: _lon,
        radius: _radius,
        page: page,
      );
      if (!mounted || id != _req) return;
      setState(() {
        final bekannt = <String>{if (more) ..._items.map((e) => e.id)};
        final neu =
            s.items.where((e) => e.id.isEmpty || bekannt.add(e.id)).toList();
        _items = more ? [..._items, ...neu] : neu;
        _count = s.count;
        _page = page;
        _hasMore = neu.isNotEmpty && _items.length < s.count;
        if (s.source.isNotEmpty) _source = s.source;
        if (s.sourceUrl.isNotEmpty) _sourceUrl = s.sourceUrl;
        final g = _gruppe;
        if (g != null && !_items.any((e) => e.group == g)) _gruppe = null;
      });
    } on ArtenFehler catch (e) {
      if (!mounted || id != _req) return;
      setState(() {
        if (more) {
          _moreError = e.meldung;
        } else {
          _error = e.meldung;
          _items = const [];
          _count = 0;
          _hasMore = false;
        }
      });
    } catch (_) {
      if (!mounted || id != _req) return;
      setState(() {
        const m = 'Die Daten ließen sich nicht laden. Bitte erneut versuchen.';
        if (more) {
          _moreError = m;
        } else {
          _error = m;
          _items = const [];
          _count = 0;
          _hasMore = false;
        }
      });
    } finally {
      if (mounted && id == _req) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  void _suchen(String text) {
    _query = text.trim();
    FocusScope.of(context).unfocus();
    unawaited(_load());
  }

  void _sucheLeeren() {
    _suche.clear();
    if (_query.isNotEmpty) {
      _query = '';
      unawaited(_load());
    }
  }

  Future<void> _naheUmschalten() async {
    if (_nah) {
      setState(() {
        _lat = null;
        _lon = null;
        _ortHinweis = null;
        _ortEinstellungen = false;
      });
      await _load();
      return;
    }
    if (_locating) return;
    setState(() {
      _locating = true;
      _ortHinweis = null;
      _ortEinstellungen = false;
    });
    String? hinweis;
    var einstellungen = false;
    double? lat;
    double? lon;
    try {
      final an = await geo.Geolocator.isLocationServiceEnabled();
      if (!an) {
        hinweis = 'Der Standort ist am Gerät ausgeschaltet. Schalte ihn ein '
            'und tippe dann noch einmal auf „In meiner Nähe“.';
      } else {
        var perm = await geo.Geolocator.checkPermission();
        if (perm == geo.LocationPermission.denied) {
          perm = await geo.Geolocator.requestPermission();
        }
        if (perm == geo.LocationPermission.deniedForever) {
          hinweis = 'Die App darf deinen Standort nicht nutzen. Du kannst es '
              'in den Einstellungen erlauben. Bis dahin siehst du Sichtungen '
              'aus aller Welt.';
          einstellungen = true;
        } else if (perm == geo.LocationPermission.denied) {
          hinweis = 'Kein Problem – ohne Standort zeigen wir dir Sichtungen '
              'aus aller Welt.';
        } else {
          final pos = await geo.Geolocator.getCurrentPosition(
            locationSettings: const geo.LocationSettings(
              accuracy: geo.LocationAccuracy.low,
              timeLimit: Duration(seconds: 12),
            ),
          );
          lat = pos.latitude;
          lon = pos.longitude;
        }
      }
    } catch (_) {
      hinweis = 'Dein Standort ließ sich gerade nicht bestimmen. '
          'Bitte später noch einmal versuchen.';
    }
    if (!mounted) return;
    final gefunden = lat != null && lon != null;
    setState(() {
      _locating = false;
      _ortHinweis = hinweis;
      _ortEinstellungen = einstellungen;
      if (gefunden) {
        _lat = lat;
        _lon = lon;
      }
    });
    if (gefunden) await _load();
  }

  Future<void> _einstellungenOeffnen() async {
    try {
      await geo.Geolocator.openAppSettings();
    } catch (_) {
      // Ohne Einstellungs-Seite (z. B. im Browser) bleibt der Hinweis stehen.
    }
  }

  void _radiusWaehlen(int r) {
    if (r == _radius) return;
    setState(() => _radius = r);
    if (_nah) unawaited(_load());
  }

  void _steckbrief(ArtBeobachtung o) {
    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _ArtSteckbriefScreen(beobachtung: o),
      ),
    ));
  }

  // ── Aufbau ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.ursprung,
      backgroundColor: _kBg,
      appBar: WBGlassAppBar(
        world: WBWorld.ursprung,
        titleWidget: const Row(children: [
          Icon(Icons.eco_rounded, color: _kCyan, size: 22),
          SizedBox(width: 8),
          Flexible(
            child: Text('Artenvielfalt',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: _kCyan),
            tooltip: 'Neu laden',
            onPressed: _loading ? null : () => unawaited(_load()),
          ),
        ],
      ),
      body: _karte ? _kartenAnsicht(context) : _listenAnsicht(),
    );
  }

  Widget _herkunft() => OsintSourceBanner(
        source: 'Aktuelle Sichtungen von Pflanzen, Tieren und Pilzen aus '
            'iNaturalist. Dort fotografieren und bestimmen Menschen auf der '
            'ganzen Welt gemeinsam Lebewesen. Die Fotos stehen unter '
            'Creative-Commons-Lizenzen, der Urheber steht bei jedem Bild.',
        accent: _kCyan,
        sources: [OsintSource(_source, _sourceUrl)],
      );

  Widget _bedienung() {
    final gruppen = <String>[
      ...kArtenGruppen.where((g) => _items.any((e) => e.group == g)),
      ..._items
          .map((e) => e.group)
          .where((g) => !kArtenGruppen.contains(g))
          .toSet(),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _suche,
          textInputAction: TextInputAction.search,
          onSubmitted: _suchen,
          style: const TextStyle(color: _kText, fontSize: 16),
          cursorColor: _kCyan,
          decoration: InputDecoration(
            hintText: 'Art suchen, z. B. Amsel',
            hintMaxLines: 1,
            hintStyle: const TextStyle(color: _kMuted, fontSize: 15),
            filled: true,
            fillColor: _kSurface,
            prefixIcon: const Icon(Icons.search_rounded,
                color: _kCyan, size: 20, semanticLabel: 'Suche'),
            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _suche,
              builder: (_, v, __) => v.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      tooltip: 'Suche leeren',
                      icon: const Icon(Icons.close_rounded,
                          color: _kMuted, size: 18),
                      onPressed: _sucheLeeren,
                    ),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _kLinie),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _kCyan, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _locating ? null : _naheUmschalten,
              icon: _locating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: _kCyan),
                    )
                  : Icon(_nah ? Icons.close_rounded : Icons.my_location,
                      size: 18),
              label: Text(_locating
                  ? 'Standort wird gesucht …'
                  : (_nah ? 'Nähe beenden' : 'In meiner Nähe')),
              style: OutlinedButton.styleFrom(
                foregroundColor: _kCyan,
                backgroundColor:
                    _nah ? _kCyan.withValues(alpha: 0.14) : Colors.transparent,
                minimumSize: const Size(48, 48),
                side: BorderSide(
                    color: _nah ? _kCyan : _kCyan.withValues(alpha: 0.45)),
                textStyle:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
            _ansichtWahl(),
          ],
        ),
        if (_nah) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Umkreis:',
                  style: TextStyle(color: _kMuted, fontSize: 14)),
              for (final r in kArtenRadien)
                ChoiceChip(
                  label: Text('$r km'),
                  selected: _radius == r,
                  showCheckmark: false,
                  onSelected: (_) => _radiusWaehlen(r),
                  backgroundColor: _kSurface,
                  selectedColor: _kCyan.withValues(alpha: 0.22),
                  side: BorderSide(color: _radius == r ? _kCyan : _kLinie),
                  labelStyle: TextStyle(
                      color: _radius == r ? _kText : _kMuted,
                      fontSize: 14,
                      fontWeight: FontWeight.w600),
                ),
            ],
          ),
        ],
        if (_ortHinweis != null) ...[
          const SizedBox(height: 12),
          _kasten(
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        color: _kCyan, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(_ortHinweis!,
                          style: const TextStyle(
                              color: _kText, fontSize: 14, height: 1.4)),
                    ),
                  ],
                ),
                if (_ortEinstellungen)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: _einstellungenOeffnen,
                      style: TextButton.styleFrom(
                        foregroundColor: _kCyan,
                        minimumSize: const Size(48, 48),
                        textStyle: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      child: const Text('Einstellungen öffnen'),
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (gruppen.isNotEmpty && !_loading && _error == null) ...[
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _gruppenChip(null, 'Alle'),
                for (final g in gruppen) _gruppenChip(g, g),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _gruppenChip(String? wert, String text) {
    final an = _gruppe == wert;
    final farbe = wert == null ? _kCyan : _gruppenFarbe(wert);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(text),
        selected: an,
        showCheckmark: false,
        onSelected: (_) => setState(() {
          _gruppe = wert;
          _gewaehlt = null;
        }),
        backgroundColor: _kSurface,
        selectedColor: farbe.withValues(alpha: 0.24),
        side: BorderSide(color: an ? farbe : _kLinie),
        labelStyle: TextStyle(
            color: an ? _kText : _kMuted,
            fontSize: 14,
            fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _ansichtWahl() {
    Widget knopf(String text, IconData icon, bool an, VoidCallback onTap) {
      return Semantics(
        button: true,
        selected: an,
        label: 'Ansicht $text',
        excludeSemantics: true,
        child: Material(
          color: an ? _kCyan.withValues(alpha: 0.18) : Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 18, color: an ? _kCyan : _kMuted),
                    const SizedBox(width: 6),
                    Text(text,
                        style: TextStyle(
                            color: an ? _kText : _kMuted,
                            fontSize: 15,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: WBBoxDecoration(
        world: WBWorld.ursprung,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kLinie),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            knopf('Liste', Icons.list, !_karte, () {
              if (_karte) setState(() => _karte = false);
            }),
            Container(width: 1, height: 46, color: _kLinie),
            knopf('Karte', Icons.map_rounded, _karte, () {
              if (!_karte) setState(() => _karte = true);
            }),
          ],
        ),
      ),
    );
  }

  String get _ueberschrift {
    if (_query.isNotEmpty) {
      return _nah
          ? 'Sichtungen von „$_query“ im Umkreis von $_radius km'
          : 'Sichtungen von „$_query“';
    }
    return _nah
        ? 'Neueste Sichtungen im Umkreis von $_radius km'
        : 'Neueste Sichtungen weltweit';
  }

  String get _leerText {
    final g = _gruppe;
    if (g != null && _items.isNotEmpty) {
      return 'In diesen Ergebnissen gibt es keine Sichtungen der Gruppe $g.';
    }
    if (_query.isNotEmpty) {
      return 'Zu „$_query“ wurden keine Sichtungen gefunden. Prüfe die '
          'Schreibweise oder suche mit dem lateinischen Namen.';
    }
    if (_nah) {
      return 'Im Umkreis von $_radius km gibt es gerade keine Sichtungen mit '
          'Foto. Wähle einen größeren Umkreis.';
    }
    return 'Gerade wurden keine Sichtungen gefunden. Bitte später erneut '
        'versuchen.';
  }

  Widget _leerKasten() => _kasten(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.travel_explore_rounded, color: _kCyan, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(_leerText,
                  style: const TextStyle(
                      color: _kText, fontSize: 15, height: 1.4)),
            ),
          ],
        ),
      );

  // ── Liste / Raster ────────────────────────────────────────────────────────

  Widget _listenAnsicht() {
    return RefreshIndicator(
      color: _kCyan,
      backgroundColor: _kSurface,
      onRefresh: () => _load(),
      child: LayoutBuilder(builder: (context, box) {
        final raster = box.maxWidth >= 640;
        final schrift = MediaQuery.textScalerOf(context).scale(14) / 14;
        final kachelHoehe = 172.0 + 128.0 * math.max(1.0, schrift).toDouble();
        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [_herkunft(), _bedienung()],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: _ergebnisse(raster, kachelHoehe),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        );
      }),
    );
  }

  Widget _ergebnisse(bool raster, double kachelHoehe) {
    SliverGridDelegate gitter() => SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 300,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: kachelHoehe,
        );

    if (_loading) {
      return raster
          ? SliverGrid(
              gridDelegate: gitter(),
              delegate: SliverChildBuilderDelegate(
                (_, __) => const _Skelett(kachel: true),
                childCount: 6,
              ),
            )
          : SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, __) => const _Skelett(kachel: false),
                childCount: 6,
              ),
            );
    }
    final fehler = _error;
    if (fehler != null) {
      return SliverToBoxAdapter(
          child: _fehlerKasten(fehler, () => unawaited(_load())));
    }
    final liste = _sichtbar;
    if (liste.isEmpty) return SliverToBoxAdapter(child: _leerKasten());

    final kopf = Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_ueberschrift,
              style: const TextStyle(
                  color: _kText, fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(
            '${artZahl(liste.length)} angezeigt'
            '${_count > 0 ? ' von ${artZahl(_count)}' : ''} · Quelle: $_source',
            style: const TextStyle(color: _kMuted, fontSize: 14),
          ),
        ],
      ),
    );

    final fuss = _mehrFuss();

    if (raster) {
      return SliverMainAxisGroup(slivers: [
        SliverToBoxAdapter(child: kopf),
        SliverGrid(
          gridDelegate: gitter(),
          delegate: SliverChildBuilderDelegate(
            (_, i) => _ArtKachel(
                beobachtung: liste[i], onTap: () => _steckbrief(liste[i])),
            childCount: liste.length,
          ),
        ),
        SliverToBoxAdapter(child: fuss),
      ]);
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (_, i) {
          if (i == 0) return kopf;
          if (i == liste.length + 1) return fuss;
          final o = liste[i - 1];
          return _ArtZeile(beobachtung: o, onTap: () => _steckbrief(o));
        },
        childCount: liste.length + 2,
      ),
    );
  }

  Widget _mehrFuss() {
    final fehler = _moreError;
    if (!_hasMore && fehler == null) return const SizedBox(height: 4);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          if (fehler != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(fehler,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _kMuted, fontSize: 14)),
            ),
          if (_loadingMore)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2, color: _kCyan),
              ),
            )
          else
            OutlinedButton.icon(
              onPressed: () => unawaited(_load(more: true)),
              icon: Icon(
                  fehler != null
                      ? Icons.refresh_rounded
                      : Icons.expand_more_rounded,
                  size: 18),
              label: Text(fehler != null ? 'Erneut versuchen' : 'Mehr laden'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _kCyan,
                minimumSize: const Size(48, 48),
                side: const BorderSide(color: _kLinie),
                textStyle:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }

  // ── Karte ─────────────────────────────────────────────────────────────────

  double get _zoomFuerRadius {
    switch (_radius) {
      case 10:
        return 10;
      case 50:
        return 8;
      default:
        return 6;
    }
  }

  Widget _kartenAnsicht(BuildContext context) {
    final hoehe = MediaQuery.sizeOf(context).height;
    return Column(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: hoehe * 0.42),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: _bedienung(),
          ),
        ),
        Expanded(child: _karteInhalt()),
      ],
    );
  }

  Widget _karteInhalt() {
    if (_loading) {
      return const Center(
        child: WBLoading(
            label: 'Sichtungen werden geladen …', world: WBWorld.ursprung),
      );
    }
    final fehler = _error;
    if (fehler != null) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _fehlerKasten(fehler, () => unawaited(_load())),
      );
    }
    final punkte = _sichtbar.where((e) => e.hatOrt).toList();
    if (punkte.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _items.isEmpty
            ? _leerKasten()
            : _kasten(
                child: const Text(
                    'Diese Sichtungen haben keine Ortsangabe. In der Liste '
                    'siehst du sie trotzdem.',
                    style: TextStyle(color: _kText, fontSize: 15, height: 1.4)),
              ),
      );
    }
    final lat = _lat;
    final lon = _lon;
    final mitte =
        (lat != null && lon != null) ? LatLng(lat, lon) : const LatLng(25, 10);
    final gewaehlt = _gewaehlt;
    return Stack(
      children: [
        FlutterMap(
          key: ValueKey('arten-karte-$lat-$lon-$_radius'),
          options: MapOptions(
            initialCenter: mitte,
            initialZoom: _nah ? _zoomFuerRadius : 1.6,
            minZoom: 1.5,
            maxZoom: 17,
            backgroundColor: _kBg,
            onTap: (_, __) {
              if (_gewaehlt != null) setState(() => _gewaehlt = null);
            },
          ),
          children: [
            ...wbSatelliteLayers(context),
            MapClusteringHelper.createClusterLayer(
              markers: [
                for (final o in punkte)
                  Marker(
                    point: LatLng(o.lat!, o.lon!),
                    width: 48,
                    height: 48,
                    child: Semantics(
                      button: true,
                      label: '${o.anzeigeName}, ${o.group}. Vorschau öffnen',
                      child: GestureDetector(
                        onTap: () => setState(() => _gewaehlt = o),
                        child: WBMapPin(
                          color: _gruppenFarbe(o.group),
                          icon: _gruppenIcon(o.group),
                          isSelected: gewaehlt?.id == o.id,
                        ),
                      ),
                    ),
                  ),
              ],
              clusterColor: _kCyan.withValues(alpha: 0.85),
              maxClusterRadius:
                  MapClusteringHelper.calculateOptimalClusterRadius(
                      punkte.length),
              showPopup: false,
            ),
          ],
        ),
        Positioned(
          left: 12,
          top: 12,
          right: 48,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Semantics(
              link: true,
              label: 'Quelle $_source öffnen',
              excludeSemantics: true,
              child: Material(
                color: const Color(0xE60E0A08),
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => unawaited(_oeffnen(context, _sourceUrl)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text(
                      '${artZahl(punkte.length)} Sichtungen · Quelle: $_source',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: _kText,
                          fontSize: 14,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (gewaehlt != null)
          Positioned(
            left: 12,
            right: 12,
            bottom: 16,
            child: _Vorschaukarte(
              beobachtung: gewaehlt,
              onOpen: () => _steckbrief(gewaehlt),
              onClose: () => setState(() => _gewaehlt = null),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bausteine der Übersicht
// ─────────────────────────────────────────────────────────────────────────────

String _sichtungsLabel(ArtBeobachtung o) {
  final teile = <String>[
    o.anzeigeName,
    if (o.zweitName.isNotEmpty) o.zweitName,
    o.group,
    if (o.place.isNotEmpty) o.place,
    if (o.date.isNotEmpty) 'gesehen am ${artDatum(o.date)}',
  ];
  return '${teile.join(', ')}. Steckbrief öffnen';
}

class _ArtTexte extends StatelessWidget {
  const _ArtTexte(this.o);
  final ArtBeobachtung o;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(o.anzeigeName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: _kText,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                height: 1.25)),
        if (o.zweitName.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(o.zweitName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: _kMuted, fontSize: 14, fontStyle: FontStyle.italic)),
        ],
        const SizedBox(height: 6),
        Row(
          children: [
            Flexible(child: _Gruppenmarke(o.group)),
            if (o.date.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(artDatum(o.date),
                  style: const TextStyle(color: _kMuted, fontSize: 14)),
            ],
          ],
        ),
        if (o.place.isNotEmpty) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.place_rounded, color: _kMuted, size: 16),
              const SizedBox(width: 4),
              Expanded(
                child: Text(o.place,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _kMuted, fontSize: 14)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Eine Sichtung als Zeile (schmale Bildschirme).
class _ArtZeile extends StatelessWidget {
  const _ArtZeile({required this.beobachtung, required this.onTap});
  final ArtBeobachtung beobachtung;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final o = beobachtung;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        label: _sichtungsLabel(o),
        excludeSemantics: true,
        child: Material(
          color: _kSurface,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: WBBoxDecoration(
                world: WBWorld.ursprung,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _kLinie),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                        width: 96, height: 96, child: _NetzFoto(o.bild)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: _ArtTexte(o)),
                  const Icon(Icons.chevron_right_rounded,
                      color: _kMuted, size: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Eine Sichtung als Kachel (breite Bildschirme).
class _ArtKachel extends StatelessWidget {
  const _ArtKachel({required this.beobachtung, required this.onTap});
  final ArtBeobachtung beobachtung;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final o = beobachtung;
    return Semantics(
      button: true,
      label: _sichtungsLabel(o),
      excludeSemantics: true,
      child: Material(
        color: _kSurface,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 160, child: _NetzFoto(o.bild)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                  child: _ArtTexte(o),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lade-Skelett in Form einer Zeile oder Kachel.
class _Skelett extends StatelessWidget {
  const _Skelett({required this.kachel});
  final bool kachel;

  @override
  Widget build(BuildContext context) {
    Widget balken(double breite, double hoehe) => Container(
          width: breite,
          height: hoehe,
          decoration: WBBoxDecoration(
            world: WBWorld.ursprung,
            color: _kPlatz,
            borderRadius: BorderRadius.circular(6),
          ),
        );
    final texte = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        balken(140, 16),
        const SizedBox(height: 8),
        balken(100, 14),
        const SizedBox(height: 10),
        balken(160, 14),
      ],
    );
    return Semantics(
      label: 'Wird geladen',
      excludeSemantics: true,
      child: Container(
        margin: kachel ? EdgeInsets.zero : const EdgeInsets.only(bottom: 10),
        padding: EdgeInsets.all(kachel ? 0 : 10),
        decoration: WBBoxDecoration(
          world: WBWorld.ursprung,
          color: _kSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _kLinie),
        ),
        child: kachel
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(height: 160, color: _kPlatz),
                  Padding(padding: const EdgeInsets.all(12), child: texte),
                ],
              )
            : Row(
                children: [
                  balken(96, 96),
                  const SizedBox(width: 12),
                  Expanded(child: texte),
                ],
              ),
      ),
    );
  }
}

/// Kleine Karte über der Weltkarte nach Antippen eines Markers.
class _Vorschaukarte extends StatelessWidget {
  const _Vorschaukarte({
    required this.beobachtung,
    required this.onOpen,
    required this.onClose,
  });

  final ArtBeobachtung beobachtung;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final o = beobachtung;
    return Material(
      color: _kSurface,
      elevation: 6,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.ursprung,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _kCyan.withValues(alpha: 0.45)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Semantics(
                button: true,
                label: _sichtungsLabel(o),
                excludeSemantics: true,
                child: InkWell(
                  onTap: onOpen,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                              width: 80, height: 80, child: _NetzFoto(o.bild)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ArtTexte(o),
                              const SizedBox(height: 6),
                              const Text('Steckbrief öffnen',
                                  style: TextStyle(
                                      color: _kCyan,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Vorschau schließen',
              icon: const Icon(Icons.close_rounded, color: _kMuted, size: 18),
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Steckbrief
// ─────────────────────────────────────────────────────────────────────────────

class _ArtSteckbriefScreen extends StatefulWidget {
  const _ArtSteckbriefScreen({required this.beobachtung});
  final ArtBeobachtung beobachtung;

  @override
  State<_ArtSteckbriefScreen> createState() => _ArtSteckbriefScreenState();
}

class _ArtSteckbriefScreenState extends State<_ArtSteckbriefScreen> {
  final ArtenvielfaltApi _api = ArtenvielfaltApi();
  final PageController _seiten = PageController();

  ArtTaxon? _taxon;
  bool _loading = true;
  String? _error;
  int _foto = 0;

  ArtBeobachtung get _o => widget.beobachtung;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _seiten.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final t = await _api.taxon(_o.taxonId);
      if (!mounted) return;
      setState(() => _taxon = t);
    } on ArtenFehler catch (e) {
      if (mounted) setState(() => _error = e.meldung);
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'Der Steckbrief ließ sich nicht laden. Bitte erneut versuchen.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Foto der Sichtung zuerst, dann die Fotos der Art (ohne Doppelte).
  List<ArtFoto> get _fotos {
    final liste = <ArtFoto>[];
    final gesehen = <String>{};
    void dazu(String url, String credit) {
      if (artIstWebLink(url) && gesehen.add(url)) {
        liste.add(ArtFoto(url, credit));
      }
    }

    dazu(_o.grossBild, _o.photoCredit);
    for (final f in _taxon?.photos ?? const <ArtFoto>[]) {
      dazu(f.url, f.credit);
    }
    return liste;
  }

  String get _name {
    final t = _taxon;
    if (t != null && t.name.isNotEmpty) return t.name;
    return _o.anzeigeName;
  }

  String get _latein {
    final t = _taxon;
    final sci = (t != null && t.sciName.isNotEmpty) ? t.sciName : _o.sciName;
    return sci == _name ? '' : sci;
  }

  void _blaettern(int richtung, int anzahl) {
    final ziel = (_foto + richtung).clamp(0, anzahl - 1);
    if (ziel == _foto) return;
    unawaited(_seiten.animateToPage(ziel,
        duration: const Duration(milliseconds: 280), curve: Curves.easeOut));
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.ursprung,
      backgroundColor: _kBg,
      appBar: WBGlassAppBar(
        world: WBWorld.ursprung,
        titleWidget: Text(_name,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: LayoutBuilder(builder: (context, box) {
        final breite = math.min(box.maxWidth, 820.0);
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: breite,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                _galerie(breite),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _inhalt(),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _galerie(double breite) {
    final fotos = _fotos;
    final hoehe = math.min(breite * 0.75, 460.0);
    if (fotos.isEmpty) {
      return SizedBox(
        height: math.min(hoehe, 200.0),
        child:
            _loading ? const ColoredBox(color: _kPlatz) : const _FotoErsatz(),
      );
    }
    final n = fotos.length;
    final aktiv = _foto.clamp(0, n - 1);
    final credit = fotos[aktiv].credit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: hoehe,
          child: Stack(
            children: [
              Positioned.fill(
                child: PageView.builder(
                  controller: _seiten,
                  itemCount: n,
                  onPageChanged: (i) => setState(() => _foto = i),
                  itemBuilder: (_, i) => Semantics(
                    image: true,
                    label: 'Foto ${i + 1} von $n: $_name',
                    child: ColoredBox(
                      color: _kPlatz,
                      child: _NetzFoto(fotos[i].url),
                    ),
                  ),
                ),
              ),
              if (n > 1) ...[
                Positioned(
                  left: 4,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _RundKnopf(
                      icon: Icons.chevron_right_rounded,
                      gespiegelt: true,
                      tooltip: 'Vorheriges Foto',
                      onPressed: aktiv > 0 ? () => _blaettern(-1, n) : null,
                    ),
                  ),
                ),
                Positioned(
                  right: 4,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _RundKnopf(
                      icon: Icons.chevron_right_rounded,
                      tooltip: 'Nächstes Foto',
                      onPressed: aktiv < n - 1 ? () => _blaettern(1, n) : null,
                    ),
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: WBBoxDecoration(
                      world: WBWorld.ursprung,
                      color: const Color(0xCC000000),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('${aktiv + 1} / $n',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child:
                    Icon(Icons.info_outline_rounded, color: _kMuted, size: 16),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Bild: ${credit.isEmpty ? 'Urheber siehe iNaturalist' : credit}'
                  ' · über iNaturalist',
                  style: const TextStyle(
                      color: _kMuted, fontSize: 14, height: 1.35),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _inhalt() {
    final t = _taxon;
    final rang = t?.rank ?? '';
    return [
      Text(_name,
          style: const TextStyle(
              color: _kText,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              height: 1.2)),
      if (_latein.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(_latein,
            style: const TextStyle(
                color: _kMuted, fontSize: 17, fontStyle: FontStyle.italic)),
      ],
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _Gruppenmarke((t != null && t.group.isNotEmpty) ? t.group : _o.group),
          if (rang.isNotEmpty)
            Text('Rang: $rang',
                style: const TextStyle(color: _kMuted, fontSize: 14)),
        ],
      ),
      const SizedBox(height: 16),
      _sichtung(),
      if (_loading)
        const _SteckbriefSkelett()
      else if (_error != null)
        _fehlerKasten(_error!, () => unawaited(_load()))
      else if (t != null) ...[
        _abschnitt('Gefährdung', Icons.shield_outlined,
            _Gefaehrdungsband(t.conservation)),
        if (t.ancestors.isNotEmpty)
          _abschnitt('Stammbaum', Icons.account_tree_rounded,
              _Stammbaum(_stammbaum(t))),
        _abschnitt('Kurz erklärt', Icons.menu_book_rounded, _wissen(t)),
        _abschnitt(
          'Beobachtungen weltweit',
          Icons.public_rounded,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(artZahl(t.observations),
                  style: const TextStyle(
                      color: _kCyan,
                      fontSize: 28,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(
                  t.observations == 1
                      ? 'Sichtung dieser Art auf iNaturalist'
                      : 'Sichtungen dieser Art auf iNaturalist',
                  style: const TextStyle(color: _kMuted, fontSize: 14)),
            ],
          ),
        ),
      ],
      const SizedBox(height: 4),
      OsintSourceBanner(
        source: 'Fotos, Sichtungen und Systematik: iNaturalist – Menschen '
            'weltweit fotografieren und bestimmen dort Lebewesen. Fotos unter '
            'Creative-Commons-Lizenzen. Kurztext: deutsche Wikipedia '
            '(CC BY-SA 4.0).',
        accent: _kCyan,
        sources: [
          OsintSource(
              'iNaturalist',
              (t != null && artIstWebLink(t.sourceUrl))
                  ? t.sourceUrl
                  : _kQuelleStart),
          OsintSource(
              'Wikipedia',
              (t != null && artIstWebLink(t.wikiUrl))
                  ? t.wikiUrl
                  : 'https://de.wikipedia.org'),
        ],
      ),
    ];
  }

  /// Kette Reich → Art; die Art selbst steht immer am Ende.
  List<ArtVorfahr> _stammbaum(ArtTaxon t) {
    final kette = [...t.ancestors];
    final hatArt = kette.isNotEmpty &&
        (kette.last.rank == 'Art' ||
            (t.sciName.isNotEmpty && kette.last.sciName == t.sciName));
    if (!hatArt && (t.name.isNotEmpty || t.sciName.isNotEmpty)) {
      kette.add(ArtVorfahr(
        rank: t.rank.isNotEmpty ? t.rank : 'Art',
        name: t.name,
        sciName: t.sciName,
      ));
    }
    return kette;
  }

  Widget _sichtung() {
    final o = _o;
    return _kasten(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Diese Sichtung',
              style: TextStyle(
                  color: _kText, fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (o.place.isNotEmpty) _infoZeile(Icons.place_rounded, o.place),
          if (o.date.isNotEmpty)
            _infoZeile(Icons.event_rounded, 'Gesehen am ${artDatum(o.date)}'),
          if (o.place.isEmpty && o.date.isEmpty)
            const Text('Ort und Datum wurden nicht angegeben.',
                style: TextStyle(color: _kMuted, fontSize: 14)),
          if (artIstWebLink(o.url))
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => unawaited(_oeffnen(context, o.url)),
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: const Text('Sichtung auf iNaturalist ansehen'),
                style: TextButton.styleFrom(
                  foregroundColor: _kCyan,
                  minimumSize: const Size(48, 48),
                  textStyle: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _infoZeile(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(icon, color: _kMuted, size: 18),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text,
                  style: const TextStyle(
                      color: _kText, fontSize: 15, height: 1.35)),
            ),
          ],
        ),
      );

  Widget _abschnitt(String titel, IconData icon, Widget kind) => _kasten(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: _kCyan, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(titel,
                      style: const TextStyle(
                          color: _kText,
                          fontSize: 17,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            kind,
          ],
        ),
      );

  Widget _wissen(ArtTaxon t) {
    final link = artIstWebLink(t.wikiUrl);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.summary.isNotEmpty
              ? t.summary
              : 'Zu dieser Art gibt es noch keinen deutschen Wikipedia-Text.',
          style: TextStyle(
              color: t.summary.isNotEmpty ? _kText : _kMuted,
              fontSize: 16,
              height: 1.5),
        ),
        if (t.summary.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Text('Quelle: Wikipedia, CC BY-SA 4.0',
              style: TextStyle(color: _kMuted, fontSize: 14)),
        ],
        if (link)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => unawaited(_oeffnen(context, t.wikiUrl)),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: const Text('Ganzen Artikel lesen'),
              style: TextButton.styleFrom(
                foregroundColor: _kCyan,
                minimumSize: const Size(48, 48),
                textStyle:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
      ],
    );
  }
}

class _RundKnopf extends StatelessWidget {
  const _RundKnopf({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.gespiegelt = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool gespiegelt;

  @override
  Widget build(BuildContext context) {
    final glyph = Icon(icon,
        color: onPressed == null ? Colors.white38 : Colors.white, size: 18);
    return Material(
      color: const Color(0x99000000),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: gespiegelt ? Transform.flip(flipX: true, child: glyph) : glyph,
      ),
    );
  }
}

class _SteckbriefSkelett extends StatelessWidget {
  const _SteckbriefSkelett();

  @override
  Widget build(BuildContext context) {
    Widget balken(double faktor) => FractionallySizedBox(
          widthFactor: faktor,
          alignment: Alignment.centerLeft,
          child: Container(
            height: 14,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: WBBoxDecoration(
              world: WBWorld.ursprung,
              color: _kPlatz,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        );
    return Semantics(
      label: 'Steckbrief wird geladen',
      excludeSemantics: true,
      child: Column(
        children: [
          for (var k = 0; k < 3; k++)
            _kasten(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [balken(0.4), balken(1), balken(0.9), balken(0.6)],
              ),
            ),
        ],
      ),
    );
  }
}

// ── Gefährdung ──────────────────────────────────────────────────────────────

const List<String> _kStufen = ['LC', 'NT', 'VU', 'EN', 'CR', 'EW', 'EX'];

Color _stufenFarbe(String s) {
  switch (s) {
    case 'LC':
      return const Color(0xFF5FA372);
    case 'NT':
      return const Color(0xFF9DB45C);
    case 'VU':
      return const Color(0xFFD5B04C);
    case 'EN':
      return const Color(0xFFD38A48);
    case 'CR':
      return const Color(0xFFC9584C);
    case 'EW':
      return const Color(0xFF946090);
    case 'EX':
      return const Color(0xFF7A7470);
    default:
      return const Color(0xFF8C9298);
  }
}

String _stufenText(String s) {
  switch (s) {
    case 'LC':
      return 'nicht gefährdet';
    case 'NT':
      return 'potenziell gefährdet';
    case 'VU':
      return 'gefährdet';
    case 'EN':
      return 'stark gefährdet';
    case 'CR':
      return 'vom Aussterben bedroht';
    case 'EW':
      return 'in der Natur ausgestorben';
    case 'EX':
      return 'ausgestorben';
    case 'DD':
      return 'unzureichende Datenlage';
    default:
      return '';
  }
}

class _Gefaehrdungsband extends StatelessWidget {
  const _Gefaehrdungsband(this.g);
  final ArtGefaehrdung? g;

  @override
  Widget build(BuildContext context) {
    final status = g?.status ?? '';
    final label =
        (g?.label.isNotEmpty ?? false) ? g!.label : _stufenText(status);
    final behoerde = g?.authority ?? '';
    final quelle = behoerde.isNotEmpty ? 'Einstufung: $behoerde' : '';

    if (status.isEmpty || (!_kStufen.contains(status) && status != 'DD')) {
      return const Text(
          'Für diese Art liegt keine Einstufung der Roten Liste vor.',
          style: TextStyle(color: _kMuted, fontSize: 15, height: 1.4));
    }

    if (status == 'DD') {
      return Semantics(
        label: 'Rote Liste: unzureichende Datenlage',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stufenZeile(_stufenFarbe('DD'), 'Unzureichende Datenlage (DD)'),
            const SizedBox(height: 6),
            const Text(
                'Über diese Art weiß man noch zu wenig, um sie einzustufen.',
                style: TextStyle(color: _kMuted, fontSize: 14, height: 1.4)),
            if (quelle.isNotEmpty)
              Text(quelle,
                  style: const TextStyle(color: _kMuted, fontSize: 14)),
          ],
        ),
      );
    }

    final idx = _kStufen.indexOf(status);
    final farbe = _stufenFarbe(status);
    return Semantics(
      label: 'Rote Liste: $label${quelle.isNotEmpty ? '. $quelle' : ''}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stufenZeile(farbe, '${_gross(label)} ($status)'),
          const SizedBox(height: 12),
          SizedBox(
            height: 16,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                for (var k = 0; k < _kStufen.length; k++) ...[
                  if (k > 0) const SizedBox(width: 3),
                  Expanded(
                    child: Container(
                      height: k == idx ? 16 : 8,
                      decoration: WBBoxDecoration(
                        world: WBWorld.ursprung,
                        color: _stufenFarbe(_kStufen[k])
                            .withValues(alpha: k == idx ? 1 : 0.28),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Row(
            children: [
              Expanded(
                child: Text('nicht gefährdet',
                    style: TextStyle(color: _kMuted, fontSize: 14)),
              ),
              Expanded(
                child: Text('ausgestorben',
                    textAlign: TextAlign.right,
                    style: TextStyle(color: _kMuted, fontSize: 14)),
              ),
            ],
          ),
          if (quelle.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(quelle, style: const TextStyle(color: _kMuted, fontSize: 14)),
          ],
        ],
      ),
    );
  }

  static String _gross(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  static Widget _stufenZeile(Color farbe, String text) => Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(color: farbe, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: _kText, fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ],
      );
}

// ── Stammbaum ───────────────────────────────────────────────────────────────

class _Stammbaum extends StatelessWidget {
  const _Stammbaum(this.kette);
  final List<ArtVorfahr> kette;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < kette.length; i++)
          _glied(kette[i], erstes: i == 0, letztes: i == kette.length - 1),
      ],
    );
  }

  Widget _glied(ArtVorfahr v, {required bool erstes, required bool letztes}) {
    final titel = v.name.isNotEmpty ? v.name : v.sciName;
    final latein = (v.name.isNotEmpty && v.sciName != v.name) ? v.sciName : '';
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                    width: 2,
                    height: 6,
                    color: erstes ? Colors.transparent : _kLinie),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: letztes ? _kCyan : _kSurface,
                    border: Border.all(color: _kCyan, width: 2),
                  ),
                ),
                Expanded(
                  child: Container(
                      width: 2, color: letztes ? Colors.transparent : _kLinie),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: letztes ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (v.rank.isNotEmpty)
                    Text(v.rank,
                        style: const TextStyle(color: _kMuted, fontSize: 14)),
                  Text(titel,
                      style: TextStyle(
                          color: letztes ? _kCyan : _kText,
                          fontSize: 16,
                          fontWeight:
                              letztes ? FontWeight.w700 : FontWeight.w600)),
                  if (latein.isNotEmpty)
                    Text(latein,
                        style: const TextStyle(
                            color: _kMuted,
                            fontSize: 14,
                            fontStyle: FontStyle.italic)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
