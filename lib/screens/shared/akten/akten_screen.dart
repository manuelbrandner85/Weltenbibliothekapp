// Dossiers of one world: areas, subjects, one subject with both sides,
// timeline, pictures and documents to enlarge.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_modell.dart';
import '../../../services/eine_ebene_tiefer.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_remote_asset.dart';
import '../../../widgets/merk_knopf.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_photo_tile.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/themen_videos.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../wissen/eine_ebene_tiefer_screen.dart';

const _gold = Color(0xFFEBBE3A);
const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const _sub = TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);

void _geh(BuildContext context, Widget screen) =>
    Navigator.push<void>(context, MaterialPageRoute(builder: (_) => screen));

/// All areas of one world.
class AktenUebersichtScreen extends StatelessWidget {
  const AktenUebersichtScreen({
    super.key,
    required this.world,
    required this.title,
    required this.bereiche,
  });

  final WBWorld world;
  final String title;
  final List<AktenBereich> bereiche;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: world,
        title: title,
        children: [
          for (final b in bereiche)
            WBPhotoRow(
              photo: b.foto,
              icon: Icons.article_outlined,
              label: b.titel,
              sub: b.kurz,
              onTap: () =>
                  _geh(context, AktenBereichScreen(world: world, bereich: b)),
            ),
          if (_mitWende.isNotEmpty)
            _Sammlung(
                Icons.compare_arrows_rounded,
                'Erst geleugnet, dann bestätigt',
                '${_mitWende.length} Fälle, die am Ende zugegeben wurden',
                () => _geh(context, AktenWendenScreen(world, _mitWende))),
          if (_mitZeugen.isNotEmpty)
            _Sammlung(
                Icons.record_voice_over_rounded,
                'Zeugen und Aussteiger',
                'Menschen, die dabei waren, im Wortlaut',
                () => _geh(context, AktenZeugenScreen(world, _mitZeugen))),
        ],
      );

  List<AktenThema> get _themen => [for (final b in bereiche) ...b.themen];
  List<AktenThema> get _mitWende => [
        for (final t in _themen)
          if (t.wende != null) t
      ];
  List<AktenThema> get _mitZeugen => [
        for (final t in _themen)
          if (t.zeugen.isNotEmpty) t
      ];
}

/// A list across all files of the world.
class _Sammlung extends StatelessWidget {
  const _Sammlung(this.icon, this.titel, this.satz, this.onTap);
  final IconData icon;
  final String titel;
  final String satz;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(children: [
              Icon(icon, color: _gold, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titel,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 3),
                      Text(satz, style: _sub),
                    ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ]),
          ),
        ),
      );
}

class AktenBereichScreen extends StatelessWidget {
  const AktenBereichScreen(
      {super.key, required this.world, required this.bereich});
  final WBWorld world;
  final AktenBereich bereich;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: world,
        title: bereich.titel,
        children: [
          Text(bereich.einleitung, style: _text),
          const SizedBox(height: 10),
          for (final t in bereich.themen) AktenThemaZeile(world, t),
          if (bereich.hinweis.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(bereich.hinweis, style: _sub),
          ],
        ],
      );
}

/// Row of a list: picture, title and one sentence.
class AktenThemaZeile extends StatelessWidget {
  const AktenThemaZeile(this.world, this.thema, {super.key});
  final WBWorld world;
  final AktenThema thema;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: () =>
              _geh(context, AktenThemaScreen(world: world, thema: thema)),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0x1FFFFFFF))),
            ),
            child: Row(children: [
              if (thema.titelbild != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: _Bild(thema.titelbild!, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(thema.titel,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Text('${thema.zeit} · ${thema.kurz}', style: _sub),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ]),
          ),
        ),
      );
}

