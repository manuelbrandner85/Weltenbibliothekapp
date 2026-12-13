// Body language: signs with a picture, what they can mean and what they do not
// prove, the same signs in other countries, and a small picture quiz.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/vorhang/koerpersprache.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/wb_section_header.dart';
import '../../../widgets/welten/ki_bild.dart';
import '../../../widgets/welten/pages_bild.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import '../vorhang_lesson_screen.dart';

const _gold = Color(0xFFEBBE3A);
const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const _leise = TextStyle(color: Colors.white70, fontSize: 15, height: 1.5);

void _geh(BuildContext context, Widget seite) =>
    Navigator.push<void>(context, MaterialPageRoute(builder: (_) => seite));

class KoerperspracheDecoderScreen extends StatefulWidget {
  const KoerperspracheDecoderScreen({super.key});

  @override
  State<KoerperspracheDecoderScreen> createState() =>
      _KoerperspracheDecoderScreenState();
}

class _KoerperspracheDecoderScreenState
    extends State<KoerperspracheDecoderScreen> {
  String _frage = '';

  Iterable<KoerperZeichen> get _treffer {
    final q = _frage.trim().toLowerCase();
    return koerperZeichen.where((z) => '${z.name} ${z.gruppe} ${z.kurz} '
            '${z.kann.join(' ')}'
        .toLowerCase()
        .contains(q));
  }

  @override
  Widget build(BuildContext context) {
    final treffer = _treffer.toList();
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Körpersprache',
      children: [
        const Text(
            'Tippe auf ein Zeichen und sieh, was es bedeuten kann. Ein Zeichen '
            'allein beweist nichts. Aber es hilft dir, gute Fragen zu stellen.',
            style: _leise),
        const SizedBox(height: 14),
        WBLinkRow(
          accent: _gold,
          link: WBTodayLink(
            icon: Icons.quiz,
            label: 'Echtes oder gestelltes Lächeln?',
            sub: 'Ein kleines Quiz mit Fotos von früher',
            onTap: () => _geh(context, const GesichterQuizScreen()),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          style: const TextStyle(color: Colors.white, fontSize: 16),
          cursorColor: _gold,
          onChanged: (v) => setState(() => _frage = v),
          decoration: InputDecoration(
            hintText: 'Zeichen suchen',
            hintStyle: const TextStyle(color: Colors.white54),
            prefixIcon: const Icon(Icons.search, color: _gold),
            filled: true,
            fillColor: const Color(0xFF15161A),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        if (treffer.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 20),
            child: Text(
                'Dazu gibt es hier kein Zeichen. Versuch ein anderes '
                'Wort, zum Beispiel „Hände“.',
                style: _text),
          ),
        for (final g in koerperGruppen)
          if (treffer.any((z) => z.gruppe == g)) ...[
            const SizedBox(height: 22),
            WbSectionHeader(label: g),
            for (final z in treffer)
              if (z.gruppe == g) _Zeile(z),
          ],
        if (_frage.trim().isEmpty) ...[
          const SizedBox(height: 26),
          const WbSectionHeader(label: 'In anderen Ländern'),
          const SizedBox(height: 6),
          const Text(
              'Dasselbe Zeichen kann woanders etwas ganz anderes heißen.',
              style: _leise),
          for (final l in landZeichen)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.zeichen,
                      style: _text.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(l.text, style: _leise),
                  QuelleLink(l.quelle.name, l.quelle.url),
                ],
              ),
            ),
          const SizedBox(height: 18),
          WBLinkRow(
            accent: _gold,
            link: WBTodayLink(
              icon: Icons.school_outlined,
              label: 'Lügen erkennen',
              sub: 'Die Lektion dazu: was geht und was nicht',
              onTap: () =>
                  _geh(context, const VorhangLessonScreen(moduleCode: 'V-17')),
            ),
          ),
        ],
      ],
    );
  }
}

class _Zeile extends StatelessWidget {
  const _Zeile(this.zeichen);
  final KoerperZeichen zeichen;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: () => _geh(context, KoerperZeichenScreen(zeichen)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: PagesBild(zeichen.datei, width: 64, height: 64),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(zeichen.name,
                        style: _text.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(zeichen.kurz, style: _leise),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ]),
          ),
        ),
      );
}

