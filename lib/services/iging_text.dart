// The I Ging in Richard Wilhelm's translation of 1924, bundled with the app:
// judgement, image and the single lines of all 64 signs.

import 'dart:convert';

import '../widgets/cinematic/wb_remote_asset.dart';

class IGingLinie {
  const IGingLinie(this.stelle, this.text);

  /// 0 is the bottom line, null the text for all six lines.
  final int? stelle;
  final String text;
}

class IGingZeichen {
  const IGingZeichen({
    required this.urteil,
    required this.bild,
    required this.linien,
  });

  final String urteil;
  final String bild;

  /// Bottom to top. The first two signs have a seventh text for the case
  /// that all six lines change.
  final List<String> linien;

  /// Exactly the texts that belong to a throw (6 = old yin, 9 = old yang).
  List<IGingLinie> gefallene(List<int> wurf) {
    final stellen = [
      for (var i = 0; i < wurf.length; i++)
        if (wurf[i] == 6 || wurf[i] == 9) i
    ];
    if (stellen.length == 6 && linien.length == 7) {
      return [IGingLinie(null, linien[6])];
    }
    return [
      for (final i in stellen)
        if (i < linien.length) IGingLinie(i, linien[i])
    ];
  }
}

const igingAsset = 'assets/bibliothek/i_ging.json';

Future<List<IGingZeichen>>? _geladen;

/// All 64 signs, number 1 first.
Future<List<IGingZeichen>> ladeIGing() => _geladen ??= () async {
      try {
        return parseIGing(utf8.decode(await WBRemoteAsset.bytes(igingAsset)));
      } catch (_) {
        _geladen = null;
        rethrow;
      }
    }();

/// Pure parser, tested.
List<IGingZeichen> parseIGing(String raw) => [
      for (final c in (jsonDecode(raw) as Map)['chapters'] as List)
        IGingZeichen(
          urteil: '${(c as Map)['urteil'] ?? ''}',
          bild: '${c['bild'] ?? ''}',
          linien: [for (final l in c['linien'] as List? ?? const []) '$l'],
        )
    ];

/// What the six places of a sign stand for, from bottom to top.
const igingStellen = [
  'Der unterste Platz steht für den Anfang. Etwas beginnt erst, andere sehen '
      'es noch nicht.',
  'Der zweite Platz ist die Mitte der unteren Hälfte. Er steht für dein '
      'eigenes Feld und für ruhiges, verlässliches Handeln.',
  'Der dritte Platz steht am Übergang von unten nach oben. Hier ist es oft '
      'unruhig, Vorsicht hilft.',
  'Der vierte Platz ist schon oben, aber noch nicht am Ziel. Er steht für '
      'Nähe zu Menschen, die entscheiden.',
  'Der fünfte Platz ist die Mitte der oberen Hälfte und meist der wichtigste. '
      'Er steht für Verantwortung.',
  'Der oberste Platz steht für das Ende. Etwas ist ausgereift oder schon zu '
      'weit gegangen.',
];
