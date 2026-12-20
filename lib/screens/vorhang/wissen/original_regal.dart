// Shelf of originals and the page of one entry: told, proven, leaf through,
// points to look out for, sources.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/vorhang_wissen/original_eintrag.dart';
import '../../../services/original_werk.dart';
import '../../../widgets/welten/pages_bild.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../shared/original/original_leser_screen.dart';

const wissenGold = Color(0xFFEBBE3A);
const wissenText = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const wissenSub =
    TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);

void wissenSeite(BuildContext context, Widget screen) =>
    Navigator.push<void>(context, MaterialPageRoute(builder: (_) => screen));

/// Picture from the app, from our own pages or from an archive.
class WissenBild extends StatelessWidget {
  const WissenBild(this.bild,
      {super.key, this.fit = BoxFit.cover, this.width, this.height});

  final String bild;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => bild.startsWith('assets/')
      ? Image.asset(bild,
          fit: fit, width: width, height: height, excludeFromSemantics: true)
      : bild.startsWith('https://')
          ? Image.network(
              bild,
              fit: fit,
              width: width,
              height: height,
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => SizedBox(
                width: width,
                height: height,
                child: const ColoredBox(
                  color: Color(0xFF15161A),
                  child: Center(
                      child: Icon(Icons.image_outlined, color: Colors.white38)),
                ),
              ),
            )
          : PagesBild(bild, fit: fit, width: width, height: height);
}

/// Row of a list with a picture that is never cut to an icon.
class WissenZeile extends StatelessWidget {
  const WissenZeile({
    super.key,
    required this.bild,
    required this.titel,
    required this.kurz,
    required this.onTap,
    this.marke = '',
  });

  final String bild;
  final String titel;
  final String kurz;
  final String marke;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: WissenBild(bild, width: 72, height: 88),
              ),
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
                    Text(kurz, style: wissenSub),
                    if (marke.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(marke,
                          style:
                              const TextStyle(color: wissenGold, fontSize: 14)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ]),
          ),
        ),
      );
}

/// Link to a page that already exists in the app.
class WissenVerweis extends StatelessWidget {
  const WissenVerweis({
    super.key,
    required this.icon,
    required this.titel,
    required this.kurz,
    required this.ziel,
  });

  final IconData icon;
  final String titel;
  final String kurz;
  final Widget Function() ziel;

  @override
  Widget build(BuildContext context) => WBLinkRow(
        accent: wissenGold,
        link: WBTodayLink(
          icon: icon,
          label: titel,
          sub: kurz,
          onTap: () => wissenSeite(context, ziel()),
        ),
      );
}

class OriginalRegalScreen extends StatelessWidget {
  const OriginalRegalScreen({
    super.key,
    required this.titel,
    required this.einleitung,
    required this.eintraege,
    this.extra,
    this.verweise = const [],
  });

  final String titel;
  final String einleitung;
  final List<OriginalEintrag> eintraege;

  /// Something to try for single entries, shown on their page.
  final Widget? Function(String id)? extra;
  final List<WissenVerweis> verweise;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: titel,
        children: [
          Text(einleitung, style: wissenText),
          const SizedBox(height: 8),
          for (final e in eintraege)
            WissenZeile(
              bild: e.bild,
              titel: e.titel,
              kurz: e.kurz,
              marke: extra?.call(e.id) == null ? '' : 'Zum Mitknobeln',
              onTap: () => wissenSeite(
                  context, OriginalEintragScreen(e, extra: extra?.call(e.id))),
            ),
          if (verweise.isNotEmpty) ...[
            const WissenTitel('Dazu in der App'),
            ...verweise,
          ],
        ],
      );
}

class OriginalEintragScreen extends StatelessWidget {
  const OriginalEintragScreen(this.eintrag, {super.key, this.extra});

  final OriginalEintrag eintrag;
  final Widget? extra;

  String _knopf(OriginalWerk w) =>
      eintrag.werke.length == 1 ? 'Im Original blättern' : w.titel;

  @override
  Widget build(BuildContext context) {
    final e = eintrag;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: e.titel,
      children: [
        Semantics(
          image: true,
          button: e.werke.isNotEmpty,
          label: (e.bildText.isEmpty ? 'Bild: ${e.titel}.' : '${e.bildText}.') +
              (e.werke.isEmpty ? '' : ' Öffnet das Original.'),
          child: InkWell(
            onTap: e.werke.isEmpty
                ? null
                : () => oeffneOriginal(context, WBWorld.vorhang, e.werke.first),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ColoredBox(
                color: const Color(0xFF0D0E11),
                child: WissenBild(e.bild,
                    height: 260, width: double.infinity, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
        if (e.bildText.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(e.bildText, style: wissenSub),
        ],
        const SizedBox(height: 14),
        for (final w in e.werke) ...[
          FilledButton(
            onPressed: () => oeffneOriginal(context, WBWorld.vorhang, w),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: wissenGold,
              foregroundColor: const Color(0xFF15161A),
            ),
            child: Text(_knopf(w), textAlign: TextAlign.center),
          ),
          if (w.erklaerungen.length > 2) _Seiten(w),
          const SizedBox(height: 10),
        ],
        if (e.ausleihe.isNotEmpty) ...[
          AusleiheKnopf(e.ausleihe),
          const SizedBox(height: 10),
        ],
        if (e.erzaehlt.isNotEmpty) ...[
          const WissenTitel('Was erzählt wird'),
          Text(e.erzaehlt, style: wissenText),
        ],
        const WissenTitel('Was belegt ist'),
        Text(e.belegt, style: wissenText),
        if (extra != null) ...[const SizedBox(height: 20), extra!],
        if (e.punkte.isNotEmpty) ...[
          WissenTitel(e.punkteTitel),
          for (final (kopf, text) in e.punkte)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: WBPanel(
                world: WBWorld.vorhang,
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kopf,
                          style: const TextStyle(
                              color: wissenGold,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(text, style: wissenText),
                    ],
                  ),
                ),
              ),
            ),
        ],
        if (e.hinweis.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(e.hinweis, style: wissenSub),
        ],
        const SizedBox(height: 14),
        for (final (name, url) in e.quellen) QuelleLink(name, url),
      ],
    );
  }
}

/// Jumps straight to the pages that have a checked explanation.
class _Seiten extends StatelessWidget {
  const _Seiten(this.werk);
  final OriginalWerk werk;

  OriginalWerk _ab(int seite) => OriginalWerk(
        titel: werk.titel,
        herkunft: werk.herkunft,
        url: werk.url,
        manifest: werk.manifest,
        seiten: werk.seiten,
        start: seite,
        satz: werk.erklaerungen[seite]!,
        erklaerungen: werk.erklaerungen,
      );

  @override
  Widget build(BuildContext context) {
    final seiten = werk.erklaerungen.keys.toList()..sort();
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        iconColor: Colors.white70,
        collapsedIconColor: Colors.white70,
        title: Text('${seiten.length} Seiten mit Erklärung',
            style: const TextStyle(color: Colors.white, fontSize: 16)),
        children: [
          for (final s in seiten)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Seite ${s + 1}',
                  style: const TextStyle(color: wissenGold, fontSize: 15)),
              subtitle: Text(werk.erklaerungen[s]!, style: wissenSub),
              onTap: () => oeffneOriginal(context, WBWorld.vorhang, _ab(s)),
            ),
        ],
      ),
    );
  }
}
