// What lies below an article or a dossier: overview, background inside the app
// and the original. Only levels that really exist are listed.

import '../data/akten/akten_katalog.dart';
import '../data/akten/akten_modell.dart';
import '../data/wissen/artikel_beilage.dart';
import '../data/wissen/artikel_beilagen_energie.dart';
import '../data/wissen/artikel_beilagen_materie.dart';
import '../data/wissen/artikel_beilagen_ursprung.dart';
import '../data/wissen/originale.dart';
import 'original_werk.dart';

class TieferThema {
  const TieferThema({
    required this.titel,
    required this.ueberblick,
    this.hintergruende = const [],
    this.originale = const [],
    this.originaleAus = '',
    this.quellen = const [],
  });

  final String titel;
  final String ueberblick;
  final List<ArtikelVerweis> hintergruende;
  final List<OriginalWerk> originale;

  /// Title of the linked dossier the originals belong to, empty when they
  /// belong to the subject itself.
  final String originaleAus;

  /// Shown instead of an original when there is none.
  final List<AktenQuelle> quellen;

  bool get hatHintergruende => hintergruende.isNotEmpty;
  bool get hatLetzteEbene => originale.isNotEmpty || quellen.isNotEmpty;

  /// The button is only worth it when there is something below.
  bool get lohntSich => hatHintergruende || hatLetzteEbene;
}

const _anzahlNachbarn = 4;

AktenThema? _akte(String id) {
  for (final b in alleAktenBereiche) {
    for (final t in b.themen) {
      if (t.id == id) return t;
    }
  }
  return null;
}

String _anfang(String text) {
  final plain = text
      .replaceAll(RegExp(r'^#.*$', multiLine: true), '')
      .replaceAll('*', '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (plain.length <= 320) return plain;
  final cut = plain.lastIndexOf('. ', 320);
  return cut > 80 ? plain.substring(0, cut + 1) : '${plain.substring(0, 320)}…';
}

TieferThema tieferFuerArtikel({
  required String id,
  required String titel,
  required String beschreibung,
  required String text,
}) {
  final beilage = beilageFuer(id);
  var originale = originaleFuer(id);
  var aus = '';
  if (originale.isEmpty) {
    for (final v in beilage.weiter) {
      if (!v.ziel.startsWith('akte:')) continue;
      final akte = _akte(v.ziel.substring(5));
      if (akte == null || originaleFuer(akte.id).isEmpty) continue;
      originale = originaleFuer(akte.id);
      aus = akte.titel;
      break;
    }
  }
  return TieferThema(
    titel: titel,
    ueberblick:
        beschreibung.trim().isNotEmpty ? beschreibung.trim() : _anfang(text),
    hintergruende: beilage.weiter,
    originale: originale,
    originaleAus: aus,
    quellen: beilage.quellen,
  );
}

TieferThema tieferFuerAkte(AktenThema thema) {
  final quellen = <String, AktenQuelle>{
    for (final q in thema.quellen) q.url: q,
    for (final a in thema.abschnitte)
      for (final q in a.quellen) q.url: q,
  };
  return TieferThema(
    titel: thema.titel,
    ueberblick: thema.kurz,
    hintergruende: _umDieAkte(thema),
    originale: originaleFuer(thema.id),
    quellen: quellen.values.toList(),
  );
}

/// Articles that point to this dossier, then its neighbours in the same area.
List<ArtikelVerweis> _umDieAkte(AktenThema thema) {
  final beilagen = [materieBeilagen, energieBeilagen, ursprungBeilagen];
  final titel = <String, String>{
    for (final m in beilagen)
      for (final b in m.values)
        for (final v in b.weiter)
          if (v.ziel.startsWith('artikel:')) v.ziel: v.titel,
  };
  final out = <ArtikelVerweis>[
    for (final m in beilagen)
      for (final e in m.entries)
        if (titel['artikel:${e.key}'] != null &&
            e.value.weiter.any((v) => v.ziel == 'akte:${thema.id}'))
          ArtikelVerweis(titel['artikel:${e.key}']!, 'artikel:${e.key}'),
  ];
  for (final b in alleAktenBereiche) {
    final at = b.themen.indexWhere((t) => t.id == thema.id);
    if (at < 0) continue;
    for (var i = 1; i < b.themen.length && i <= _anzahlNachbarn; i++) {
      final t = b.themen[(at + i) % b.themen.length];
      out.add(ArtikelVerweis(t.titel, 'akte:${t.id}'));
    }
    break;
  }
  return out;
}