class AktenThemaScreen extends StatelessWidget {
  const AktenThemaScreen({super.key, required this.world, required this.thema});
  final WBWorld world;
  final AktenThema thema;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: world,
        title: thema.titel,
        children: [
          Text('${thema.zeit} · ${thema.kurz}', style: _sub),
          MerkKnopf(quelle: 'akte', id: thema.id),
          ErfolgZaehler(erfolge: const ['akten_10'], was: thema.id),
          const SizedBox(height: 6),
          if (thema.titelbild != null) AktenBildKarte(world, thema.titelbild!),
          _Seite(world, thema.erzaehltTitel, thema.erzaehlt),
          const SizedBox(height: 12),
          _Seite(world, thema.unterlagenTitel, thema.unterlagen),
          if (thema.wende != null) ...[
            const WissenTitel('Erst geleugnet, dann bestätigt'),
            AktenWendeBlock(thema.wende!),
          ],
          ThemenVideos(code: 'akte:${thema.id}'),
          if (thema.stationen.isNotEmpty) ...[
            const WissenTitel('Der Reihe nach'),
            for (var i = 0; i < thema.stationen.length; i++)
              _Station(thema.stationen[i],
                  last: i == thema.stationen.length - 1),
          ],
          for (final a in thema.abschnitte) ...[
            WissenTitel(a.titel),
            Text(a.text, style: _text),
            if (a.bilder.isNotEmpty) const SizedBox(height: 14),
            for (final b in a.bilder) AktenBildKarte(world, b),
            for (final q in a.quellen) QuelleLink(q.name, q.url),
          ],
          if (thema.zeugen.isNotEmpty) ...[
            const WissenTitel('Zeugen und Aussteiger'),
            for (final z in thema.zeugen) AktenZeugeBlock(world, z),
          ],
          if (thema.geld.isNotEmpty) ...[
            const WissenTitel('Die Spur des Geldes'),
            Text(thema.geld, style: _text),
          ],
          if (thema.offen.isNotEmpty) ...[
            const WissenTitel('Offene Fragen'),
            for (final f in thema.offen)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(Icons.help_outline_rounded,
                            color: _gold, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(f, style: _text)),
                    ]),
              ),
          ],
          if (thema.frage.isNotEmpty) ...[
            const WissenTitel('Eine Frage an dich'),
            Text(thema.frage, style: _text),
          ],
          if (thema.quellen.isNotEmpty) ...[
            const WissenTitel('Selbst nachlesen'),
            for (final q in thema.quellen) QuelleLink(q.name, q.url),
          ],
          EbeneTieferKnopf(world: world, thema: tieferFuerAkte(thema)),
        ],
      );
}

/// What was denied and what came out, one below the other.
class AktenWendeBlock extends StatelessWidget {
  const AktenWendeBlock(this.wende, {super.key});
  final AktenWende wende;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Station(
            AktenStation('${wende.geleugnetWann} · geleugnet', wende.geleugnet),
            last: false),
        _Station(
            AktenStation(
                '${wende.bestaetigtWann} · bestätigt', wende.bestaetigt),
            last: true),
        QuelleLink(wende.quelle.name, wende.quelle.url),
      ]);
}

/// Words of a witness, with a switch to the original language.
class AktenZeugeBlock extends StatefulWidget {
  const AktenZeugeBlock(this.world, this.zeuge, {super.key});
  final WBWorld world;
  final AktenZeuge zeuge;

  @override
  State<AktenZeugeBlock> createState() => _AktenZeugeBlockState();
}

class _AktenZeugeBlockState extends State<AktenZeugeBlock> {
  bool _original = false;

  @override
  Widget build(BuildContext context) {
    final z = widget.zeuge;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: WBPanel(
        world: widget.world,
        child: SizedBox(
          width: double.infinity,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(z.name,
                style: const TextStyle(
                    color: _gold, fontSize: 16, fontWeight: FontWeight.w600)),
            Text(z.wann.isEmpty ? z.rolle : '${z.rolle} · ${z.wann}',
                style: _sub),
            const SizedBox(height: 8),
            Text('„${_original ? z.original : z.text}“', style: _text),
            if (z.original.isNotEmpty)
              TextButton(
                style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48), padding: EdgeInsets.zero),
                onPressed: () => setState(() => _original = !_original),
                child: Text(_original ? 'Auf Deutsch' : 'Im Original lesen'),
              ),
            QuelleLink(z.quelle.name, z.quelle.url),
            if (z.aufnahme.startsWith('https://'))
              QuelleLink('Aufnahme anhören oder ansehen', z.aufnahme),
          ]),
        ),
      ),
    );
  }
}

