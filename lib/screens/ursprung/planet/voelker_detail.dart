// Völker der Erde – Detailseite eines Volkes.
//
// I2 Live-Daten mit Herkunft: Glottolog (Klassifikation, Gefährdung,
//    Makroregion) und deutscher Wikipedia-Kurztext über den Worker
//    (/api/planet/language). Ohne Netz bleibt der kuratierte Grundstock.
// I3 Gruß, belegte Wörter mit Aussprachehilfe, Weltbild und Naturwissen.

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../config/api_config.dart';
import '../../../data/erklaert/erklaert_modell.dart' show Verweis;
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/wb/wb_kit.dart';
import '../../../widgets/wb/wb_wiki_picture.dart';
import '../../shared/erklaert/verweis_zeile.dart';
import 'voelker_daten.dart';
import 'voelker_stimmen.dart';

const Color _kCyan = Color(0xFF00E9BB);
const Color _kSurface = Color(0xFF0E0A08);
const Color _kBg = Color(0xFF090705);
const Color _kText = Color(0xFFF3EFEA);
const Color _kMuted = Color(0xC2FFFFFF);
const Color _kLinie = Color(0x4D00E9BB);

/// Ruhige Farbe je Gefährdungsstufe (auch für Liste und Karte).
Color volkGefaehrdungFarbe(VolkGefaehrdung g) {
  switch (g) {
    case VolkGefaehrdung.nichtBedroht:
      return const Color(0xFF00E9BB);
    case VolkGefaehrdung.bedroht:
      return const Color(0xFFD8C36A);
    case VolkGefaehrdung.starkBedroht:
      return const Color(0xFFE0A45A);
    case VolkGefaehrdung.moribund:
      return const Color(0xFFE0855A);
    case VolkGefaehrdung.fastErloschen:
      return const Color(0xFFD96A5A);
    case VolkGefaehrdung.erloschen:
      return const Color(0xFFB0A49A);
  }
}

