// All teachings of the library, grouped by world.

import 'lehre.dart';
import 'lehre_48_gesetze.dart';
import 'lehre_energie.dart';
import 'lehre_materie.dart';
import 'lehre_neu.dart';
import 'lehre_ursprung.dart';
import 'lehre_vorhang_einfluss.dart';
import 'lehre_vorhang_klassiker.dart';
import 'lehre_vorhang_meinung.dart';

/// Every teaching, each world's in its own order.
const List<Lehre> alleLehren = [
  ...lehrenMaterie,
  ...lehrenEnergie,
  lehre48Gesetze,
  ...lehrenVorhangKlassiker,
  ...lehrenVorhangMeinung,
  ...lehrenVorhangEinfluss,
  ...lehrenUrsprung,
  ...lehrenNeu,
];

/// Teachings of one world ('materie', 'energie', 'vorhang', 'ursprung').
List<Lehre> lehrenDerWelt(String world) =>
    alleLehren.where((l) => l.world == world).toList();