/// One sign with picture, meaning, limits and a tip.
class KoerperZeichenScreen extends StatelessWidget {
  const KoerperZeichenScreen(this.zeichen, {super.key});
  final KoerperZeichen zeichen;

  @override
  Widget build(BuildContext context) {
    final z = zeichen;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: z.name,
      children: [
        if (z.bild case final b?)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: AktenBildKarte(WBWorld.vorhang, b),
            ),
          )
        else
          KiBild(z.datei, text: z.kiText, verhaeltnis: 4 / 3),
        Text(z.kurz, style: _leise),
        const WissenTitel('Das kann es bedeuten'),
        for (final k in z.kann)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(k, style: _text),
          ),
        const WissenTitel('Das kannst du daran nicht sehen'),
        Text(z.grenze, style: _text),
        const SizedBox(height: 18),
        WBPanel(
          world: WBWorld.vorhang,
          child: Text(z.tipp, style: _text),
        ),
        const SizedBox(height: 12),
        QuelleLink(z.quelle.name, z.quelle.url),
      ],
    );
  }
}

/// "Echtes oder gestelltes Lächeln?" with the photographs of 1872.
class GesichterQuizScreen extends StatefulWidget {
  const GesichterQuizScreen({super.key});

  @override
  State<GesichterQuizScreen> createState() => _GesichterQuizScreenState();
}

class _GesichterQuizScreenState extends State<GesichterQuizScreen> {
  int _bei = 0;
  int _richtig = 0;
  int? _wahl;

  void _waehle(int i) => setState(() {
        _wahl = i;
        if (i == gesichtFragen[_bei].richtig) _richtig++;
      });

  @override
  Widget build(BuildContext context) {
    final knopf = FilledButton.styleFrom(
      backgroundColor: _gold,
      foregroundColor: Colors.black,
      minimumSize: const Size.fromHeight(52),
    );
    if (_bei >= gesichtFragen.length) {
      return WBSubPage(
        world: WBWorld.vorhang,
        title: 'Gesichter lesen',
        children: [
          Text(
              'Du lagst bei $_richtig von ${gesichtFragen.length} Bildern '
              'richtig.',
              style: _text.copyWith(fontSize: 18)),
          const SizedBox(height: 10),
          const Text(
              'Im echten Leben ist es schwerer. Dort fehlt die Auswahl, und das '
              'Gesicht bewegt sich. Darum hilft Nachfragen mehr als Raten.',
              style: _leise),
          QuelleLink(darwinBuch.name, darwinBuch.url),
          const SizedBox(height: 16),
          FilledButton(
            style: knopf,
            onPressed: () => setState(() {
              _bei = 0;
              _richtig = 0;
              _wahl = null;
            }),
            child: const Text('Noch einmal'),
          ),
        ],
      );
    }
    final f = gesichtFragen[_bei];
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Gesichter lesen',
      children: [
        Text('Bild ${_bei + 1} von ${gesichtFragen.length}', style: _leise),
        const SizedBox(height: 10),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: f.breite / f.hoehe,
                child: PagesBild(f.datei, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(f.frage, style: _text.copyWith(fontSize: 18)),
        for (var i = 0; i < f.antworten.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: Colors.white,
                disabledForegroundColor:
                    i == f.richtig ? Colors.white : Colors.white60,
                side: BorderSide(
                  width: _wahl != null && i == f.richtig ? 2 : 1,
                  color:
                      _wahl != null && i == f.richtig ? _gold : Colors.white24,
                ),
              ),
              onPressed: _wahl == null ? () => _waehle(i) : null,
              child: Text([
                f.antworten[i],
                if (_wahl != null && i == f.richtig) 'richtig',
                if (_wahl == i && i != f.richtig) 'deine Wahl',
              ].join(', ')),
            ),
          ),
        if (_wahl != null) ...[
          const SizedBox(height: 14),
          Text(f.erklaerung, style: _text),
          QuelleLink(
              'Tafel ${f.tafel} in Darwins Buch, 1872, gemeinfrei', f.url),
          const SizedBox(height: 14),
          FilledButton(
            style: knopf,
            onPressed: () => setState(() {
              _bei++;
              _wahl = null;
            }),
            child: const Text('Weiter'),
          ),
        ],
      ],
    );
  }
}
