// One case: claim, course, papers, both versions, own check, money, sources.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/heilmethoden_modell.dart';
import '../../../services/energie/heilmethoden_speicher.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart' show AktenBildKarte;
import '../verborgene_lehren/lehr_bausteine.dart';
import 'heilmethoden_screen.dart' show HeilArztKasten;
import 'reiki_sitzung_screen.dart' show UebungsWahl;

class HeilFallScreen extends StatefulWidget {
  const HeilFallScreen({super.key, required this.fall});

  final HeilFall fall;

  @override
  State<HeilFallScreen> createState() => _HeilFallScreenState();
}

class _HeilFallScreenState extends State<HeilFallScreen> {
  HeilStand _stand = const HeilStand();

  HeilFall get _f => widget.fall;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final alle = await HeilSpeicher.lade();
    if (mounted) setState(() => _stand = alle[_f.id] ?? const HeilStand());
  }

  Future<void> _setze(HeilStand neu) async {
    setState(() => _stand = neu);
    bool ok;
    try {
      ok = await HeilSpeicher.sichere(_f.id, neu);
    } catch (_) {
      ok = false;
    }
    if (ok || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Deine Antwort ließ sich nicht aufheben. Versuch es '
            'gleich noch einmal.')));
  }

  @override
  Widget build(BuildContext context) {
    final f = _f;
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.ursprung,
        title: f.name,
        children: [
          Text(f.wann, style: const TextStyle(color: lehrGold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(f.titel,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (f.warnung.isNotEmpty) ...[
            _Warnung(f.warnung),
            const SizedBox(height: 14),
          ],
          Text(f.kurz, style: lehrText),
          if (f.bild != null) ...[
            const SizedBox(height: 14),
            AktenBildKarte(WBWorld.ursprung, f.bild!),
          ],
          const WissenTitel('Was behauptet wurde'),
          Text(f.behauptung, style: lehrText),
          const WissenTitel('Wer das heute noch sagt'),
          Text(f.heute, style: lehrText),
          const WissenTitel('Was geschah'),
          for (final s in f.ablauf)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.wann,
                      style: const TextStyle(color: lehrGold, fontSize: 15)),
                  Text(s.text, style: lehrText),
                ],
              ),
            ),
          const WissenTitel('Die Papiere'),
          for (final d in f.dokumente)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: HeilDokumentKarte(d),
            ),
          const WissenTitel('Zwei Versionen'),
          HeilVersionen(andere: f.andere, offiziell: f.offiziell),
          const WissenTitel('Prüf selbst'),
          ..._pruefung(),
          const WissenTitel('Der Weg des Geldes'),
          Text(f.geld, style: lehrText),
          const WissenTitel('Was offen ist'),
          for (final o in f.offen)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(o, style: lehrText),
            ),
          const SizedBox(height: 10),
          SpiritForYou(
            meaning: f.heisst,
            today: f.tun,
            question: f.frage,
            source: 'Unterdrückte Heilmethoden: ${f.name}',
          ),
          const SizedBox(height: 14),
          const HeilArztKasten(),
          if (f.wege.isNotEmpty) ...[
            const WissenTitel('Hier geht es in der App weiter'),
            for (final w in f.wege) LehrWeg(w.text, w.ziel),
          ],
          const WissenTitel('Quellen'),
          for (final q in f.quellen) QuelleLink(q.name, q.url),
        ],
      ),
    );
  }

  List<Widget> _pruefung() => [
        const Text(
          'Fünf Fragen, bei jedem Fall dieselben. Was vermutest du nach dem, '
          'was du gelesen hast? Danach siehst du, was die Quellen sagen.',
          style: lehrText,
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < heilFragen.length; i++) ...[
          UebungsWahl<HeilAntwort?>(
            frage: heilFragen[i].text,
            antworten: {for (final a in HeilAntwort.values) a: a.label},
            gewaehlt: _stand.antworten[i],
            // A guess is a guess: it stays as it was made.
            onWahl: (a) {
              if (a != null && !_stand.antworten.containsKey(i)) {
                unawaited(_setze(_stand.mitAntwort(i, a)));
              }
            },
          ),
          if (_stand.antworten.containsKey(i))
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Text(
                'Die Quellen sagen: ${_f.befunde[i].antwort.label}. '
                '${_f.befunde[i].text}',
                style: lehrText,
              ),
            ),
        ],
        if (_stand.fertig) ...[
          Text(
            'Bei ${_stand.treffer(_f)} von ${heilFragen.length} Fragen lagst '
            'du wie die Quellen.',
            style: lehrOriginal,
          ),
          const SizedBox(height: 12),
          UebungsWahl<HeilUrteil?>(
            frage: 'Und was hältst du jetzt davon?',
            antworten: {for (final u in HeilUrteil.values) u: u.label},
            gewaehlt: _stand.urteil,
            onWahl: (u) {
              if (u != null) unawaited(_setze(_stand.mitUrteil(u)));
            },
          ),
          if (_stand.urteil != null)
            const Text(
                'Dein Urteil ist auf diesem Handy gespeichert. Du kannst es '
                'jederzeit ändern.',
                style: lehrSoft),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                  foregroundColor: Colors.white70,
                  minimumSize: const Size(48, 48),
                  padding: EdgeInsets.zero),
              onPressed: () => unawaited(_setze(const HeilStand())),
              child: const Text('Die Fragen neu beantworten'),
            ),
          ),
        ],
      ];
}

