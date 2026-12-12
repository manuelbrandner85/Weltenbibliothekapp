// The CIA paper on subliminal perception, page by page. The pictures lie next
// to the web build (pages_extra/botschaften/), not inside the app.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/versteckte_botschaften/dokumente.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_remote_asset.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';

const _sub = TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);

String _url(int page) => '${WBRemoteAsset.pagesBase}/${ciaSeite(page)}';

class CiaPapierScreen extends StatelessWidget {
  const CiaPapierScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Das CIA-Papier',
        children: [
          const Text(
              'Das Original ist auf Englisch. Tippe auf eine Seite, um sie '
              'groß zu sehen und mit zwei Fingern zu vergrößern.',
              style: TextStyle(color: Colors.white, fontSize: 16, height: 1.5)),
          const SizedBox(height: 16),
          for (var n = 1; n <= ciaSeiten; n++) ...[
            Text('Seite $n von $ciaSeiten', style: _sub),
            const SizedBox(height: 6),
            Semantics(
              button: true,
              label: 'Seite $n groß ansehen',
              child: InkWell(
                onTap: () => Navigator.push<void>(context,
                    MaterialPageRoute(builder: (_) => _CiaSeiteGross(n))),
                child: AspectRatio(
                  aspectRatio: 1080 / 1398,
                  child: _Bild(n),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          const QuelleLink('CIA, Originaldatei (PDF)', ciaOriginal),
        ],
      );
}

class _Bild extends StatelessWidget {
  const _Bild(this.page);
  final int page;

  @override
  Widget build(BuildContext context) => Image.network(
        _url(page),
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        loadingBuilder: (_, child, progress) => progress == null
            ? child
            : const ColoredBox(
                color: Color(0xFF15161A),
                child: Center(child: Text('Seite wird geladen …', style: _sub)),
              ),
        errorBuilder: (_, __, ___) => const ColoredBox(
          color: Color(0xFF15161A),
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Diese Seite ließ sich nicht laden. Mit Internet kannst du '
                'unten auch die Originaldatei der CIA öffnen.',
                textAlign: TextAlign.center,
                style: _sub,
              ),
            ),
          ),
        ),
      );
}

class _CiaSeiteGross extends StatelessWidget {
  const _CiaSeiteGross(this.page);
  final int page;

  @override
  Widget build(BuildContext context) => WBScaffold(
        world: WBWorld.vorhang,
        appBar: WBGlassAppBar(
            world: WBWorld.vorhang, title: 'Seite $page von $ciaSeiten'),
        body: InteractiveViewer(
          maxScale: 5,
          child: Center(child: _Bild(page)),
        ),
      );
}
