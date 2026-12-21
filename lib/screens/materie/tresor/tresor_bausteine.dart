// Parts the Tresor pages share: the traffic light of evidence, rows of
// entries, the follow button and the tiles of the tools.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_interaktiv.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/welten/wissen_bausteine.dart';

const tresorRot = Color(0xFFE57373);

/// Files whose account the authorities dispute.
const tresorBlau = Color(0xFF9DB8D2);
const tresorGelb = Color(0xFFE6B450);
const tresorGruen = Color(0xFF81C784);
const tresorFlaeche = Color(0xFF15120E);

Color tresorBelegFarbe(String beleg) => switch (beleg) {
      'faelschung' => tresorRot,
      'widerlegt' => tresorBlau,
      'umstritten' => tresorGelb,
      _ => tresorGruen,
    };

void tresorMeldung(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// Sheet with the traffic light: what the colour means and every source.
Future<void> zeigeTresorAmpel(BuildContext context, TresorAkte e) {
  final a = tresorAmpel(e);
  final farbe = tresorBelegFarbe(a.stufe);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: tresorFlaeche,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              TresorAmpelPunkt(a.stufe, groesse: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(a.titel,
                    style: verborgenName.copyWith(color: farbe, fontSize: 18)),
              ),
            ]),
            const SizedBox(height: 10),
            Text(a.satz, style: verborgenText),
            const SizedBox(height: 8),
            for (final q in a.quellen)
              VerborgenZeile(
                titel: q.titel,
                satz: Uri.tryParse(q.url)?.host ?? '',
                draussen: true,
                onTap: () => oeffneQuelle(c, q.url),
              ),
          ],
        ),
      ),
    ),
  );
}

/// The coloured dot of the traffic light.
class TresorAmpelPunkt extends StatelessWidget {
  const TresorAmpelPunkt(this.stufe, {super.key, this.groesse = 12});
  final String stufe;
  final double groesse;

  @override
  Widget build(BuildContext context) => Container(
        width: groesse,
        height: groesse,
        decoration: BoxDecoration(
          color: tresorBelegFarbe(stufe),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: tresorBelegFarbe(stufe).withValues(alpha: 0.5),
                blurRadius: 6),
          ],
        ),
      );
}

/// Row of one entry: the light (tap shows the sources), title and line.
class TresorAkteZeile extends StatelessWidget {
  const TresorAkteZeile(this.akte,
      {super.key, required this.onTap, this.oben, this.gelesen = false});
  final TresorAkte akte;
  final VoidCallback onTap;

  /// Small line above the title, for example the date in the timeline.
  final String? oben;

  /// The person has opened it before.
  final bool gelesen;

  @override
  Widget build(BuildContext context) {
    final e = akte;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x1FFFFFFF))),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(
          button: true,
          label: '${tresorBelege[e.beleg] ?? e.beleg}, Quellen zeigen',
          child: InkWell(
            onTap: () => unawaited(zeigeTresorAmpel(context, e)),
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 44,
              height: 56,
              child: Center(child: TresorAmpelPunkt(e.beleg)),
            ),
          ),
        ),
        Expanded(
          child: Semantics(
            button: true,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 13),
                child: Row(children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (oben != null)
                          Text(oben!,
                              style: verborgenSub.copyWith(
                                  color: verborgenGold,
                                  fontWeight: FontWeight.w600)),
                        Text(e.titel, style: verborgenName),
                        const SizedBox(height: 3),
                        Text('${e.kopfzeile}\n${e.kurz}', style: verborgenSub),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  gelesen
                      ? const Icon(Icons.done_all,
                          size: 19,
                          color: verborgenGold,
                          semanticLabel: 'Gelesen')
                      : const Icon(Icons.chevron_right_rounded,
                          size: 19, color: Colors.white54),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Bell to follow a topic. With [an] fixed it shows a preview and stays
/// off the network.
class TresorFolgenKnopf extends StatefulWidget {
  const TresorFolgenKnopf(this.thema,
      {super.key, this.service, this.an, this.mitText = false});
  final String thema;
  final TresorService? service;
  final bool? an;
  final bool mitText;

  @override
  State<TresorFolgenKnopf> createState() => _TresorFolgenKnopfState();
}

/// Topics followed, read once for all bells on the screen.
Future<Set<String>>? _themenGemerkt;

class _TresorFolgenKnopfState extends State<TresorFolgenKnopf> {
  TresorService get _service => widget.service ?? TresorService.instance;
  bool? _an;
  bool _laeuft = false;

  @override
  void initState() {
    super.initState();
    _an = widget.an;
    if (_an == null) unawaited(_laden());
  }

  Future<void> _laden() async {
    try {
      final t = await (_themenGemerkt ??= _service.themen());
      if (mounted) setState(() => _an = t.contains(widget.thema));
    } on TresorFehler {
      _themenGemerkt = null;
      if (mounted) setState(() => _an = false);
    }
  }

  Future<void> _umschalten() async {
    final an = _an ?? false;
    if (widget.an != null) {
      setState(() => _an = !an);
      return;
    }
    setState(() => _laeuft = true);
    try {
      if (an) {
        await _service.entfolgen(widget.thema);
      } else {
        await _service.folgen(widget.thema);
      }
      _themenGemerkt = null;
      if (!mounted) return;
      setState(() => _an = !an);
      tresorMeldung(
          context,
          an
              ? 'Du bekommst keine Hinweise mehr zu „${tresorThemaName(widget.thema)}“.'
              : 'Du bekommst einen Hinweis, sobald es Neues zu „${tresorThemaName(widget.thema)}“ gibt.');
    } on TresorFehler catch (e) {
      if (mounted) tresorMeldung(context, e.text);
    } finally {
      if (mounted) setState(() => _laeuft = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final an = _an ?? false;
    final name = tresorThemaName(widget.thema);
    final icon = Icon(
        an
            ? Icons.notifications_active_rounded
            : Icons.notifications_none_rounded,
        color: an ? verborgenGold : Colors.white70);
    final tap = _an == null || _laeuft ? null : () => unawaited(_umschalten());
    if (widget.mitText) {
      return OutlinedButton.icon(
        onPressed: tap,
        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
        icon: icon,
        label: Text(an ? 'Du folgst diesem Thema' : 'Thema folgen'),
      );
    }
    return IconButton(
      onPressed: tap,
      tooltip: an ? '$name nicht mehr folgen' : '$name folgen',
      icon: icon,
    );
  }
}

/// One tool on the start of the Tresor.
class TresorWerkzeug extends StatelessWidget {
  const TresorWerkzeug(this.icon, this.titel, this.satz,
      {super.key, required this.onTap});
  final IconData icon;
  final String titel;
  final String satz;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: Material(
          color: const Color(0xB3120D08),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 96),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0x80EBBE3A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // A warm light behind the symbol, some objects are dark.
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle, color: Color(0x4DEBBE3A)),
                    child: Icon(icon, color: verborgenGold, size: 26),
                  ),
                  const SizedBox(height: 8),
                  Text(titel, style: verborgenName.copyWith(fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(satz,
                      style: verborgenSub.copyWith(fontSize: 13),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ),
        ),
      );
}

/// Title in gold over a group.
class TresorTitel extends StatelessWidget {
  const TresorTitel(this.text, {super.key, this.oben = 22});
  final String text;
  final double oben;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: oben, bottom: 4),
        child: Text(text,
            style: verborgenName.copyWith(color: verborgenGold, fontSize: 18)),
      );
}

const tresorLaden = Padding(
  padding: EdgeInsets.symmetric(vertical: 40),
  child: Center(child: CircularProgressIndicator()),
);