/// Both versions side by side, one below the other on a narrow phone or with
/// large letters.
class HeilVersionen extends StatelessWidget {
  const HeilVersionen(
      {super.key, required this.andere, required this.offiziell});

  final String andere;
  final String offiziell;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final a = _Version('Die andere Version', andere);
        final b = _Version('Die offizielle Version', offiziell);
        final eng = c.maxWidth < MediaQuery.textScalerOf(context).scale(520);
        if (eng) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [a, const SizedBox(height: 12), b],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: a),
            const SizedBox(width: 12),
            Expanded(child: b),
          ],
        );
      });
}

class _Version extends StatelessWidget {
  const _Version(this.titel, this.text);
  final String titel;
  final String text;

  @override
  Widget build(BuildContext context) => LehrKasten(titel: titel, text: text);
}

class _Warnung extends StatelessWidget {
  const _Warnung(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF2A1512),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD9775F)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Vorsicht',
                style: TextStyle(
                    color: Color(0xFFF0A28C),
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(text, style: lehrText.copyWith(color: Colors.white)),
          ],
        ),
      );
}

/// A paper with its picture, the words in it and the way to the original.
class HeilDokumentKarte extends StatelessWidget {
  const HeilDokumentKarte(this.d, {super.key});
  final HeilDokument d;

  @override
  Widget build(BuildContext context) => WBPanel(
        world: WBWorld.ursprung,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(d.titel,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(d.text, style: lehrText),
            if (d.bild != null) ...[
              const SizedBox(height: 12),
              AktenBildKarte(WBWorld.ursprung, d.bild!),
            ],
            if (d.zitat.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('„${d.deutsch.isEmpty ? d.zitat : d.deutsch}“',
                  style: lehrOriginal),
            ],
            if (d.deutsch.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('„${d.zitat}“',
                  style: lehrText.copyWith(fontStyle: FontStyle.italic)),
              const SizedBox(height: 4),
              const Text('Für die App ins Deutsche übertragen.',
                  style: lehrSoft),
            ],
            const SizedBox(height: 6),
            if (d.fund != null)
              OriginalKnopf.fund(d.fund!, satz: d.zitat)
            else
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                      foregroundColor: lehrGold,
                      minimumSize: const Size(48, 48),
                      padding: EdgeInsets.zero),
                  onPressed: () => oeffneQuelle(context, d.url),
                  child: const Text('Original öffnen',
                      style: TextStyle(fontSize: 15)),
                ),
              ),
          ],
        ),
      );
}
