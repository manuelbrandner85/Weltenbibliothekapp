// All lessons of Vorhang on one page: search, areas that open, A to Z.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../screens/shared/abschluss_pruefung_screen.dart';
import '../services/vorhang_module_overview.dart';
import '../theme/wb_cinematic_tokens.dart'
    show WBCinematicContext, WBWorld;
import 'lektion/lektion_sperre.dart';
import 'wb/wb_world_home.dart';
import 'wb_section_header.dart';

class VorhangBereich {
  const VorhangBereich(this.id, this.titel, this.kurz, this.icon);

  /// Name of the area in the database.
  final String id;
  final String titel;
  final String kurz;
  final IconData icon;
}

const vorhangBereiche = [
  VorhangBereich('Machtpsychologie', 'Machtpsychologie',
      'Wie Einfluss und Autorität entstehen', Icons.psychology_outlined),
  VorhangBereich('Manipulationserkennung', 'Manipulation erkennen',
      'Muster durchschauen, bevor sie dich lenken', Icons.shield_outlined),
  VorhangBereich('Verhandlung & Überzeugung', 'Verhandlung und Überzeugung',
      'Argumente, die tragen, ganz ohne Druck', Icons.handshake_outlined),
  VorhangBereich('Körpersprache & Nonverbales', 'Körpersprache',
      'Was Haltung, Blick und Stimme zeigen', Icons.accessibility_new_rounded),
  VorhangBereich('Strategisches Denken', 'Strategisches Denken',
      'Mehrere Schritte vorausdenken', Icons.military_tech),
];

/// Lessons about one's own shadow. They live in the table of Vorhang, so all
/// progress stays, and are shown in the world Energie.
const schattenBereiche = [
  VorhangBereich('Schattenarbeit', 'Schattenarbeit',
      'Die eigenen blinden Flecken kennen', Icons.dark_mode_outlined),
];

/// Codes of the lessons in [schattenBereiche].
const schattenLektionen = {'V-26', 'V-27', 'V-28', 'V-29', 'V-30', 'V-35'};

/// World that shows the lesson [code] of the table vorhang_modules.
WBWorld weltDerLektion(String code) =>
    schattenLektionen.contains(code) ? WBWorld.energie : WBWorld.vorhang;

class VorhangLektionen extends StatefulWidget {
  const VorhangLektionen({
    super.key,
    required this.lektionen,
    required this.oeffnen,
    this.offen,
    this.bereiche = vorhangBereiche,
    this.world = WBWorld.vorhang,
  });

  /// Area and its lessons with the progress of the person.
  final Map<String, List<Map<String, dynamic>>> lektionen;
  final ValueChanged<Map<String, dynamic>> oeffnen;

  /// Area that is open from the start.
  final String? offen;
  final List<VorhangBereich> bereiche;
  final WBWorld world;

  @override
  State<VorhangLektionen> createState() => _VorhangLektionenState();
}

class _VorhangLektionenState extends State<VorhangLektionen> {
  /// Gold in Vorhang, the colour of the world elsewhere.
  Color get _gold => widget.world == WBWorld.vorhang
      ? const Color(0xFFE8D6A0)
      : context.wb.palette(widget.world).primary;
  String _suche = '';
  bool _alphabet = false;

  bool _fertig(Map<String, dynamic> m) => lektionFertig(m);

  /// All lessons in the order of the areas.
  Iterable<Map<String, dynamic>> get _alle =>
      widget.bereiche.expand((b) => widget.lektionen[b.id] ?? const []);

  Widget _zeile(Map<String, dynamic> m) {
    final gesperrt = lektionGesperrt(m);
    final punkte = (m['xp_reward'] as num?)?.toInt() ?? 50;
    final sub = '${m['subtitle'] ?? ''}';
    return WBLinkRow(
      accent: _gold,
      link: WBTodayLink(
        icon: _fertig(m)
            ? Icons.check_circle_outline_rounded
            : gesperrt
                ? Icons.lock_outline_rounded
                : Icons.play_circle_outline_rounded,
        label: '${m['title'] ?? ''}',
        sub: gesperrt
            ? sperrZeile(m, _alle)
            : [
                if (_fertig(m)) 'Geschafft' else '$punkte Punkte',
                if (m['is_boss_module'] == true) 'Abschluss des Bereichs',
                if (sub.isNotEmpty) sub,
              ].join(' · '),
        onTap: () => gesperrt
            ? zeigeLektionSperre(context,
                m: m, alle: _alle, oeffnen: widget.oeffnen)
            : widget.oeffnen(m),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final flach = _alphabet || _suche.trim().isNotEmpty;
    final liste = VorhangModuleOverview.sortedAndFiltered(
      widget.lektionen,
      order: [for (final b in widget.bereiche) b.id],
      query: _suche,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WbSectionHeader(label: 'Alle Lektionen'),
        const SizedBox(height: 8),
        TextField(
          onChanged: (w) => setState(() => _suche = w),
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: InputDecoration(
            hintText: 'Lektion suchen',
            hintStyle: const TextStyle(color: Colors.white60),
            prefixIcon: const Icon(Icons.search, color: Colors.white70),
            filled: true,
            fillColor: const Color(0x14FFFFFF),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Nach Bereichen'),
              selected: !_alphabet,
              onSelected: (_) => setState(() => _alphabet = false),
            ),
            ChoiceChip(
              label: const Text('Von A bis Z'),
              selected: _alphabet,
              onSelected: (_) => setState(() => _alphabet = true),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (flach && liste.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Dazu gibt es hier noch keine Lektion.',
                style: TextStyle(color: Colors.white70, fontSize: 16)),
          ),
        if (flach)
          for (final m in liste) _zeile(m)
        else
          for (final b in widget.bereiche)
            _bereich(b, widget.lektionen[b.id] ?? const []),
      ],
    );
  }

  Widget _bereich(VorhangBereich b, List<Map<String, dynamic>> liste) {
    final fertig = liste.where(_fertig).length;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: PageStorageKey('bereich_${b.id}'),
        initiallyExpanded: b.id == widget.offen,
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(left: 12, bottom: 12),
        iconColor: _gold,
        collapsedIconColor: Colors.white60,
        leading: Icon(b.icon, color: _gold),
        title: Text(b.titel,
            style: const TextStyle(color: Colors.white, fontSize: 16)),
        subtitle: Text('${b.kurz}. $fertig von ${liste.length} geschafft.',
            style: const TextStyle(color: Colors.white60, fontSize: 14)),
        children: [
          for (final m in liste) _zeile(m),
          // Final test: open once every lesson of the area is done.
          if (liste.isNotEmpty)
            AbschlussKarte.fuer(
              world: widget.world,
              branch: b.id,
              titel: b.titel,
              module: liste,
              oeffnen: widget.oeffnen,
            ),
        ],
      ),
    );
  }
}