/// Öffnet nur echte Web-Links; meldet, wenn es nicht klappt.
Future<void> volkLinkOeffnen(BuildContext context, String url) async {
  if (!volkIstWebLink(url)) return;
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

/// Detailseite eines indigenen Volkes.
class VolkDetailScreen extends StatefulWidget {
  const VolkDetailScreen({super.key, required this.volk});

  final Volk volk;

  @override
  State<VolkDetailScreen> createState() => _VolkDetailScreenState();
}

class _VolkDetailScreenState extends State<VolkDetailScreen> {
  bool _laedt = false;
  String? _fehler;
  SprachLive? _live;

  bool get _hatLive => istGlottocode(widget.volk.glottocode);

  @override
  void initState() {
    super.initState();
    if (_hatLive) _laden();
  }

  Future<void> _laden() async {
    if (!_hatLive || _laedt) return;
    setState(() {
      _laedt = true;
      _fehler = null;
    });
    try {
      final v = widget.volk;
      final uri = Uri.parse('${ApiConfig.workerUrl}/api/planet/language')
          .replace(queryParameters: {
        'glottocode': v.glottocode,
        if (v.wikiTitel.isNotEmpty) 'wiki': v.wikiTitel,
      });
      final resp = await http.get(uri).timeout(const Duration(seconds: 25));
      if (resp.statusCode != 200) throw Exception('HTTP ${resp.statusCode}');
      final data = jsonDecode(utf8.decode(resp.bodyBytes));
      if (data is! Map) throw const FormatException('Unerwartete Antwort');
      final live = SprachLive.fromJson(Map<String, dynamic>.from(data));
      if (!mounted) return;
      setState(() {
        if (live.leer) {
          _live = null;
          _fehler = live.error.isNotEmpty
              ? live.error
              : 'Keine Live-Daten erhalten. Die kuratierten Angaben bleiben '
                  'sichtbar.';
        } else {
          _live = live;
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() => _fehler = 'Live-Daten gerade nicht erreichbar. Die '
            'kuratierten Angaben oben bleiben gültig.');
      }
    } finally {
      if (mounted) setState(() => _laedt = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.volk;
    return WBScaffold(
      world: WBWorld.ursprung,
      backgroundColor: _kBg,
      appBar: WBGlassAppBar(
        world: WBWorld.ursprung,
        titleWidget: Row(children: [
          const Icon(Icons.translate_rounded, color: _kCyan, size: 22),
          const SizedBox(width: 8),
          Flexible(
            child: Text(v.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ]),
        actions: [
          if (_hatLive)
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: _kCyan),
              tooltip: 'Live-Daten neu laden',
              onPressed: _laedt ? null : _laden,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _kopf(v),
          WbWikiPicture(article: v.wikiTitel, picture: v.bild),
          const SizedBox(height: 12),
          _steckbrief(v),
          if (v.gruss != null || v.woerter.isNotEmpty) _woerter(v),
          _textAbschnitt(Icons.auto_stories_rounded,
              'Weltbild und Überlieferung', v.weltbild),
          _textAbschnitt(
              Icons.eco_rounded, 'Naturwissen und Besonderes', v.naturwissen),
          ..._stimmen(v),
          VerweisListe([
            ...?volkWege[v.id],
            const Verweis(
                'Was wirklich überliefert ist', 'erklaert', 'voelkerwissen'),
            const Verweis('Weisheit der Urvölker, acht Lektionen', 'lehre',
                'weisheit_urvoelker'),
          ], titel: 'Weiter in der App'),
          _liveAbschnitt(v),
          _herkunft(v),
        ],
      ),
    );
  }

  // ── Bausteine ──────────────────────────────────────────────────────────

  Widget _kasten({required Widget child}) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: WBBoxDecoration(
          world: WBWorld.ursprung,
          color: _kSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kLinie),
        ),
        child: child,
      );

  Widget _titel(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Semantics(
          header: true,
          child: Row(children: [
            Icon(icon, color: _kCyan, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text,
                  style: const TextStyle(
                      color: _kText,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
            ),
          ]),
        ),
      );

  Widget _marke(String text, Color farbe) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: WBBoxDecoration(
          color: farbe.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: farbe.withValues(alpha: 0.45)),
        ),
        child: Text(text,
            style: TextStyle(
                color: farbe, fontSize: 14, fontWeight: FontWeight.w600)),
      );

  Widget _zeile(String label, String wert) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Semantics(
          label: '$label: $wert',
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: _kMuted, fontSize: 14)),
              const SizedBox(height: 2),
              Text(wert,
                  style: const TextStyle(
                      color: _kText, fontSize: 15, height: 1.4)),
            ],
          ),
        ),
      );

  Widget _kopf(Volk v) {
    final farbe = volkGefaehrdungFarbe(v.gefaehrdung);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(v.name,
                style: const TextStyle(
                    color: _kText,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    height: 1.2)),
          ),
          const SizedBox(height: 4),
          Text('Eigenbezeichnung: ${v.eigenbezeichnung}',
              style:
                  const TextStyle(color: _kMuted, fontSize: 15, height: 1.4)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _marke(v.kontinent.label, _kCyan),
            Semantics(
              label: 'Gefährdung der Sprache: ${v.gefaehrdung.label}',
              excludeSemantics: true,
              child: _marke(v.gefaehrdung.label, farbe),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _steckbrief(Volk v) {
    return _kasten(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titel(Icons.info_outline_rounded, 'Steckbrief'),
          _zeile('Region', v.region),
          _zeile('Länder', v.laender),
          _zeile('Hauptsprache', v.sprache),
          _zeile('Sprachfamilie', v.sprachfamilie),
          _zeile('Sprecher (ungefähr, Jahr der Angabe)', v.sprecher),
          _zeile('Gefährdung (Glottolog, Stufe „${v.gefaehrdung.aes}“)',
              '${v.gefaehrdung.label} – ${v.gefaehrdung.erklaerung}'),
          _zeile('Lebensweise', v.lebensweise),
          _zeile('Schwerpunkt der Sprache',
              '${v.lat.toStringAsFixed(2)}°, ${v.lon.toStringAsFixed(2)}°'),
          if (v.glottocode.isNotEmpty) _zeile('Glottocode', v.glottocode),
        ],
      ),
    );
  }

  Widget _wortKarte(VolkWort w, {bool gruss = false}) {
    return Semantics(
      label:
          '${w.wort}, bedeutet ${w.bedeutung}, gesprochen etwa ${w.aussprache}',
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: WBBoxDecoration(
          color: _kCyan.withValues(alpha: gruss ? 0.10 : 0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _kCyan.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(w.wort,
                style: const TextStyle(
                    color: _kCyan, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(w.bedeutung,
                style: const TextStyle(color: _kText, fontSize: 15)),
            const SizedBox(height: 2),
            Text('Aussprache etwa: ${w.aussprache}',
                style: const TextStyle(
                    color: _kMuted, fontSize: 14, fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }

  Widget _woerter(Volk v) {
    return _kasten(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titel(Icons.record_voice_over_rounded, 'Gruß und Wörter'),
          if (v.gruss != null) ...[
            const Text('Gruß', style: TextStyle(color: _kMuted, fontSize: 14)),
            const SizedBox(height: 6),
            _wortKarte(v.gruss!, gruss: true),
            const SizedBox(height: 4),
          ],
          if (v.woerter.isNotEmpty) ...[
            const Text('Wörter',
                style: TextStyle(color: _kMuted, fontSize: 14)),
            const SizedBox(height: 6),
            ...v.woerter.map(_wortKarte),
          ],
          if (v.wortHinweis.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(v.wortHinweis,
                  style: const TextStyle(
                      color: _kMuted, fontSize: 14, height: 1.4)),
            ),
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
                'Nur Wörter, die in Wörterbüchern belegt sind. Die '
                'Aussprache ist eine grobe Hilfe für deutschsprachige Leser.',
                style: TextStyle(color: _kMuted, fontSize: 14, height: 1.4)),
          ),
        ],
      ),
    );
  }

  List<Widget> _stimmen(Volk v) {
    final mehr = volkMehr[v.id];
    if (mehr == null) {
      return [
        _textAbschnitt(Icons.forum_outlined, 'Was sie erzählen',
            volkOhneStimme[v.id] ?? _ohneStimme),
      ];
    }
    final fehlt = [
      if (mehr.erzaehlung == null) 'keine Erzählung',
      if (mehr.spruch == null) 'kein Sprichwort',
      if (mehr.heilwissen == null) 'kein Heilwissen',
    ];
    return [
      if (mehr.erzaehlung case final s?)
        _stimme(Icons.local_fire_department_outlined, 'Eine Erzählung', s),
      if (mehr.spruch case final s?)
        _stimme(Icons.format_quote_rounded, 'Worte und ihre Herkunft', s),
      if (mehr.heilwissen case final s?)
        _stimme(Icons.spa_outlined, 'Pflanzen und Heilwissen', s,
            fuss: 'Das ist Überlieferung und kein Rat zur Behandlung. Frag '
                'bei Beschwerden eine Ärztin oder einen Arzt.'),
      if (fehlt.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
              'Noch nicht dabei: ${fehlt.join(' und ')} mit sicherer Quelle.',
              style:
                  const TextStyle(color: _kMuted, fontSize: 14, height: 1.4)),
        ),
    ];
  }

  static const _ohneStimme =
      'Wir haben noch nichts gefunden, bei dem klar ist, wer es erzählt hat.';

  Widget _stimme(IconData icon, String ueber, VolkStimme s, {String? fuss}) =>
      _kasten(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _titel(icon, ueber),
            Text(s.titel,
                style: const TextStyle(
                    color: _kCyan, fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(s.text,
                style:
                    const TextStyle(color: _kText, fontSize: 15, height: 1.55)),
            if (fuss != null) ...[
              const SizedBox(height: 8),
              Text(fuss,
                  style: const TextStyle(
                      color: _kMuted, fontSize: 14, height: 1.4)),
            ],
            const SizedBox(height: 10),
            _linkKnopf('Quelle: ${s.quelle}', s.url),
          ],
        ),
      );

  Widget _textAbschnitt(IconData icon, String titel, String text) {
    return _kasten(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titel(icon, titel),
          Text(text,
              style:
                  const TextStyle(color: _kText, fontSize: 15, height: 1.55)),
        ],
      ),
    );
  }

  Widget _linkKnopf(String text, String url) {
    return OutlinedButton.icon(
      onPressed: () => volkLinkOeffnen(context, url),
      icon: const Icon(Icons.open_in_new_rounded, size: 18, color: _kCyan),
      label: Text(text,
          style: const TextStyle(
              color: _kCyan, fontSize: 14, fontWeight: FontWeight.w600)),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: _kLinie),
        minimumSize: const Size(48, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _liveAbschnitt(Volk v) {
    final kinder = <Widget>[
      _titel(Icons.account_tree_rounded, 'Live: Glottolog und Wikipedia'),
    ];
    if (!_hatLive) {
      kinder.add(const Text(
          'Für diese Sprache gibt es keinen gesicherten Glottolog-Eintrag; '
          'ein Live-Abruf entfällt.',
          style: TextStyle(color: _kMuted, fontSize: 14, height: 1.4)));
    } else if (_laedt) {
      kinder.add(const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: WBLoading(
            label: 'Lade Glottolog und Wikipedia …',
            world: WBWorld.ursprung,
            size: 40,
          ),
        ),
      ));
    } else if (_live == null) {
      kinder.addAll([
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.cloud_off_rounded, color: _kMuted, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                  _fehler ??
                      'Noch keine Live-Daten. Die kuratierten Angaben oben '
                          'bleiben gültig.',
                  style: const TextStyle(
                      color: _kMuted, fontSize: 14, height: 1.4)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _laden,
            icon: const Icon(Icons.refresh_rounded, color: _kCyan, size: 18),
            label: const Text('Erneut versuchen',
                style: TextStyle(color: _kCyan, fontSize: 14)),
          ),
        ),
      ]);
    } else {
      kinder.addAll(_liveInhalt(_live!));
    }
    return _kasten(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: kinder,
      ),
    );
  }

  List<Widget> _liveInhalt(SprachLive l) {
    final kette = l.classification;
    return [
      if (kette.isNotEmpty) ...[
        const Text('Klassifikation (von der Familie bis zur Sprache)',
            style: TextStyle(color: _kMuted, fontSize: 14)),
        const SizedBox(height: 8),
        Semantics(
          label: 'Klassifikation: ${[...kette, l.name].join(', dann ')}',
          excludeSemantics: true,
          child: Wrap(
            spacing: 4,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (var i = 0; i < kette.length; i++) ...[
                _marke(kette[i], i == 0 ? _kCyan : _kText),
                const Icon(Icons.chevron_right_rounded,
                    color: _kMuted, size: 18),
              ],
              if (l.name.isNotEmpty) _marke(l.name, _kCyan),
            ],
          ),
        ),
        const SizedBox(height: 14),
      ],
      if (l.name.isNotEmpty) _zeile('Sprache bei Glottolog', l.name),
      if (l.family.isNotEmpty) _zeile('Sprachfamilie', l.family),
      if (l.endangerment.isNotEmpty) _zeile('Gefährdung', l.endangerment),
      if (l.macroarea.isNotEmpty) _zeile('Makroregion', l.macroarea),
      if (l.lat != null && l.lon != null)
        _zeile('Koordinate bei Glottolog',
            '${l.lat!.toStringAsFixed(2)}°, ${l.lon!.toStringAsFixed(2)}°'),
      if (l.summary.isNotEmpty) ...[
        const SizedBox(height: 4),
        const Text('Wikipedia (deutsch)',
            style: TextStyle(color: _kMuted, fontSize: 14)),
        const SizedBox(height: 4),
        Text(l.summary,
            style: const TextStyle(color: _kText, fontSize: 15, height: 1.55)),
        const SizedBox(height: 10),
      ],
      Text(
          'Quelle: ${l.source.isNotEmpty ? l.source : 'Glottolog · Wikipedia'}'
          ' (live über den Weltenbibliothek-Server)',
          style: const TextStyle(color: _kMuted, fontSize: 14, height: 1.4)),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: [
        if (volkIstWebLink(l.glottologUrl))
          _linkKnopf('Glottolog', l.glottologUrl),
        if (volkIstWebLink(l.wikiUrl)) _linkKnopf('Wikipedia', l.wikiUrl),
        if (volkIstWebLink(l.sourceUrl) &&
            l.sourceUrl != l.glottologUrl &&
            l.sourceUrl != l.wikiUrl)
          _linkKnopf('Quelle', l.sourceUrl),
      ]),
    ];
  }

  Widget _herkunft(Volk v) {
    return _kasten(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titel(Icons.public_rounded, 'Herkunft der Angaben'),
          Text(v.quellen,
              style:
                  const TextStyle(color: _kText, fontSize: 14, height: 1.45)),
          const SizedBox(height: 6),
          const Text(
              'Sprecherzahlen sind Schätzungen aus Volkszählungen und '
              'Sprachdatenbanken; Angaben verschiedener Quellen weichen oft '
              'voneinander ab.',
              style: TextStyle(color: _kMuted, fontSize: 14, height: 1.4)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (v.glottologUrl.isNotEmpty)
              _linkKnopf('Glottolog', v.glottologUrl),
            if (v.wikiUrl.isNotEmpty) _linkKnopf('Wikipedia', v.wikiUrl),
          ]),
        ],
      ),
    );
  }
}
