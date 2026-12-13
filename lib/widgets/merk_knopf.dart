// "Merken" on a teaching or a file: it then stands under Gespeichert.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../services/achievement_service.dart';
import '../services/merkliste.dart';

class MerkKnopf extends StatefulWidget {
  const MerkKnopf({super.key, required this.quelle, required this.id});

  /// Source of the search register, for example `lehre` or `akte`.
  final String quelle;
  final String id;

  @override
  State<MerkKnopf> createState() => _MerkKnopfState();
}

class _MerkKnopfState extends State<MerkKnopf> {
  bool _an = false;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    try {
      final an = await Merkliste.istGemerkt(widget.quelle, widget.id);
      if (mounted) setState(() => _an = an);
    } catch (_) {
      // Stays "Merken"; saving reports its own failure.
    }
  }

  Future<void> _umschalten() async {
    try {
      await Merkliste.setze(widget.quelle, widget.id, !_an);
      if (mounted) setState(() => _an = !_an);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Das Merken hat nicht geklappt. Bitte versuch es '
              'noch einmal.')));
    }
  }

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => unawaited(_umschalten()),
          icon: Icon(
              _an ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: const Color(0xFFEBBE3A)),
          label: Text(_an ? 'Gemerkt' : 'Merken',
              style: const TextStyle(color: Colors.white, fontSize: 15)),
        ),
      );
}

/// Counts that [was] was opened, once per thing, for the named successes.
class ErfolgZaehler extends StatefulWidget {
  const ErfolgZaehler({super.key, required this.erfolge, required this.was});

  final List<String> erfolge;
  final String was;

  @override
  State<ErfolgZaehler> createState() => _ErfolgZaehlerState();
}

class _ErfolgZaehlerState extends State<ErfolgZaehler> {
  @override
  void initState() {
    super.initState();
    unawaited(zaehleErfolg(widget.erfolge, widget.was));
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// A success that cannot be counted never disturbs reading.
Future<void> zaehleErfolg(List<String> erfolge, String was) async {
  for (final e in erfolge) {
    try {
      await AchievementService().countDifferent(e, was);
    } catch (_) {}
  }
}
