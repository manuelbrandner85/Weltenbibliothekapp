// Versunkene Orte: every place with a map whose coast moves through the
// millennia.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/versunkene_welten.dart';
import '../../../data/ursprung/vergessen/fund.dart';
import '../../../data/ursprung/vergessen/kuesten.dart';
import '../../../data/ursprung/vergessen/versunkene_orte.dart';
import '../../../widgets/cinematic/wb_remote_asset.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import 'fund_screen.dart';
import 'fund_teile.dart';

class VersunkeneOrteScreen extends StatelessWidget {
  const VersunkeneOrteScreen({super.key});

  static Widget seite(Fund f) => FundScreen(f, oben: [
        if (kuestenKarten[f.id] case final k?) ...[
          KuestenRegler(k, ort: f.titel),
          const SizedBox(height: 18),
        ],
      ]);

  @override
  Widget build(BuildContext context) => FundListeScreen(
        titel: 'Versunkene Orte',
        einleitung: 'Vor 20.000 Jahren stand das Meer rund 130 Meter tiefer. '
            'Schieb die Zeit vor und sieh, welches Land verschwand.',
        funde: versunkeneOrte,
        seite: seite,
        fuss: [
          WBLinkRow(
            accent: fundAkzent(context),
            link: WBTodayLink(
              icon: Icons.waves,
              label: 'Atlantis, Mu und Lemuria',
              sub: 'Die Akten über Länder, die niemand gefunden hat',
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) => const AktenBereichScreen(
                        world: WBWorld.ursprung,
                        bereich: versunkeneWeltenBereich)),
              ),
            ),
          ),
        ],
      );
}

class KuestenRegler extends StatefulWidget {
  const KuestenRegler(this.karte, {super.key, required this.ort, this.start});
  final KuestenKarte karte;
  final String ort;
  final int? start;

  @override
  State<KuestenRegler> createState() => _KuestenReglerState();
}

class _KuestenReglerState extends State<KuestenRegler> {
  late int _i = widget.start ?? widget.karte.start;
  bool _geladen = false;

  String _url(int i) => '${WBRemoteAsset.pagesBase}/${widget.karte.pfad(i)}';

  static String _zahl(int n) => n < 10000
      ? '$n'
      : '${n ~/ 1000}.${(n % 1000).toString().padLeft(3, '0')}';

  static String _zeit(KuestenStand s) =>
      s.vorJahren == 0 ? 'Heute' : 'Vor ${_zahl(s.vorJahren)} Jahren';

  static String _meer(KuestenStand s) => s.meter == 0
      ? 'Das Meer steht wie heute.'
      : 'Das Meer steht rund ${s.meter.abs().round()} Meter tiefer als heute.';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_geladen) return;
    _geladen = true;
    for (var i = 0; i < kuestenStaende.length; i++) {
      precacheImage(NetworkImage(_url(i)), context, onError: (_, __) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = kuestenStaende[_i];
    final k = widget.karte;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Semantics(
        image: true,
        label: 'Karte der Küste bei ${widget.ort}. ${_zeit(s)}. ${_meer(s)}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AspectRatio(
            aspectRatio: k.breite / k.hoehe,
            child: Image.network(
              _url(_i),
              fit: BoxFit.cover,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => const ColoredBox(
                color: Color(0xFF15161A),
                child: Center(
                  child: Text('Die Karte lädt nicht. Prüf das Internet.',
                      textAlign: TextAlign.center, style: fundLeise),
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Semantics(
        liveRegion: true,
        child: Text(_zeit(s),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600)),
      ),
      Text(_meer(s), style: fundText),
      Row(children: [
        IconButton(
          tooltip: 'Früher',
          onPressed: _i == 0 ? null : () => setState(() => _i--),
          icon: const Icon(Icons.remove, size: 19),
        ),
        Expanded(
          child: Slider(
            max: kuestenStaende.length - 1,
            divisions: kuestenStaende.length - 1,
            value: _i.toDouble(),
            semanticFormatterCallback: (v) => _zeit(kuestenStaende[v.round()]),
            onChanged: (v) => setState(() => _i = v.round()),
          ),
        ),
        IconButton(
          tooltip: 'Später',
          onPressed: _i == kuestenStaende.length - 1
              ? null
              : () => setState(() => _i++),
          icon: const Icon(Icons.add, size: 19),
        ),
      ]),
      const Text(
          'Die helle Linie ist die Küste von heute. Sandfarben ist Land, das '
          'heute unter Wasser liegt.',
          style: fundText),
      if (k.hinweis.isNotEmpty) ...[
        const SizedBox(height: 6),
        Text(k.hinweis, style: fundText),
      ],
      const WissenTitel('So ist die Karte gerechnet'),
      const Text(
          'Der weltweite Meeresspiegel jener Zeit, gelegt auf die Höhen und '
          'Tiefen von heute. Das ist vereinfacht: Wo sich Land hob oder '
          'senkte, wo Flüsse Schlamm brachten oder Wellen Küsten abtrugen, '
          'sah es anders aus. Tiefland, das heute hinter Deichen liegt, '
          'erscheint als Wasser.',
          style: fundText),
      for (final q in kuestenQuellen) QuelleLink(q.name, q.url),
    ]);
  }
}
