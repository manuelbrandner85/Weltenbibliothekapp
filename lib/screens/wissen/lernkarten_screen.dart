// Questions on what the user read come back like index cards.
// They live on this phone and can be deleted here; with consent a copy moves
// along with the account.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/mitnahme/mitnahme_dienst.dart';
import '../../services/wissen_service.dart';
import '../../widgets/mitnahme/mitnahme_karte.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/wissen/lese_begleiter.dart';
import 'wissen_ort.dart';

class LernkartenScreen extends StatefulWidget {
  const LernkartenScreen({super.key, this.welt});

  /// Only the cards of this world; null = all.
  final String? welt;

  @override
  State<LernkartenScreen> createState() => _LernkartenScreenState();
}

class _LernkartenScreenState extends State<LernkartenScreen> {
  List<Lernkarte> _faellig = const [];
  List<Lernkarte> _alle = const [];
  bool _geladen = false;
  bool _zeigen = false;

  @override
  void initState() {
    super.initState();
    MitnahmeDienst.instance.angekommen.addListener(_laden);
    _laden();
  }

  @override
  void dispose() {
    MitnahmeDienst.instance.angekommen.removeListener(_laden);
    super.dispose();
  }

  Future<void> _laden() async {
    final alle = (await Lernkarten.alle())
        .where((k) => widget.welt == null || k.welt == widget.welt)
        .toList();
    final faellig = await Lernkarten.faellige(welt: widget.welt);
    if (!mounted) return;
    setState(() {
      _alle = alle;
      _faellig = faellig;
      _geladen = true;
      _zeigen = false;
    });
  }

  Future<void> _bewerten(Lernkarte k, bool gewusst) async {
    await Lernkarten.bewerten(k.id, gewusst);
    await _laden();
  }

  Future<void> _allesLoeschen() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF15161A),
        title: const Text('Alle Fragen löschen?',
            style: TextStyle(color: Colors.white, fontSize: 18)),
        content: Text(
            MitnahmeDienst.instance.an
                ? 'Sie werden auch bei deinem Konto gelöscht. Gelöscht ist '
                    'gelöscht.'
                : 'Die Fragen liegen nur auf diesem Handy. Gelöscht ist '
                    'gelöscht.',
            style: const TextStyle(color: Colors.white70, fontSize: 15)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Löschen')),
        ],
      ),
    );
    if (ok != true) return;
    if (widget.welt == null) {
      await Lernkarten.alleLoeschen();
    } else {
      for (final k in _alle) {
        await Lernkarten.loeschen(k.id);
      }
    }
    await _laden();
  }

  @override
  Widget build(BuildContext context) {
    const quiet = TextStyle(color: Colors.white60, fontSize: 14, height: 1.4);
    const body = TextStyle(color: Colors.white, fontSize: 17, height: 1.45);
    final k = _faellig.isEmpty ? null : _faellig.first;
    return WBSubPage(
      world: weltAus(widget.welt),
      title: 'Wiederholen',
      onRefresh: _laden,
      children: [
        const Text(
          'Fragen zu dem, was du gelesen hast. Was du weißt, kommt später '
          'wieder, was nicht, schon morgen.',
          style: quiet,
        ),
        const MitnahmeKarte(),
        const SizedBox(height: 18),
        if (!_geladen)
          const Center(child: CircularProgressIndicator())
        else if (_alle.isEmpty)
          const Text(
            'Noch keine Fragen gespeichert. Unter einer Lektion oder einem '
            'Buch findest du im Lesebegleiter „Fragen zum Wiederholen '
            'speichern“.',
            style: body,
          )
        else if (k == null)
          Text(
            'Für heute ist alles wiederholt. ${_alle.length} Fragen sind '
            'gespeichert.',
            style: body,
          )
        else ...[
          Text('Noch ${_faellig.length} für heute', style: quiet),
          const SizedBox(height: 10),
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF15161A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0x22FFDE66)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(k.frage, style: body),
                  const SizedBox(height: 14),
                  if (_zeigen) ...[
                    Text(k.antwort,
                        style: const TextStyle(
                            color: kWissenGold, fontSize: 16, height: 1.45)),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => oeffneWissenOrt(context, k.ort,
                          titel: k.titel, welt: k.welt),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text('Steht in: ${k.titel}', style: quiet),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _bewerten(k, false),
                            child: const Text('Noch nicht'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => _bewerten(k, true),
                            child: const Text('Gewusst'),
                          ),
                        ),
                      ],
                    ),
                  ] else
                    FilledButton(
                      onPressed: () => setState(() => _zeigen = true),
                      child: const Text('Antwort zeigen'),
                    ),
                ],
              ),
            ),
          ),
        ],
        if (_alle.isNotEmpty) ...[
          const SizedBox(height: 28),
          const Text('Alle Fragen',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600)),
          for (final c in _alle) ...[
            const Divider(height: 1, color: Color(0x14FFFFFF)),
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.frage,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 15)),
                        Text(
                            '${c.titel} · wieder am '
                            '${c.faellig.day}.${c.faellig.month}.',
                            style: quiet),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Frage löschen',
                  icon: const Icon(Icons.delete_outline, color: Colors.white54),
                  onPressed: () async {
                    await Lernkarten.loeschen(c.id);
                    await _laden();
                  },
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.delete_outline),
            label: const Text('Alle Fragen löschen'),
            onPressed: _allesLoeschen,
          ),
        ],
      ],
    );
  }
}
