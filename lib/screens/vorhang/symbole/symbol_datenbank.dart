// Symbol-Lexikon: entries of the table vorhang_symbols. Known ones lend their
// cross-references to the symbol in the app, new ones join the lexicon.

import 'package:flutter/foundation.dart';

import '../../../data/symbole/symbol_lexikon.dart';
import '../../../services/vorhang_symbols_service.dart';

/// Slug in the table -> id in the app.
const symbolSlugs = {
  'all-seeing-eye': 'auge_vorsehung',
  'pentagram': 'pentagramm',
  'ouroboros': 'ouroboros',
  'hexagram': 'hexagramm',
  'triskele': 'triskele',
  'eye-of-horus': 'horusauge',
};

class SymbolDatenbank {
  const SymbolDatenbank({this.verweise = const {}, this.weitere = const []});

  /// Symbol id -> world -> text.
  final Map<String, Map<String, String>> verweise;

  /// Entries the app does not have itself.
  final List<Symbolzeichen> weitere;

  factory SymbolDatenbank.aus(List<VorhangSymbol> eintraege) {
    final verweise = <String, Map<String, String>>{};
    final weitere = <Symbolzeichen>[];
    for (final e in eintraege) {
      if (e.slug.isEmpty || e.name.isEmpty) continue;
      final bekannt = symbolSlugs[e.slug];
      final id = bekannt ?? 'db_${e.slug}';
      if (e.crossWorldRefs.isNotEmpty) verweise[id] = e.crossWorldRefs;
      if (bekannt != null) continue;
      final kurz = e.shortMeaning ?? '';
      weitere.add(Symbolzeichen(
        id: id,
        name: e.name,
        gruppe: '',
        kultur: SymbolKultur.weltweit,
        herkunft: e.origin ?? '',
        bedeutung: [if (kurz.isNotEmpty) kurz, ...e.meanings].join('\n'),
        such: e.keywords,
      ));
    }
    return SymbolDatenbank(verweise: verweise, weitere: weitere);
  }
}

/// Filled once the table has been read; empty until then.
final ValueNotifier<SymbolDatenbank> symbolDatenbank =
    ValueNotifier(const SymbolDatenbank());

Future<void> ladeSymbolDatenbank() async {
  // fetch() answers with built-in entries if the table is out of reach.
  final eintraege = await VorhangSymbolsService.instance.fetch();
  symbolDatenbank.value = SymbolDatenbank.aus(eintraege);
}
