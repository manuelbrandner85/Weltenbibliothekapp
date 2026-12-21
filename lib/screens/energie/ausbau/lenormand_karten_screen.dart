// The Lenormand cards one by one, two cards read together, and the history of
// the deck. Also the card picture used by the spreads.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/lenormand.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_remote_picture.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';

/// Height of a card by its width, as on the old sheet.
const lenormandSeiten = 720 / 520;

/// The original card from about 1799. Without internet its number and name.
class LenormandBild extends StatelessWidget {
  const LenormandBild(this.nr, {super.key, required this.breite});

  final int nr;
  final double breite;

  @override
  Widget build(BuildContext context) {
    final k = lenormandKarte(nr);
    final hoehe = breite * lenormandSeiten;
    return ClipRRect(
      borderRadius: BorderRadius.circular(breite * 0.045),
      child: WBRemotePicture(
        k.bild,
        width: breite,
        height: hoehe,
        fit: BoxFit.cover,
        semanticLabel: 'Karte ${k.nr}, ${k.name}',
        fallback: Container(
          width: breite,
          height: hoehe,
          color: const Color(0xFFE3DAC2),
          padding: EdgeInsets.all(breite * 0.08),
          alignment: Alignment.center,
          child: FittedBox(
            child: Text('${k.nr}\n${k.name}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Color(0xFF3A2E22), fontSize: 18, height: 1.2)),
          ),
        ),
      ),
    );
  }
}

/// All 36 cards.
class LenormandKartenScreen extends StatelessWidget {
  const LenormandKartenScreen({super.key});

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Alle 36 Karten',
          children: [
            const Text('Tippe auf eine Karte und lies, wofür sie steht.',
                style: geburtText),
            const SizedBox(height: 14),
            LayoutBuilder(builder: (context, c) {
              final spalten = (c.maxWidth / 112).floor().clamp(2, 6);
              final breite = (c.maxWidth - (spalten - 1) * 12) / spalten;
              return Wrap(
                spacing: 12,
                runSpacing: 16,
                children: [
                  for (final k in lenormandKarten)
                    SizedBox(
                      width: breite,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => Navigator.push<void>(
                            context,
                            MaterialPageRoute<void>(
                                builder: (_) => LenormandKarteScreen(k.nr))),
                        child: Column(children: [
                          LenormandBild(k.nr, breite: breite),
                          const SizedBox(height: 6),
                          ExcludeSemantics(
                            child: Text('${k.nr} ${k.name}',
                                textAlign: TextAlign.center,
                                style: geburtKlein),
                          ),
                        ]),
                      ),
                    ),
                ],
              );
            }),
            const SizedBox(height: 18),
            const QuelleLink(lenormandBildnachweis, lenormandBildquelle),
          ],
        ),
      );
}

/// One card with its meaning, its house and pairs with every other card.
class LenormandKarteScreen extends StatefulWidget {
  const LenormandKarteScreen(this.nr, {super.key, this.zweite});

  final int nr;

  /// The second card of a pair, chosen from the start.
  final int? zweite;

  @override
  State<LenormandKarteScreen> createState() => _LenormandKarteScreenState();
}

class _LenormandKarteScreenState extends State<LenormandKarteScreen> {
  late int? _zweite = widget.zweite;

  @override
  Widget build(BuildContext context) {
    final k = lenormandKarte(widget.nr);
    final z = _zweite;
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: k.name,
        children: [
          Center(child: LenormandBild(k.nr, breite: 220)),
          const SizedBox(height: 16),
          ZeichenKarte(titel: 'Karte ${k.nr}', wert: k.name, children: [
            Text(k.kern, style: geburtText.copyWith(color: geburtAkzent)),
            Text(k.text, style: geburtText),
            ZeichenZeile('Spielkarte', k.blatt),
            ZeichenZeile('Als Haus', k.haus),
          ]),
          const WissenTitel('Mit einer zweiten Karte'),
          const Text(
              'Liegen zwei Karten nebeneinander, nennt die erste das Thema, '
              'und die zweite sagt etwas dazu. Welche Karte liegt daneben?',
              style: geburtText),
          const SizedBox(height: 10),
          DropdownButtonFormField<int>(
            initialValue: z,
            isExpanded: true,
            dropdownColor: const Color(0xFF1B1622),
            style: geburtText,
            decoration: InputDecoration(
              hintText: 'Zweite Karte wählen',
              hintStyle: const TextStyle(color: Colors.white70),
              filled: true,
              fillColor: const Color(0xFF15161A),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: [
              for (final a in lenormandKarten)
                if (a.nr != k.nr)
                  DropdownMenuItem(
                      value: a.nr, child: Text('${a.nr} ${a.name}')),
            ],
            onChanged: (n) => setState(() => _zweite = n),
          ),
          if (z != null) ...[
            const SizedBox(height: 14),
            LenormandPaarKarte(k.nr, z),
            LenormandPaarKarte(z, k.nr),
          ],
          const SizedBox(height: 8),
          SpiritForYou(
            meaning: 'Die Karte lenkt deinen Blick auf ein Thema: ${k.kern}. '
                'Was sie für dich bedeutet, entscheidest du.',
            today: k.heute,
          ),
          const SizedBox(height: 10),
          for (final q in lenormandQuellen.entries) QuelleLink(q.key, q.value),
        ],
      ),
    );
  }
}

/// Two cards next to each other and what they say together.
class LenormandPaarKarte extends StatelessWidget {
  const LenormandPaarKarte(this.erste, this.zweite, {super.key});
  final int erste;
  final int zweite;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: WBPanel(
          world: WBWorld.energie,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            LenormandBild(erste, breite: 48),
            const SizedBox(width: 6),
            LenormandBild(zweite, breite: 48),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      '${lenormandKarte(erste).name} und '
                      '${lenormandKarte(zweite).name}',
                      style: geburtKlein.copyWith(color: geburtAkzent)),
                  const SizedBox(height: 4),
                  Text(lenormandPaar(erste, zweite), style: geburtText),
                ],
              ),
            ),
          ]),
        ),
      );
}

/// Where the cards come from, with sources.
class LenormandGeschichteScreen extends StatelessWidget {
  const LenormandGeschichteScreen({super.key});

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Woher die Karten kommen',
          children: [
            LayoutBuilder(builder: (context, c) {
              final b = ((c.maxWidth - 20) / 3).clamp(60.0, 150.0);
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final n in const [35, 1, 31]) LenormandBild(n, breite: b)
                ],
              );
            }),
            const SizedBox(height: 14),
            const Text(
                'Die Bilder in diesem Werkzeug sind die Originale: Kupferstiche, '
                'mit der Hand ausgemalt, aus einem Würfelspiel um 1799. Es war '
                'zum Vergnügen gedacht.',
                style: geburtText),
            const SizedBox(height: 18),
            for (var i = 0; i < lenormandGeschichte.length; i++)
              ZeitPunktZeile(
                label: lenormandGeschichte[i].wann,
                text: lenormandGeschichte[i].text,
                quelle: lenormandGeschichte[i].quelle,
                url: lenormandGeschichte[i].url,
                accent: geburtAkzent,
                last: i == lenormandGeschichte.length - 1,
              ),
            const SizedBox(height: 6),
            const OffenHinweis(
                'Dass Karten die Zukunft zeigen, ist nicht belegt. Sie können '
                'dir aber helfen, eine Sache von einer neuen Seite zu sehen.'),
            const SizedBox(height: 10),
            const QuelleLink(lenormandBildnachweis, lenormandBildquelle),
          ],
        ),
      );
}
