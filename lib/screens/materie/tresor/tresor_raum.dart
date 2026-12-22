// The look of the Tresor: leather wall, golden edges, photos of the rooms,
// the rank and the switch for the sounds.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../data/tresor/tresor_look.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_ton.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_gold_rahmen.dart';
import '../../../widgets/wb/wb_remote_picture.dart';

/// Dark leather with a golden edge under the title. Lies behind every page
/// of the Tresor.
const tresorGrund = TresorGrund();

class TresorGrund extends StatelessWidget {
  const TresorGrund({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Stack(fit: StackFit.expand, children: [
          TresorFlaechenBild(tresorBild('leder')),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x99000000), Color(0xCC060504)],
              ),
            ),
          ),
          const Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              height: 2,
              width: double.infinity,
              child: DecoratedBox(
                  decoration: BoxDecoration(gradient: wbGoldVerlauf)),
            ),
          ),
        ]),
      );
}

/// Puts the leather wall behind a page that is not a list.
class TresorWand extends StatelessWidget {
  const TresorWand({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        tresorGrund,
        Theme(data: wbGoldThema(context), child: child),
      ]);
}

/// A picture that fills its box; dark leather tone until it is there.
class TresorFlaechenBild extends StatelessWidget {
  const TresorFlaechenBild(this.bild,
      {super.key, this.alignment = Alignment.center});
  final String bild;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => WBRemotePicture(
        bild,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        alignment: alignment,
        fallback: const ColoredBox(color: Color(0xFF1A130C)),
      );
}

/// Golden button, the one main action of a page.
class TresorGoldKnopf extends StatelessWidget {
  const TresorGoldKnopf(this.icon, this.text, {super.key, required this.onTap});
  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          backgroundColor: const Color(0xFFE7C15A),
          foregroundColor: const Color(0xFF1C1405),
          disabledBackgroundColor: const Color(0xFF5B4C25),
          disabledForegroundColor: const Color(0xFFE9DDBB),
        ),
        icon: Icon(icon, size: 20),
        label: Text(text,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      );
}

/// Photo of a room with its name, in a golden frame.
class TresorRaumKarte extends StatelessWidget {
  const TresorRaumKarte(
      {super.key,
      required this.rubrik,
      required this.satz,
      this.raum,
      this.hoehe = 168,
      this.onTap});
  final String rubrik;

  /// Section whose photo shows, when [rubrik] is another text.
  final String? raum;
  final String satz;
  final double hoehe;

  /// Without a tap it is the head of the room itself.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final karte = WBGoldRahmen(
      radius: 14,
      breite: 2,
      child: SizedBox(
        height: hoehe * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6),
        width: double.infinity,
        child: Stack(fit: StackFit.expand, children: [
          TresorFlaechenBild(tresorRaumBild(raum ?? rubrik)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x00000000),
                  Color(0x66000000),
                  Color(0xE6000000)
                ],
                stops: [0.3, 0.6, 1],
              ),
            ),
          ),
          Positioned(
            left: 14,
            right: 12,
            bottom: 12,
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(rubrik,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: verborgenName.copyWith(
                            fontSize: 18, color: const Color(0xFFF6DE96))),
                    const SizedBox(height: 2),
                    Text(satz,
                        style: verborgenSub.copyWith(
                            color: const Color(0xFFE2DDD2))),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(Icons.chevron_right_rounded,
                    color: Color(0xFFF6DE96)),
            ]),
          ),
          if (onTap != null)
            Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: onTap),
            ),
        ]),
      ),
    );
    return onTap == null
        ? karte
        : MergeSemantics(child: Semantics(button: true, child: karte));
  }
}

/// The rank of the person and the way to the next one.
class TresorRangKarte extends StatelessWidget {
  const TresorRangKarte(this.stand, {super.key});
  final TresorFortschritt stand;

  @override
  Widget build(BuildContext context) {
    final p = stand.punkte;
    final rang = tresorRangFuer(p);
    final naechster = tresorNaechsterRang(p);
    return Semantics(
      button: true,
      child: Material(
        color: const Color(0x33000000),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0x66EBBE3A)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => unawaited(_alle(context)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              const Icon(Icons.military_tech, color: verborgenGold, size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Dein Rang: ${rang.name}', style: verborgenName),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: tresorRangAnteil(p),
                        minHeight: 6,
                        color: verborgenGold,
                        backgroundColor: const Color(0x33FFFFFF),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                        naechster == null
                            ? rang.satz
                            : 'Akten gelesen: ${stand.gelesen.length} · '
                                'Ermittelt: ${stand.ermittelt.length} · '
                                'Fälle gelöst: ${stand.geloest.length}\n'
                                'Noch ${naechster.ab - p} bis „${naechster.name}“.',
                        style: verborgenSub),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Future<void> _alle(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        backgroundColor: const Color(0xFF15120E),
        isScrollControlled: true,
        builder: (c) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Die Ränge des Tresors',
                    style: verborgenName.copyWith(
                        fontSize: 18, color: verborgenGold)),
                const SizedBox(height: 6),
                const Text(
                    'Eine gelesene Akte zählt 1 Punkt, eine eigene Ermittlung 2, '
                    'ein gelöster Fall 3.',
                    style: verborgenSub),
                for (final r in tresorRaenge)
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                              stand.punkte >= r.ab
                                  ? Icons.check_circle
                                  : Icons.lock_outline_rounded,
                              size: 22,
                              color: stand.punkte >= r.ab
                                  ? verborgenGold
                                  : Colors.white54),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${r.name} · ab ${r.ab}',
                                      style: verborgenName),
                                  Text(r.satz, style: verborgenSub),
                                ]),
                          ),
                        ]),
                  ),
              ],
            ),
          ),
        ),
      );
}

/// Switches the quiet sounds of door and paper.
class TresorTonKnopf extends StatefulWidget {
  const TresorTonKnopf({super.key});

  @override
  State<TresorTonKnopf> createState() => _TresorTonKnopfState();
}

class _TresorTonKnopfState extends State<TresorTonKnopf> {
  final _ton = TresorTonService.instance;

  @override
  void initState() {
    super.initState();
    unawaited(_ton.laden());
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: _ton.an,
        builder: (_, an, __) => IconButton(
          tooltip: an ? 'Geräusche ausschalten' : 'Geräusche einschalten',
          style: IconButton.styleFrom(backgroundColor: const Color(0x80000000)),
          onPressed: () async {
            await _ton.schalten(!an);
            if (!an) await _ton.spiele(TresorTon.papier);
          },
          icon: Icon(an ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: const Color(0xFFF6DE96)),
        ),
      );
}

/// Entry of the week on the start of the Tresor.
class TresorWochenKarte extends StatelessWidget {
  const TresorWochenKarte(this.akte, {super.key, required this.onTap});
  final TresorAkte akte;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TresorRaumKarte(
        rubrik: akte.titel,
        raum: akte.rubrik,
        satz: 'Akte der Woche · ${akte.rubrik}',
        hoehe: 190,
        onTap: onTap,
      );
}
