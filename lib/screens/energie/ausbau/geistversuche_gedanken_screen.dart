// Sending a picture in thought: one person looks at it, hands the phone over,
// the other one picks from four. Chance alone hits one in four.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/verborgene_lehren/rv_ziele.dart';
import '../../../services/energie/geistversuche_speicher.dart';
import '../../../services/rv_blindversuch.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/pages_bild.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../verborgene_lehren/lehr_bausteine.dart';
import 'reiki_sitzung_screen.dart' show UebungsKnopf;

enum GedankenSchritt { start, senden, uebergabe, waehlen, ergebnis }

class GedankenScreen extends StatefulWidget {
  const GedankenScreen({
    super.key,
    this.neueRunde = RvRunde.neu,
    this.sekunden = 60,
    this.schritt = GedankenSchritt.start,
  });

  /// Draws the pictures; tests hand in a fixed round.
  final RvRunde Function() neueRunde;

  /// How long the sender looks at the picture.
  final int sekunden;

  /// For pictures and tests.
  final GedankenSchritt schritt;

  @override
  State<GedankenScreen> createState() => _GedankenScreenState();
}

class _GedankenScreenState extends State<GedankenScreen> {
  late RvRunde _runde = widget.neueRunde();
  late GedankenSchritt _schritt = widget.schritt;
  late int _rest = widget.sekunden;
  Timer? _uhr;
  GedankenRunde? _letzte;
  List<GedankenRunde> _alle = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  Future<void> _lade() async {
    final alle = await GeistSpeicher.runden();
    if (mounted) setState(() => _alle = alle);
  }

