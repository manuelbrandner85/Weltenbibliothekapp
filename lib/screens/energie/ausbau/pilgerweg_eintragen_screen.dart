// Sheet to type in today's steps from another counter.

import '../../../services/energie/pilgerweg_stand.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/wb/wb_material.dart';
import 'kraftort_heute_teile_screen.dart';

/// Metres to add to the way, null when nothing was typed in. Changes the
/// length of a step in [stand] when the person sets another one.
Future<double?> pilgerEintragen(BuildContext context, PilgerStand stand) =>
    showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ausbauFlaeche,
      builder: (_) => PilgerEintragenBlatt(stand: stand),
    );

class PilgerEintragenBlatt extends StatefulWidget {
  const PilgerEintragenBlatt({super.key, required this.stand});
  final PilgerStand stand;

  @override
  State<PilgerEintragenBlatt> createState() => _PilgerEintragenBlattState();
}

class _PilgerEintragenBlattState extends State<PilgerEintragenBlatt> {
  final _zahl = TextEditingController();
  late double _cm = widget.stand.schrittCm.toDouble();
  String? _meldung;

  @override
  void dispose() {
    _zahl.dispose();
    super.dispose();
  }

  void _fertig() {
    final schritte = int.tryParse(_zahl.text.replaceAll(RegExp(r'[.\s]'), ''));
    if (schritte == null || schritte <= 0) {
      setState(
          () => _meldung = 'Bitte tipp eine Zahl ein, zum Beispiel 6500.');
      return;
    }
    if (schritte > 120000) {
      setState(() => _meldung = 'So viele Schritte schafft kaum jemand an '
          'einem Tag. Schau bitte noch einmal nach.');
      return;
    }
    widget.stand.schrittCm = _cm.round();
    final fehlt = widget.stand.fehltHeute(schritte, DateTime.now());
    if (fehlt < 1) {
      setState(() => _meldung = 'Diese Schritte sind heute schon gezählt.');
      return;
    }
    Navigator.pop(context, fehlt);
  }

  @override
  Widget build(BuildContext context) {
    final heute = widget.stand.meterAm(DateTime.now());
    final meldung = _meldung;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 18, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Deine Schritte von heute', style: ausbauStark),
              const SizedBox(height: 6),
              const Text(
                  'Trag ein, was dein Schrittzähler oder deine Uhr heute '
                  'insgesamt zeigt. Was die App heute schon gezählt hat, '
                  'zieht sie ab.',
                  style: geburtText),
              if (heute > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                      'Heute schon gezählt: ${pilgerStrecke(heute / 1000)}',
                      style: geburtKlein),
                ),
              const SizedBox(height: 12),
              TextField(
                controller: _zahl,
                keyboardType: TextInputType.number,
                maxLength: 8,
                style: const TextStyle(color: Colors.white, fontSize: 20),
                decoration: const InputDecoration(
                  labelText: 'Schritte heute',
                  labelStyle: TextStyle(color: Colors.white70),
                  counterText: '',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => _fertig(),
              ),
              const SizedBox(height: 14),
              Text('Länge deines Schritts: ${_cm.round()} Zentimeter',
                  style: geburtText),
              Slider(
                value: _cm,
                min: 40,
                max: 110,
                divisions: 70,
                activeColor: geburtAkzent,
                label: '${_cm.round()} Zentimeter',
                onChanged: (v) => setState(() => _cm = v),
              ),
              const Text(
                  'Du willst es genau wissen? Geh zehn Schritte und miss die '
                  'Strecke. Geteilt durch zehn ist das dein Schritt.',
                  style: geburtKlein),
              if (meldung != null) AusbauHinweis(meldung),
              const SizedBox(height: 14),
              FilledButton(
                style: ausbauKnopf,
                onPressed: _fertig,
                child: const Text('Auf den Weg bringen'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
