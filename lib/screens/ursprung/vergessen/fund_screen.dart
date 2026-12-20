// List of finds with pictures, and the page of one find.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/ursprung/vergessen/fund.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fund_teile.dart';

class FundListeScreen extends StatelessWidget {
  const FundListeScreen({
    super.key,
    required this.titel,
    required this.einleitung,
    required this.funde,
    this.kopf = const [],
    this.fuss = const [],
    this.seite,
  });

  final String titel;
  final String einleitung;
  final List<Fund> funde;

  /// Rows above and below the list.
  final List<Widget> kopf;
  final List<Widget> fuss;

  /// Other page for one find.
  final Widget Function(Fund fund)? seite;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: titel,
        children: [
          Text(einleitung, style: fundText),
          const SizedBox(height: 10),
          ...kopf,
          for (final f in funde)
            FundZeile(
              f,
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) => seite?.call(f) ?? FundScreen(f)),
              ),
            ),
          ...fuss,
        ],
      );
}

class FundZeile extends StatelessWidget {
  const FundZeile(this.fund, {super.key, required this.onTap});
  final Fund fund;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => BildZeile(
        bild: fund.bilder.isEmpty ? '' : fund.bilder.first.pfad,
        titel: fund.titel,
        zeit: fund.zeit,
        kurz: fund.kurz,
        onTap: onTap,
      );
}

class FundScreen extends StatelessWidget {
  const FundScreen(this.fund, {super.key, this.oben = const []});
  final Fund fund;

  /// Shown first, above the pictures.
  final List<Widget> oben;

  @override
  Widget build(BuildContext context) {
    final d = fund.drehung;
    return WBSubPage(
      world: WBWorld.ursprung,
      title: fund.titel,
      children: [
        ...oben,
        if (d != null) ...[FundDrehBild(d), const SizedBox(height: 16)],
        if (fund.bilder.isNotEmpty) FundBilderBand(fund.bilder),
        const SizedBox(height: 6),
        Text(fund.zeit,
            style: TextStyle(color: fundAkzent(context), fontSize: 15)),
        if (fund.originale.isNotEmpty || fund.buecher.isNotEmpty) ...[
          const WissenTitel('Direkt im Original'),
          for (final b in fund.buecher) FundBuchZeile(b),
          for (final w in fund.originale) FundOriginalZeile(w),
        ],
        for (final a in fund.abschnitte) ...[
          WissenTitel(a.titel),
          Text(a.text, style: fundText),
        ],
        if (fund.deutungen.isNotEmpty) ...[
          const WissenTitel('Was könnte es sein?'),
          for (final x in fund.deutungen) FundDeutungBlock(x),
        ],
        const WissenTitel('Nachlesen'),
        for (final q in fund.quellen) QuelleLink(q.name, q.url),
      ],
    );
  }
}