  void _senden() {
    _uhr?.cancel();
    setState(() {
      _runde = widget.neueRunde();
      _rest = widget.sekunden;
      _letzte = null;
      _schritt = GedankenSchritt.senden;
      _uhr = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_rest <= 1) {
          _uebergeben();
        } else {
          setState(() => _rest--);
        }
      });
    });
  }

  void _uebergeben() {
    _uhr?.cancel();
    setState(() => _schritt = GedankenSchritt.uebergabe);
  }

  Future<void> _waehle(RvZiel z) async {
    if (_schritt != GedankenSchritt.waehlen) return;
    final r = GedankenRunde(
        wann: DateTime.now(), ziel: _runde.zielBild.id, wahl: z.id);
    setState(() {
      _letzte = r;
      _schritt = GedankenSchritt.ergebnis;
    });
    bool ok;
    try {
      ok = await GeistSpeicher.merkeRunde(r);
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Diese Runde ließ sich nicht speichern. Sie zählt '
              'deshalb nicht mit.')));
      return;
    }
    await _lade();
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          // A new step starts at the top of the page.
          key: ValueKey(_schritt),
          world: WBWorld.ursprung,
          title: 'Gedanken übertragen',
          children: switch (_schritt) {
            GedankenSchritt.start => _start(),
            GedankenSchritt.senden => _sendenSeite(),
            GedankenSchritt.uebergabe => _uebergabe(),
            GedankenSchritt.waehlen => _waehlen(),
            GedankenSchritt.ergebnis => _ergebnis(),
          },
        ),
      );

  static const _regeln = [
    'Setzt euch so, dass der Empfänger den Bildschirm nicht sieht. Am besten '
        'schließt er die Augen.',
    'Der Sender schaut eine Minute lang ein Bild an und spürt: Was sehe ich, '
        'wie riecht es dort, wie fühlt es sich an?',
    'Dann wandert das Handy zum Empfänger. Er sucht aus vier Bildern das '
        'heraus, das zu seinen Eindrücken passt.',
    'Wichtig: Bis dahin wird nicht geredet. Der Sender schaut weg, damit sein '
        'Gesicht nichts verrät.',
  ];

  List<Widget> _start() => [
        const Text(
          'Dafür braucht ihr zwei Menschen und dieses eine Handy. Einer sendet, '
          'der andere empfängt.',
          style: lehrText,
        ),
        const WissenTitel('So geht es'),
        for (final t in _regeln)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(t, style: lehrText),
          ),
        const SizedBox(height: 8),
        UebungsKnopf('Ich bin der Sender', onTap: _senden),
        const WissenTitel('Eure Zählung'),
        ..._bilanz(),
      ];

  List<Widget> _sendenSeite() {
    final z = _runde.zielBild;
    return [
      const Text('Nur für den Sender',
          style: TextStyle(
              color: lehrGold, fontSize: 17, fontWeight: FontWeight.w600)),
      const SizedBox(height: 10),
      _bild(z),
      const SizedBox(height: 12),
      Text(z.text, style: lehrText),
      const SizedBox(height: 6),
      const Text('Geh in Gedanken hinein und schick es hinüber.',
          style: lehrText),
      const SizedBox(height: 14),
      Text('Noch $_rest Sekunden', style: lehrOriginal),
      const SizedBox(height: 14),
      UebungsKnopf('Fertig gesendet',
          icon: Icons.arrow_forward, onTap: _uebergeben),
      const SizedBox(height: 10),
      Text('Foto: ${z.herkunft}, Wikimedia Commons', style: lehrSoft),
    ];
  }

  List<Widget> _uebergabe() => [
        const SizedBox(height: 40),
        const Icon(Icons.visibility_off, color: lehrGold, size: 44),
        const SizedBox(height: 16),
        const Text('Gib das Handy jetzt dem Empfänger.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        const Text(
            'Empfänger: Welche Formen, Farben und Gefühle waren da? Nimm das '
            'Erste, was kam, und öffne erst dann die Bilder.',
            textAlign: TextAlign.center,
            style: lehrText),
        const SizedBox(height: 24),
        UebungsKnopf('Vier Bilder zeigen',
            icon: Icons.visibility,
            onTap: () => setState(() => _schritt = GedankenSchritt.waehlen)),
      ];

  List<Widget> _waehlen() => [
        const Text('Welches Bild hast du empfangen?', style: lehrOriginal),
        const SizedBox(height: 12),
        for (final z in _runde.bilder)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Semantics(
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => unawaited(_waehle(z)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _bild(z),
                    const SizedBox(height: 6),
                    // The words stay when a picture does not load.
                    ExcludeSemantics(child: Text(z.text, style: lehrText)),
                  ],
                ),
              ),
            ),
          ),
      ];

  List<Widget> _ergebnis() {
    final z = _runde.zielBild;
    final getroffen = _letzte?.treffer ?? false;
    return [
      Text(getroffen ? 'Getroffen.' : 'Diesmal war es ein anderes Bild.',
          style: lehrOriginal),
      const SizedBox(height: 12),
      const Text('Das wurde gesendet:', style: lehrText),
      const SizedBox(height: 8),
      _bild(z),
      const SizedBox(height: 6),
      Text('Foto: ${z.herkunft}, Wikimedia Commons', style: lehrSoft),
      const SizedBox(height: 14),
      const LehrKasten(
        titel: 'Das heißt für euch',
        text: 'Ein Treffer kann Glück sein, ein Fehlgriff sagt noch nichts. '
            'Sprecht darüber, was der Empfänger gesehen hat. Manchmal stimmt '
            'nur eine Farbe oder eine Stimmung.',
      ),
      const SizedBox(height: 12),
      const LehrKasten(
        titel: 'Das könnt ihr heute tun',
        text: 'Tauscht die Rollen und macht noch eine Runde. Ab zwanzig Runden '
            'sagt eure Zahl etwas aus.',
      ),
      const SizedBox(height: 16),
      UebungsKnopf('Nächste Runde', onTap: _senden),
      const WissenTitel('Eure Zählung'),
      ..._bilanz(),
    ];
  }

  List<Widget> _bilanz() {
    final b = gedankenBilanz(_alle);
    return [
      if (b.anzahl > 0) ...[
        Text('${b.treffer} von ${b.anzahl} getroffen', style: lehrOriginal),
        const SizedBox(height: 6),
      ],
      Text(b.erklaerung, style: lehrText),
    ];
  }

  Widget _bild(RvZiel z) => Semantics(
        image: true,
        label: z.text,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(aspectRatio: 4 / 3, child: PagesBild(z.datei)),
        ),
      );
}
