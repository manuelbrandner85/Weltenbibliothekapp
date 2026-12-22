// "Pilgerwege von zu Hause": real steps bring the person forward on one of
// five real pilgrim ways, with stations, stories, stamps and a map.

import 'dart:async';

import '../../../data/energie/pilgerweg_modell.dart';
import '../../../data/energie/pilgerweg_wege.dart';
import '../../../services/energie/pilgerweg_stand.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_material.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_remote_picture.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'kraftort_heute_teile_screen.dart';
import 'pilgerweg_station_screen.dart';
import 'pilgerweg_weg_screen.dart';

class PilgerwegScreen extends StatefulWidget {
  const PilgerwegScreen({super.key, this.stand});

  /// Fixed state instead of the stored one.
  final PilgerStand? stand;

  @override
  State<PilgerwegScreen> createState() => _PilgerwegScreenState();
}

class _PilgerwegScreenState extends State<PilgerwegScreen> {
  PilgerStand? _stand;
  bool _fehler = false;

  @override
  void initState() {
    super.initState();
    _stand = widget.stand;
    if (_stand == null) unawaited(_laden());
  }

  Future<void> _laden() async {
    if (_fehler) setState(() => _fehler = false);
    try {
      final stand = await PilgerStand.laden();
      if (mounted) setState(() => _stand = stand);
    } catch (e) {
      debugPrint('Pilgerweg: $e');
      if (mounted) setState(() => _fehler = true);
    }
  }

  Future<void> _oeffnen(PilgerWeg weg, PilgerStand stand) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => PilgerWegScreen(weg: weg, stand: stand)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final stand = _stand;
    final aktiv = [
      for (final w in pilgerWege)
        if (w.id == stand?.aktiv) w,
    ];
    return AusbauSeite(
      titel: 'Pilgerwege von zu Hause',
      children: [
        const AusbauFoto('pilgerweg',
            label: 'Ein Pilgerpfad durch weite Hügel im Morgenlicht'),
        const SizedBox(height: 16),
        const Text(
            'Du gehst vor deiner Haustür, und auf der Karte kommst du nach '
            'Santiago, nach Rom oder um den Kailash. Kilometer für '
            'Kilometer, in deinem Tempo. An jeder Station warten eine '
            'Geschichte und ein Stempel.',
            style: geburtText),
        const SizedBox(height: 18),
        if (_fehler)
          WissenFehler('Dein Pilgerpass ließ sich nicht öffnen.',
              onRetry: () => unawaited(_laden()))
        else if (stand == null)
          const WissenLaden('Ich öffne deinen Pilgerpass …')
        else ...[
          for (final w in aktiv) ...[
            const Text('Dein Weg', style: ausbauStark),
            const SizedBox(height: 8),
            _karte(w, stand),
            const SizedBox(height: 20),
          ],
          Text(aktiv.isEmpty ? 'Such dir einen Weg aus' : 'Andere Wege',
              style: ausbauStark),
          const SizedBox(height: 8),
          for (final w in pilgerWege)
            if (!aktiv.contains(w)) _karte(w, stand),
          const SizedBox(height: 8),
          _fuerDich(aktiv.isEmpty ? null : aktiv.first, stand),
        ],
      ],
    );
  }

  Widget _fuerDich(PilgerWeg? weg, PilgerStand stand) {
    if (weg == null) {
      return const SpiritForYou(
        meaning: 'Pilgern heißt: Du gehst mit einer Frage los und lässt sie '
            'unterwegs arbeiten. Das geht auch vor deiner Haustür.',
        today: 'Such dir einen Weg aus und geh heute eine kleine Runde, '
            'ohne Ziel und ohne Eile.',
        question: 'Mit welcher Frage würdest du losgehen?',
        source: 'Pilgerwege von zu Hause',
      );
    }
    final km = stand.km(weg.id);
    final rest = (weg.km - km).clamp(0, weg.km);
    return SpiritForYou(
      meaning: km > 0
          ? 'Du bist auf dem ${weg.name} schon ${km.round()} Kilometer '
              'gegangen. Jeder Schritt zählt, auch der kleine.'
          : 'Du hast den ${weg.name} gewählt. ${weg.kurz}',
      today: rest > 0
          ? 'Geh heute ein Stück, egal wie kurz. Bis zum Ziel sind es noch '
              '${rest.round()} Kilometer.'
          : 'Du bist angekommen. Geh heute eine Runde und denk an das, was '
              'du unterwegs gelernt hast.',
      question: 'Was nimmst du von deinem Weg mit in den Alltag?',
      source: 'Pilgerwege von zu Hause',
    );
  }

  Widget _karte(PilgerWeg w, PilgerStand stand) {
    final km = stand.km(w.id);
    final bild = w.stationen.lastWhere((s) => s.bild != null).bild;
    final ziele = stand.ziele[w.id]?.length ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: WBPanel(
        world: WBWorld.energie,
        padding: EdgeInsets.zero,
        onTap: () => unawaited(_oeffnen(w, stand)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (bild != null)
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: LayoutBuilder(
                  builder: (context, c) => WBRemotePicture(
                    'pages:${bild.datei}',
                    width: c.maxWidth,
                    height: c.maxWidth * 9 / 16,
                    fit: BoxFit.cover,
                    semanticLabel: bild.text,
                    fallback: SizedBox(
                        width: c.maxWidth, height: c.maxWidth * 9 / 16),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(w.name, style: ausbauStark.copyWith(fontSize: 20)),
                  Text('${w.unter}, ${w.km.round()} Kilometer',
                      style: geburtKlein),
                  const SizedBox(height: 6),
                  Text(w.kurz, style: geburtText),
                  if (km > 0) ...[
                    const SizedBox(height: 12),
                    PilgerFortschritt(km: km, ganz: w.km),
                  ],
                  if (ziele > 0) ...[
                    const SizedBox(height: 6),
                    Text(
                        ziele == 1
                            ? 'Einmal bis ans Ziel gegangen'
                            : '$ziele Mal bis ans Ziel gegangen',
                        style: geburtKlein),
                  ],
                  if (bild != null) ...[
                    const SizedBox(height: 6),
                    Text('Foto: ${bild.herkunft}', style: geburtKlein),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
