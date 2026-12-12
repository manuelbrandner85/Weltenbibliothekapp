// Beleg-Stärke: how well a statement is backed, the same words everywhere.
//
// Interface for every area of the app:
//   BelegInfo.fromJson({'stufe': 'berichtet', 'grund': '...'})  -> data field
//   BelegStaerke(info: ...)              -> one quiet line: mark, word, reason
//   BelegStaerke.text(BelegStufe.offen)  -> the word alone
//   belegAusProof(Proof.berichtet)       -> bridge to the "Übernatürliches" data
//
// Levels (the worker sends the same keys, see workers/src/lib/wissen.js):
//   belegt     -- confirmed by records, measurements or solid research
//   berichtet  -- told by witnesses or single sources, not proven
//   umstritten -- experts disagree
//   offen      -- not resolved
//   widerlegt  -- explained or disproved (used by "Übernatürliches")

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../data/unseen.dart' show Proof;

enum BelegStufe { belegt, berichtet, umstritten, offen, widerlegt }

const kBelegtText = 'Belegt';
const kBerichtetText = 'Berichtet, nicht bewiesen';
const kUmstrittenText = 'Umstritten, Fachleute sind uneins';
const kOffenText = 'Offen, bis heute ungeklärt';
const kWiderlegtText = 'Erklärt oder widerlegt';

/// Level plus a short reason. Plain class (no records, see CLAUDE.md).
class BelegInfo {
  const BelegInfo(this.stufe, [this.grund = '']);

  final BelegStufe stufe;
  final String grund;

  /// Null when the level is missing or unknown.
  static BelegInfo? fromJson(Object? json) {
    if (json is! Map) return null;
    final stufe = belegStufeAus(json['stufe']?.toString());
    if (stufe == null) return null;
    return BelegInfo(stufe, (json['grund'] ?? '').toString().trim());
  }

  Map<String, dynamic> toJson() => {'stufe': stufe.name, 'grund': grund};
}

BelegStufe? belegStufeAus(String? key) {
  final k = (key ?? '').trim().toLowerCase();
  for (final s in BelegStufe.values) {
    if (s.name == k) return s;
  }
  return null;
}

/// The data of "Übernatürliches" speaks the same language.
BelegStufe belegAusProof(Proof proof) => switch (proof) {
      Proof.belegt => BelegStufe.belegt,
      Proof.berichtet => BelegStufe.berichtet,
      Proof.offen => BelegStufe.offen,
      Proof.widerlegt => BelegStufe.widerlegt,
    };

class BelegStaerke extends StatelessWidget {
  const BelegStaerke({super.key, required this.info, this.kompakt = false});

  final BelegInfo info;

  /// Only mark and word, without the reason (for lists).
  final bool kompakt;

  static String text(BelegStufe s) => switch (s) {
        BelegStufe.belegt => kBelegtText,
        BelegStufe.berichtet => kBerichtetText,
        BelegStufe.umstritten => kUmstrittenText,
        BelegStufe.offen => kOffenText,
        BelegStufe.widerlegt => kWiderlegtText,
      };

  /// Filled bars out of four: more bars, firmer ground.
  static int balken(BelegStufe s) => switch (s) {
        BelegStufe.belegt => 4,
        BelegStufe.berichtet => 2,
        BelegStufe.umstritten => 2,
        BelegStufe.offen => 1,
        BelegStufe.widerlegt => 4,
      };

  static IconData icon(BelegStufe s) => switch (s) {
        BelegStufe.belegt => Icons.verified_rounded,
        BelegStufe.berichtet => Icons.record_voice_over_rounded,
        BelegStufe.umstritten => Icons.balance,
        BelegStufe.offen => Icons.help_outline_rounded,
        BelegStufe.widerlegt => Icons.check_circle_outline,
      };

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFFFDE66);
    final word = text(info.stufe);
    final filled = balken(info.stufe);
    return Semantics(
      label: 'Beleg: $word. ${info.grund}',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon(info.stufe), color: gold, size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        word,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    for (var i = 0; i < 4; i++)
                      Container(
                        width: 10,
                        height: 4,
                        margin: const EdgeInsets.only(right: 3),
                        decoration: BoxDecoration(
                          color: i < filled ? gold : const Color(0x33FFFFFF),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                  ],
                ),
                if (!kompakt && info.grund.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      info.grund,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
