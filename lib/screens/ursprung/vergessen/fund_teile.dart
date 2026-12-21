// Parts shared by the pages on finds: picture band with credits, originals,
// the turning picture and the list of explanations.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/buecher/buch_katalog.dart';
import '../../../data/ursprung/vergessen/fund.dart';
import '../../../services/original_werk.dart';
import '../../../widgets/cinematic/wb_remote_asset.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/pages_bild.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/original/original_leser_screen.dart';
import '../../wissen/buecher/buchseite.dart';

const fundText = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const fundLeise = TextStyle(color: Colors.white60, fontSize: 14, height: 1.45);

Color fundAkzent(BuildContext context) =>
    context.wb.palette(WBWorld.ursprung).primary;

/// Row with a picture from pages_extra that opens a page.
class BildZeile extends StatelessWidget {
  const BildZeile({
    super.key,
    required this.bild,
    required this.titel,
    required this.kurz,
    required this.onTap,
    this.zeit = '',
  });

  /// Path below pages_extra/, empty for none.
  final String bild;
  final String titel;
  final String zeit;
  final String kurz;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              if (bild.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: PagesBild(bild, width: 84, height: 84),
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titel,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600)),
                      if (zeit.isNotEmpty)
                        Text(zeit,
                            style: TextStyle(
                                color: fundAkzent(context), fontSize: 14)),
                      Text(kurz,
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                              height: 1.35)),
                    ]),
              ),
              const Icon(Icons.chevron_right_rounded,
                  size: 19, color: Colors.white38),
            ]),
          ),
        ),
      );
}

/// Opens the original page by page.
class FundOriginalZeile extends StatelessWidget {
  const FundOriginalZeile(this.werk, {super.key});
  final OriginalWerk werk;

  @override
  Widget build(BuildContext context) => WBLinkRow(
        accent: fundAkzent(context),
        link: WBTodayLink(
          icon: Icons.auto_stories_outlined,
          label: werk.titel,
          sub: 'Seite für Seite im Original. ${werk.herkunft}',
          onTap: () => oeffneOriginal(context, WBWorld.ursprung, werk),
        ),
      );
}

/// Opens a complete book from the library of the app.
class FundBuchZeile extends StatelessWidget {
  const FundBuchZeile(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) {
    final buch = buchMitId(id);
    if (buch == null) return const SizedBox.shrink();
    return WBLinkRow(
      accent: fundAkzent(context),
      link: WBTodayLink(
        icon: Icons.menu_book_rounded,
        label: buch.titel,
        sub: 'Das ganze Buch auf Deutsch lesen',
        onTap: () => Navigator.push<void>(
            context, MaterialPageRoute(builder: (_) => BuchAnsicht(buch))),
      ),
    );
  }
}

/// Pictures to swipe through, each with its text and credit. A tap shows the
/// picture large.
class FundBilderBand extends StatefulWidget {
  const FundBilderBand(this.bilder, {super.key});
  final List<FundBild> bilder;

  @override
  State<FundBilderBand> createState() => _FundBilderBandState();
}

class _FundBilderBandState extends State<FundBilderBand> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final b = widget.bilder[_i];
    final viele = widget.bilder.length > 1;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: ColoredBox(
          color: const Color(0xFF15161A),
          child: SizedBox(
            height: 300,
            child: PageView.builder(
              itemCount: widget.bilder.length,
              onPageChanged: (i) => setState(() => _i = i),
              itemBuilder: (context, i) {
                final bild = widget.bilder[i];
                return Semantics(
                  image: true,
                  button: true,
                  label: '${bild.text} Antippen zeigt das Bild groß.',
                  child: GestureDetector(
                    onTap: () => zeigeBildGross(context, bild.pfad, bild.text),
                    child: PagesBild(bild.pfad, fit: BoxFit.contain),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      if (viele)
        Text('Bild ${_i + 1} von ${widget.bilder.length}, wischen für weitere',
            style: fundLeise),
      Text(b.text, style: fundText),
      QuelleLink('Bild: ${b.urheber}', b.url, lizenz: b.lizenz),
    ]);
  }
}

/// Picture on its own, to zoom.
void zeigeBildGross(BuildContext context, String pfad, String text) =>
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(backgroundColor: Colors.black),
          body: Semantics(
            image: true,
            label: text,
            child: InteractiveViewer(
              maxScale: 6,
              child:
                  SizedBox.expand(child: PagesBild(pfad, fit: BoxFit.contain)),
            ),
          ),
        ),
      ),
    );

/// Frames of a published animation, moved by hand.
class FundDrehBild extends StatefulWidget {
  const FundDrehBild(this.drehung, {super.key});
  final FundDrehung drehung;

  @override
  State<FundDrehBild> createState() => _FundDrehBildState();
}

class _FundDrehBildState extends State<FundDrehBild> {
  double _ort = 0;
  bool _geladen = false;

  int get _i => _ort.floor() % widget.drehung.bilder;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_geladen) return;
    _geladen = true;
    // All frames ready, so turning does not flicker.
    for (var i = 0; i < widget.drehung.bilder; i++) {
      precacheImage(
          NetworkImage('${WBRemoteAsset.pagesBase}/${widget.drehung.pfad(i)}'),
          context,
          onError: (_, __) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.drehung;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Semantics(
        image: true,
        label: d.text,
        child: LayoutBuilder(
          builder: (context, c) => GestureDetector(
            onHorizontalDragUpdate: (e) => setState(() =>
                _ort = (_ort + e.delta.dx / c.maxWidth * d.bilder) % d.bilder),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                aspectRatio: d.breite / d.hoehe,
                child: Image.network(
                  '${WBRemoteAsset.pagesBase}/${d.pfad(_i)}',
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                  errorBuilder: (_, __, ___) =>
                      const ColoredBox(color: Color(0xFF15161A)),
                ),
              ),
            ),
          ),
        ),
      ),
      Slider(
        max: d.bilder - 1,
        value: _i.toDouble(),
        divisions: d.bilder - 1,
        semanticFormatterCallback: (v) =>
            'Bild ${v.round() + 1} von ${d.bilder}',
        onChanged: (v) => setState(() => _ort = v),
      ),
      Text(d.text, style: fundText),
      QuelleLink('Animation: ${d.urheber}', d.url, lizenz: d.lizenz),
    ]);
  }
}

/// One explanation with what speaks for and against it.
class FundDeutungBlock extends StatelessWidget {
  const FundDeutungBlock(this.d, {super.key});
  final FundDeutung d;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(d.titel,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600)),
          Text('Quellenlage: ${d.stand}',
              style: TextStyle(color: fundAkzent(context), fontSize: 14)),
          const SizedBox(height: 4),
          Text('Dafür: ${d.dafuer}', style: fundText),
          const SizedBox(height: 4),
          Text('Die andere Seite: ${d.dagegen}', style: fundText),
        ]),
      );
}
