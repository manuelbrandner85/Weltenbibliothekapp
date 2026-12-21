// One station of a pilgrim way: photo, story, source and the stamp. Also the
// stamp and the progress bar for the other pages.

import '../../../data/energie/pilgerweg_modell.dart';
import '../../../services/energie/pilgerweg_stand.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_material.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart' show AktenBildKarte;
import 'kraftort_heute_teile_screen.dart';

class PilgerStationScreen extends StatelessWidget {
  const PilgerStationScreen(
      {super.key, required this.weg, required this.station, this.erreicht});

  final PilgerWeg weg;
  final PilgerStation station;
  final DateTime? erreicht;

  @override
  Widget build(BuildContext context) {
    final bild = station.bild;
    final tag = erreicht;
    final quelle = station.quelle.split(' | ');
    return AusbauSeite(
      titel: station.name,
      children: [
        if (bild != null) AktenBildKarte(WBWorld.energie, bild),
        Text(
            station.km <= 0
                ? 'Start: ${weg.name}'
                : '${pilgerStrecke(station.km)} vom Start, ${weg.name}',
            style: geburtKlein),
        const SizedBox(height: 10),
        Text(station.text, style: geburtText.copyWith(fontSize: 17)),
        const SizedBox(height: 14),
        QuelleLink(quelle.first, quelle.last),
        const SizedBox(height: 18),
        if (tag == null)
          const AusbauHinweis(
              'Den Stempel bekommst du, wenn du mit deinen Schritten hier '
              'ankommst.')
        else
          Center(child: PilgerStempel(name: station.name, tag: tag)),
      ],
    );
  }
}

/// A stamp in the pilgrim passport.
class PilgerStempel extends StatelessWidget {
  const PilgerStempel(
      {super.key, required this.name, required this.tag, this.groesse = 132});

  final String name;
  final DateTime tag;
  final double groesse;

  static const _tinte = Color(0xFF8A2E3B);

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Stempel $name, ${datumLang(tag)}',
        excludeSemantics: true,
        child: Transform.rotate(
          // Every stamp sits a little differently, always the same way.
          angle: (name.length % 5 - 2) * 0.05,
          child: Container(
            width: groesse,
            height: groesse,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFEFE6D2),
              border: Border.all(color: _tinte, width: 3),
            ),
            child: Container(
              padding: EdgeInsets.all(groesse * 0.12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _tinte),
              ),
              child: FittedBox(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                        name.replaceAll(', ', '\n').replaceAll(' de ', '\nde '),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: _tinte,
                            fontSize: 16,
                            height: 1.15,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('${tag.day}.${tag.month}.${tag.year}',
                        style: const TextStyle(
                            color: _tinte,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

/// Bar with the walked part.
class PilgerFortschritt extends StatelessWidget {
  const PilgerFortschritt({super.key, required this.km, required this.ganz});

  final double km;
  final double ganz;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: 'Fortschritt auf dem Weg',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (km / ganz).clamp(0.0, 1.0),
                minHeight: 8,
                color: geburtAkzent,
                backgroundColor: Colors.white12,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
              km >= ganz
                  ? 'Am Ziel'
                  : '${pilgerStrecke(km)} gegangen, noch '
                      '${pilgerStrecke(ganz - km)}',
              style: geburtKlein),
        ],
      );
}
