import '../akten/akten_modell.dart';
import 'versiegelt_energie.dart';
import 'versiegelt_materie.dart';
import 'versiegelt_ursprung.dart';
import 'versiegelt_vorhang.dart';
import 'versiegelte_akte.dart';

/// The order of the weeks: the four worlds take turns. New files belong at
/// the end, otherwise files that were already opened change their week.
final List<VersiegelteAkte> versiegelteAkten = [
  for (var i = 0; i < versiegeltMaterie.length; i++) ...[
    versiegeltMaterie[i],
    versiegeltEnergie[i],
    versiegeltVorhang[i],
    versiegeltUrsprung[i],
  ],
];

/// Every picture of a file, the puzzle included.
List<AktenBild> alleBilder(VersiegelteAkte a) =>
    [...a.raetselBilder, ...a.bilder];
