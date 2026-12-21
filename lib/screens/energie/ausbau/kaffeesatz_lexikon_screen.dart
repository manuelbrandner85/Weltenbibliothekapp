// All shapes with their old meaning. Also used to pick the shape for a mark.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/kaffeesatz.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/welten/wissen_bausteine.dart';

class KaffeesatzLexikonScreen extends StatefulWidget {
  const KaffeesatzLexikonScreen({super.key, this.waehlen = false});

  /// Returns the tapped shape.
  final bool waehlen;

  @override
  State<KaffeesatzLexikonScreen> createState() =>
      _KaffeesatzLexikonScreenState();
}

class _KaffeesatzLexikonScreenState extends State<KaffeesatzLexikonScreen> {
  String _suche = '';

  bool _passt(TassenForm f) {
    final s = _suche.trim().toLowerCase();
    return s.isEmpty ||
        '${f.name} ${f.auch}'.toLowerCase().contains(s) ||
        // While choosing, only what the shape looks like matters.
        (!widget.waehlen && f.sinn.toLowerCase().contains(s));
  }

  @override
  Widget build(BuildContext context) {
    final zeilen = <Widget>[];
    for (final g in FormGruppe.values) {
      final formen = tassenFormen
          .where((f) => f.gruppe == g && _passt(f))
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      if (formen.isEmpty) continue;
      zeilen
        ..add(WissenTitel(g.titel))
        ..addAll(formen.map(_zeile));
    }
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBScaffold(
        world: WBWorld.energie,
        appBar: WBGlassAppBar(
            world: WBWorld.energie,
            title: widget.waehlen ? 'Was siehst du?' : 'Formen und Bedeutung'),
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                style: geburtText,
                onChanged: (s) => setState(() => _suche = s),
                decoration: InputDecoration(
                  hintText: 'Form suchen, zum Beispiel Vogel',
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.search, color: Colors.white54),
                  filled: true,
                  fillColor: const Color(0xFF15161A),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            Expanded(
              child: zeilen.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                          'Diese Form steht nicht im Lexikon. Woran erinnert '
                          'sie dich noch? Such danach.',
                          style: geburtText),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: zeilen.length,
                      itemBuilder: (_, i) => zeilen[i],
                    ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _zeile(TassenForm f) => ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(f.name,
            style: geburtText.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(tassenSinn(f), style: geburtKlein),
        trailing: widget.waehlen
            ? const Icon(Icons.add, color: geburtAkzent)
            : null,
        onTap: widget.waehlen ? () => Navigator.pop(context, f) : null,
      );
}

/// The meaning as a sentence of its own.
String tassenSinn(TassenForm f) =>
    f.sinn[0].toUpperCase() + f.sinn.substring(1);