/// Every case of all worlds that was denied first and admitted later.
class AktenWendenScreen extends StatelessWidget {
  const AktenWendenScreen(this.world, this.themen, {super.key});
  final WBWorld world;
  final List<AktenThema> themen;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: world,
        title: 'Erst geleugnet, dann bestätigt',
        children: [
          const Text(
              'Hier steht, was Regierungen, Behörden und Firmen zuerst '
              'abgestritten und später selbst zugegeben haben.',
              style: _text),
          const SizedBox(height: 10),
          for (final t in themen) ...[
            WissenTitel(t.titel),
            AktenWendeBlock(t.wende!),
            _Weiter('Zur ganzen Akte',
                () => _geh(context, AktenThemaScreen(world: world, thema: t))),
          ],
        ],
      );
}

/// All witnesses of all files.
class AktenZeugenScreen extends StatelessWidget {
  const AktenZeugenScreen(this.world, this.themen, {super.key});
  final WBWorld world;
  final List<AktenThema> themen;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: world,
        title: 'Zeugen und Aussteiger',
        children: [
          const Text(
              'Menschen, die dabei waren oder ausgestiegen sind, in ihren '
              'eigenen Worten.',
              style: _text),
          for (final t in themen) ...[
            WissenTitel(t.titel),
            for (final z in t.zeugen) AktenZeugeBlock(world, z),
            _Weiter('Zur ganzen Akte',
                () => _geh(context, AktenThemaScreen(world: world, thema: t))),
          ],
        ],
      );
}

class _Weiter extends StatelessWidget {
  const _Weiter(this.text, this.onTap);
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          style: TextButton.styleFrom(
              minimumSize: const Size(48, 48), padding: EdgeInsets.zero),
          onPressed: onTap,
          child: Text(text),
        ),
      );
}

class _Seite extends StatelessWidget {
  const _Seite(this.world, this.titel, this.text);
  final WBWorld world;
  final String titel;
  final String text;

  @override
  Widget build(BuildContext context) => WBPanel(
        world: world,
        child: SizedBox(
          width: double.infinity,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titel,
                style: const TextStyle(
                    color: _gold, fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(text, style: _text),
          ]),
        ),
      );
}

class _Station extends StatelessWidget {
  const _Station(this.station, {required this.last});
  final AktenStation station;
  final bool last;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            width: 22,
            child: Column(children: [
              const SizedBox(height: 6),
              const DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: _gold),
                child: SizedBox(width: 10, height: 10),
              ),
              if (!last)
                const Expanded(
                  child: ColoredBox(
                      color: Color(0x59EBBE3A), child: SizedBox(width: 1.5)),
                ),
            ]),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(station.wann,
                      style: const TextStyle(
                          color: _gold,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(station.text, style: _text),
                ],
              ),
            ),
          ),
        ]),
      );
}

/// Picture with its description and origin; a tap enlarges it.
class AktenBildKarte extends StatelessWidget {
  const AktenBildKarte(this.world, this.bild, {super.key});
  final WBWorld world;
  final AktenBild bild;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(
            button: true,
            label: '${bild.text} Groß ansehen',
            child: InkWell(
              onTap: () => _geh(context, _BildGross(world, bild)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: bild.breite / bild.hoehe,
                  child: _Bild(bild),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(child: Text(bild.text, style: _sub)),
          QuelleLink(bild.herkunft, bild.url),
        ]),
      );
}

class _Bild extends StatelessWidget {
  const _Bild(this.bild, {this.fit = BoxFit.contain});
  final AktenBild bild;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => Image.network(
        '${WBRemoteAsset.pagesBase}/${bild.datei}',
        fit: fit,
        excludeFromSemantics: true,
        errorBuilder: (_, __, ___) => const ColoredBox(
          color: Color(0xFF15161A),
          child: Center(
            child: Icon(Icons.image_outlined, color: Colors.white38, size: 28),
          ),
        ),
      );
}

class _BildGross extends StatelessWidget {
  const _BildGross(this.world, this.bild);
  final WBWorld world;
  final AktenBild bild;

  @override
  Widget build(BuildContext context) => WBScaffold(
        world: world,
        appBar: WBGlassAppBar(world: world, title: 'Bild'),
        body: InteractiveViewer(
          maxScale: 6,
          child: Center(child: _Bild(bild)),
        ),
      );
}
