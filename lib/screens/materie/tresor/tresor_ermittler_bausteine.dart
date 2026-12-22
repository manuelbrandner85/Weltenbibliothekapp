// Parts the detective tools of the Tresor share: a clue on paper, a source
// line, an answer button and the buttons that lead into the tools from a file
// or a room.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_ermitteln.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_ermittler_service.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'tresor_bausteine.dart';
import 'tresor_ermitteln_screen.dart';
import 'tresor_geld_screen.dart';
import 'tresor_mappe.dart';
import 'tresor_zeugen_screen.dart';

const tresorTinteTitel = TextStyle(
    color: Color(0xFF6E3F12), fontSize: 17, fontWeight: FontWeight.w700);
const tresorTinteText =
    TextStyle(color: tresorTinte, fontSize: 16, height: 1.5);
const tresorTinteKlein =
    TextStyle(color: tresorTinteLeise, fontSize: 14, height: 1.4);

/// Title and link of a source, in ink on paper or in light on leather.
class TresorQuellenZeile extends StatelessWidget {
  const TresorQuellenZeile(this.titel, this.url,
      {super.key, this.aufPapier = true});
  final String titel;
  final String url;
  final bool aufPapier;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty && titel.isEmpty) return const SizedBox.shrink();
    final farbe = aufPapier ? const Color(0xFF6E3F12) : verborgenGold;
    final text = titel.isEmpty ? 'Quelle öffnen' : titel;
    return Semantics(
      link: url.isNotEmpty,
      label: 'Quelle: $text',
      excludeSemantics: true,
      child: InkWell(
        onTap: url.isEmpty ? null : () => unawaited(oeffneQuelle(context, url)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [
              Icon(Icons.menu_book, size: 18, color: farbe),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Quelle: $text',
                    style: TextStyle(
                        color: farbe,
                        fontSize: 14,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        decoration: url.isEmpty
                            ? TextDecoration.none
                            : TextDecoration.underline,
                        decorationColor: farbe.withValues(alpha: 0.5))),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// A clue on a sheet of paper, slightly askew like a note on a desk.
class TresorSpurKarte extends StatelessWidget {
  const TresorSpurKarte(this.spur, this.nummer, {super.key, this.neu = false});
  final TresorSpur spur;
  final int nummer;

  /// The newest clue lies straight, the older ones a little askew.
  final bool neu;

  @override
  Widget build(BuildContext context) {
    final winkel = neu ? 0.0 : (nummer.isEven ? 0.006 : -0.008);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Transform.rotate(
        angle: winkel,
        child: TresorPapier(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xAA6E3F12)),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text('SPUR $nummer',
                    style: const TextStyle(
                        color: Color(0xFF6E3F12),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                    [spur.art, if (spur.zeit.isNotEmpty) spur.zeit].join(' · '),
                    style: tresorTinteKlein),
              ),
            ]),
            const SizedBox(height: 8),
            Text(spur.titel, style: tresorTinteTitel),
            const SizedBox(height: 4),
            Text(spur.text, style: tresorTinteText),
            TresorQuellenZeile(spur.quelleTitel, spur.quelleUrl),
          ]),
        ),
      ),
    );
  }
}

/// One answer to choose; it shows right or wrong once chosen.
class TresorWahlKnopf extends StatelessWidget {
  const TresorWahlKnopf(this.text,
      {super.key,
      required this.onTap,
      this.gewaehlt = false,
      this.richtig = false,
      this.aufgeloest = false});
  final String text;
  final VoidCallback? onTap;
  final bool gewaehlt;
  final bool richtig;

  /// Answered: the right one turns green, a wrong choice red.
  final bool aufgeloest;

  @override
  Widget build(BuildContext context) {
    final gruen = aufgeloest && richtig;
    final rot = aufgeloest && gewaehlt && !richtig;
    final farbe = gruen
        ? tresorGruen
        : rot
            ? tresorRot
            : Colors.white24;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        label: gruen
            ? 'Richtig: $text'
            : rot
                ? 'Falsch: $text'
                : text,
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: aufgeloest ? null : onTap,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: farbe.withValues(alpha: gruen || rot ? 0.14 : 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: farbe),
            ),
            child: Row(children: [
              Expanded(child: Text(text, style: verborgenText)),
              if (gruen) const Icon(Icons.check_circle, color: tresorGruen),
              if (rot) const Icon(Icons.cancel, color: tresorRot),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Friendly line when something could not be loaded.
class TresorHinweis extends StatelessWidget {
  const TresorHinweis(this.text, {super.key, this.icon = Icons.info_outline});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: verborgenGold),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: verborgenText)),
        ]),
      );
}

/// The ways into the detective tools from a file. Money and knowledge show
/// only when the file has such data.
class TresorErmittlerKnoepfe extends StatefulWidget {
  const TresorErmittlerKnoepfe(this.akte,
      {super.key, this.service, this.ermittler, this.beweise});
  final TresorAkte akte;
  final TresorService? service;
  final TresorErmittlerService? ermittler;

  /// Exhibits given from outside, for preview pictures.
  final List<TresorBeweis>? beweise;

  @override
  State<TresorErmittlerKnoepfe> createState() => _TresorErmittlerKnoepfeState();
}

class _TresorErmittlerKnoepfeState extends State<TresorErmittlerKnoepfe> {
  TresorErmittlerService get _e =>
      widget.ermittler ?? TresorErmittlerService.instance;
  List<TresorBeweis> _beweise = const [];

  @override
  void initState() {
    super.initState();
    final fest = widget.beweise;
    if (fest != null) {
      _beweise = fest;
    } else {
      unawaited(_e.beweise(widget.akte.id).then((b) {
        if (mounted) setState(() => _beweise = b);
      }, onError: (Object _) {}));
    }
  }

  Widget _knopf(IconData icon, String text, VoidCallback onTap) =>
      OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
        icon: Icon(icon, size: 18),
        label: Text(text),
      );

  @override
  Widget build(BuildContext context) {
    final e = widget.akte;
    final s = widget.service;
    final fluesse = [for (final b in _beweise) ...b.fluesse];
    final wissen = [for (final b in _beweise) ...b.wissen];
    return Wrap(spacing: 10, runSpacing: 8, children: [
      _knopf(
          Icons.travel_explore,
          'Selbst ermitteln',
          () => verborgenGeh(
              context,
              TresorErmittelnScreen(e,
                  service: s, ermittler: widget.ermittler))),
      if (e.personen.isNotEmpty)
        _knopf(
            Icons.record_voice_over,
            'Zeugen befragen',
            () => verborgenGeh(
                context,
                TresorZeugenWahlScreen(e.personen,
                    titel: 'Zeugen: ${e.titel}',
                    service: s,
                    ermittler: widget.ermittler))),
      if (fluesse.isNotEmpty)
        _knopf(
            Icons.payments,
            'Geldströme (${fluesse.length})',
            () => verborgenGeh(
                context,
                TresorGeldScreen(
                    titel: 'Geld: ${e.titel}',
                    beweise: _beweise,
                    service: s,
                    ermittler: widget.ermittler))),
      if (wissen.isNotEmpty)
        _knopf(
            Icons.visibility,
            'Wer wusste was wann',
            () => verborgenGeh(
                context,
                TresorWissenScreen(
                    titel: e.titel,
                    beweise: _beweise,
                    service: s,
                    ermittler: widget.ermittler))),
    ]);
  }
}
