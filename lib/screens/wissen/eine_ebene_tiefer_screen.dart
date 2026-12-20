// "Eine Ebene tiefer": one page that leads down from the overview to the
// background inside the app and to the original itself.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/wissen/artikel_beilage.dart';
import '../../services/eine_ebene_tiefer.dart';
import '../../services/original_werk.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../shared/original/original_leser_screen.dart';
import 'artikel_verweise.dart';

const _gold = Color(0xFFEBBE3A);
const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const _sub = TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);

/// The button below an article or a dossier. Shows nothing when there is
/// nothing below.
class EbeneTieferKnopf extends StatelessWidget {
  const EbeneTieferKnopf({super.key, required this.world, required this.thema});
  final WBWorld world;
  final TieferThema thema;

  @override
  Widget build(BuildContext context) {
    if (!thema.lohntSich) return const SizedBox.shrink();
    final ziel = thema.originale.isNotEmpty
        ? 'Hintergründe und das Original selbst'
        : thema.quellen.isNotEmpty
            ? 'Hintergründe und die Quellen'
            : 'Was in der App dazugehört';
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 4),
      child: Semantics(
        button: true,
        child: WBPanel(
          world: world,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (_) => EineEbeneTieferScreen(world: world, thema: thema),
            ),
          ),
          child: Row(children: [
            const Icon(Icons.arrow_downward_rounded, color: _gold, size: 19),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Eine Ebene tiefer',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(ziel, style: _sub),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class EineEbeneTieferScreen extends StatelessWidget {
  const EineEbeneTieferScreen({
    super.key,
    required this.world,
    required this.thema,
    this.service,
  });

  final WBWorld world;
  final TieferThema thema;
  final OriginalWerkService? service;

  @override
  Widget build(BuildContext context) {
    final levels = <Widget>[
      _Ebene(
        nummer: 1,
        titel: 'Überblick',
        child: Text(thema.ueberblick, style: _text),
      ),
      if (thema.hatHintergruende)
        _Ebene(
          nummer: 2,
          titel: 'Hintergründe in der App',
          child: Column(children: [
            for (final v in thema.hintergruende) _Verweis(v),
          ]),
        ),
      if (thema.hatLetzteEbene)
        _Ebene(
          nummer: thema.hatHintergruende ? 3 : 2,
          titel: thema.originale.isEmpty ? 'Die Quellen' : 'Das Original',
          last: true,
          child: thema.originale.isEmpty ? _quellen() : _originale(),
        ),
    ];
    return WBSubPage(
      world: world,
      title: 'Eine Ebene tiefer',
      children: [
        Text(thema.titel,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                height: 1.3,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 20),
        ...levels,
      ],
    );
  }

  Widget _originale() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (thema.originaleAus.isNotEmpty) ...[
            Text('Aus der Akte „${thema.originaleAus}“:', style: _sub),
            const SizedBox(height: 10),
          ],
          for (final w in thema.originale)
            OriginalKarte(world: world, werk: w, service: service),
        ],
      );

  Widget _quellen() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
              'Zu diesem Thema haben wir kein Original gefunden, das hier in '
              'der App gezeigt werden darf. Das sind die Quellen, auf denen '
              'der Text beruht.',
              style: _text),
          const SizedBox(height: 8),
          for (final q in thema.quellen) QuelleLink(q.name, q.url),
        ],
      );
}

/// One level: number and line on the left, darker the deeper it lies.
class _Ebene extends StatelessWidget {
  const _Ebene({
    required this.nummer,
    required this.titel,
    required this.child,
    this.last = false,
  });

  final int nummer;
  final String titel;
  final Widget child;
  final bool last;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            width: 30,
            child: Column(children: [
              ExcludeSemantics(
                child: Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _gold, width: 1.5),
                    color: last ? _gold : null,
                  ),
                  child: Text('$nummer',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                          color: last ? Colors.black : _gold,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                ),
              ),
              if (!last)
                const Expanded(
                  child: ColoredBox(
                      color: Color(0x80EBBE3A), child: SizedBox(width: 1.5)),
                ),
            ]),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 2, bottom: last ? 8 : 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(titel,
                        style: const TextStyle(
                            color: _gold,
                            fontSize: 17,
                            fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 10),
                  child,
                ],
              ),
            ),
          ),
        ]),
      );
}

class _Verweis extends StatelessWidget {
  const _Verweis(this.verweis);
  final ArtikelVerweis verweis;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: () => oeffneArtikelVerweis(context, verweis.ziel),
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0x1FFFFFFF))),
            ),
            child: Row(children: [
              Expanded(child: Text(verweis.titel, style: _text)),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ]),
          ),
        ),
      );
}

/// An original with its start page as picture; a tap opens the reader.
class OriginalKarte extends StatefulWidget {
  const OriginalKarte({
    super.key,
    required this.world,
    required this.werk,
    this.service,
  });

  final WBWorld world;
  final OriginalWerk werk;
  final OriginalWerkService? service;

  @override
  State<OriginalKarte> createState() => _OriginalKarteState();
}

class _OriginalKarteState extends State<OriginalKarte> {
  late final Future<String?> _bild = _seite();

  /// The card also works without the picture, so a failure only leaves it out.
  Future<String?> _seite() async {
    try {
      final service = widget.service ?? OriginalWerkService();
      final pages = await service.seiten(widget.werk);
      if (pages.isEmpty) return null;
      return pages[widget.werk.start.clamp(0, pages.length - 1)].inBreite(600);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final werk = widget.werk;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Semantics(
        button: true,
        child: WBPanel(
          world: widget.world,
          padding: EdgeInsets.zero,
          onTap: () => oeffneOriginal(context, widget.world, werk),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: FutureBuilder<String?>(
                future: _bild,
                builder: (_, s) => s.data == null
                    ? const SizedBox(width: double.infinity)
                    : SizedBox(
                        height: 190,
                        width: double.infinity,
                        child: Image.network(
                          s.data!,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          excludeFromSemantics: true,
                          errorBuilder: (_, __, ___) =>
                              const ColoredBox(color: Color(0xFF0E0F12)),
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(werk.titel,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          height: 1.3,
                          fontWeight: FontWeight.w600)),
                  if (werk.satz.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(werk.satz, style: _sub),
                  ],
                  const SizedBox(height: 12),
                  const Row(children: [
                    Icon(Icons.menu_book_rounded, color: _gold, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text('Im Original lesen',
                          style: TextStyle(
                              color: _gold,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  Text(werk.herkunft,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 13)),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
