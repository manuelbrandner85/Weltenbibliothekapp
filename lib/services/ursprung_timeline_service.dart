// Entries of the timeline that editors add on the server. The stations of the
// app itself are in data/ursprung/zeitleiste.dart and need no network.

import 'package:flutter/foundation.dart';

import '../data/ursprung/zeitleiste.dart';
import '../data/ursprung/zeitleiste_modell.dart';
import 'supabase_service.dart';

/// Row of ursprung_timeline as a station. sort_order holds the year.
ZeitEintrag zeitEintragAus(Map<String, dynamic> j) {
  String s(String k) => (j[k] as Object?)?.toString() ?? '';
  return ZeitEintrag(
    id: s('slug'),
    gruppe: s('era').isEmpty ? 'Weitere' : s('era'),
    jahr: (j['sort_order'] as num?)?.toDouble() ?? 0,
    wann: s('year_label'),
    titel: s('title'),
    kurz: s('summary'),
    text: s('details'),
  );
}

class UrsprungTimelineService {
  UrsprungTimelineService._();
  static final UrsprungTimelineService instance = UrsprungTimelineService._();

  /// Stations that are only on the server, empty without network.
  Future<List<ZeitEintrag>> zusaetzliche() async {
    try {
      final res = await supabase
          .from('ursprung_timeline')
          .select('slug,era,sort_order,year_label,title,summary,details');
      return [
        for (final r in res)
          if (zeitEintrag('${r['slug']}') == null) zeitEintragAus(r),
      ];
    } catch (e) {
      if (kDebugMode) debugPrint('Zeitleiste ohne Netz: $e');
      return const [];
    }
  }
}
