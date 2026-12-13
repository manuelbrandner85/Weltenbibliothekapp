// Vorhang: "Versteckte Botschaften". Eight chapters about Disney. Claims and
// answers stand side by side, the reader decides. Opens from 16 on; a younger
// age in the profile keeps it closed.

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_modell.dart';
import '../../../data/versteckte_botschaften/kapitel.dart';
import '../../../data/versteckte_botschaften/modelle.dart';
import '../../../services/botschaften_service.dart';
import '../../../services/storage_service.dart';
import '../../../widgets/cinematic/wb_remote_asset.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_photo_tile.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import 'botschaft_abstimmung.dart';
import 'botschaft_zeichnungen.dart';
import 'cia_papier_screen.dart';

const _gold = Color(0xFFEBBE3A);
const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const _sub = TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);

const botschaftenMindestalter = 16;
const botschaftenZustimmungKey = 'botschaften_ab16_ok';
const botschaftenHinweis =
    'Dieser Bereich gehört nicht zu Disney und ist nicht mit Disney verbunden. '
    'Bilder aus Filmen, Hüllen, Plakate und Logos sind Bildzitate: Sie stehen '
    'nur da, wo der Text genau dieses Bild bespricht.';

/// Whole years between [birth] and [now].
int botschaftenAlter(DateTime birth, DateTime now) {
  var age = now.year - birth.year;
  if (now.month < birth.month ||
      (now.month == birth.month && now.day < birth.day)) {
    age--;
  }
  return age;
}

/// Birth date from the profile, null if there is none or only a placeholder.
Future<DateTime?> _profilGeburt() async {
  final profile = await StorageService().loadEnergieProfile();
  return profile?.forCalculation?.birthDate;
}

void _geh(BuildContext context, Widget screen) =>
    Navigator.push<void>(context, MaterialPageRoute(builder: (_) => screen));

enum _Tor { laden, fragen, zu, offen }

class BotschaftenScreen extends StatefulWidget {
  const BotschaftenScreen({
    super.key,
    this.geburt = _profilGeburt,
    this.ohneTor = false,
  });

  final Future<DateTime?> Function() geburt;

  /// Only for pictures of the app: shows the overview at once.
  final bool ohneTor;

  @override
  State<BotschaftenScreen> createState() => _BotschaftenScreenState();
}

class _BotschaftenScreenState extends State<BotschaftenScreen> {
  late _Tor _tor = widget.ohneTor ? _Tor.offen : _Tor.laden;

  @override
  void initState() {
    super.initState();
    if (!widget.ohneTor) _check();
  }

  Future<void> _check() async {
    DateTime? birth;
    try {
      birth = await widget.geburt();
    } catch (_) {
      birth = null; // No readable profile: ask.
    }
    var next = _Tor.fragen;
    if (birth != null &&
        botschaftenAlter(birth, DateTime.now()) < botschaftenMindestalter) {
      next = _Tor.zu;
    } else {
      try {
        final prefs = await SharedPreferences.getInstance();
        if (prefs.getBool(botschaftenZustimmungKey) ?? false) next = _Tor.offen;
      } catch (_) {
        // Without storage the question simply comes again.
      }
    }
    if (mounted) setState(() => _tor = next);
  }

  Future<void> _ja() async {
    setState(() => _tor = _Tor.offen);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(botschaftenZustimmungKey, true);
    } catch (_) {
      // The area is open now; next time the question comes again.
    }
  }

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Versteckte Botschaften',
        children: switch (_tor) {
          _Tor.laden => const [WissenLaden('Wird geöffnet …')],
          _Tor.fragen => _frage(context),
          _Tor.zu => _zu(context),
          _Tor.offen => _kapitel(context),
        },
      );

  List<Widget> _frage(BuildContext context) => [
        WBPanel(
          world: WBWorld.vorhang,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Ab 16 Jahren',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            const Text(
                'Hier geht es um angebliche Anspielungen auf Sex in '
                'Kinderfilmen, um Krieg, Propaganda und Geheimbünde. Wir '
                'beschreiben die Vorwürfe sachlich. Zu manchen siehst du das '
                'besprochene Bild, nie ein Nacktbild.',
                style: _text),
            const SizedBox(height: 10),
            const Text(botschaftenHinweis, style: _sub),
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: _ja,
              child: const Text('Ich bin 16 oder älter',
                  style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 8),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => Navigator.maybePop(context),
              child: const Text('Zurück', style: TextStyle(fontSize: 16)),
            ),
          ]),
        ),
      ];

  List<Widget> _zu(BuildContext context) => [
        WBPanel(
          world: WBWorld.vorhang,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Dieser Bereich öffnet sich ab 16',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            const Text(
                'Nach dem Geburtsdatum in deinem Profil bist du noch jünger. '
                'Stimmt das Datum nicht, kannst du es im Profil ändern. Alles '
                'andere in dieser Welt steht dir offen.',
                style: _text),
            const SizedBox(height: 16),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: _gold,
                side: const BorderSide(color: _gold),
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => Navigator.maybePop(context),
              child: const Text('Zurück', style: TextStyle(fontSize: 16)),
            ),
          ]),
        ),
      ];

  List<Widget> _kapitel(BuildContext context) => [
        const Text('Disney',
            style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        const Text(
            'Was Leute in den Filmen sehen, was die Zeichner dazu sagen und '
            'was in den Quellen steht. Das Urteil überlassen wir dir.',
            style: _text),
        const SizedBox(height: 12),
        for (var i = 0; i < disneyKapitel.length; i++)
          WBPhotoRow(
            photo: disneyKapitel[i].foto,
            icon: Icons.movie_filter,
            label: '${i + 1}. ${disneyKapitel[i].titel}',
            sub: disneyKapitel[i].kurz,
            onTap: () {
              final k = disneyKapitel[i];
              _geh(
                  context,
                  k.faelle.isEmpty && k.themen.length == 1
                      ? BotschaftThemaScreen(thema: k.themen.first)
                      : BotschaftKapitelScreen(kapitel: k));
            },
          ),
        const SizedBox(height: 18),
        const Text(botschaftenHinweis, style: _sub),
        const SizedBox(height: 6),
        const Text(
            'Unter jedem Bild steht, woher es kommt. Nur die Landkarte, die '
            'Zeitleisten und die abgeschriebene Sehtafel sind Zeichnungen '
            'von uns. Nachgestellte Bilder sind als solche benannt.',
            style: _sub),
      ];
}

/// Topics and cases of one chapter.
class BotschaftKapitelScreen extends StatelessWidget {
  const BotschaftKapitelScreen({super.key, required this.kapitel});
  final BotschaftKapitel kapitel;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: kapitel.titel,
        children: [
          Text(kapitel.kurz, style: _text),
          const SizedBox(height: 10),
          for (final t in kapitel.themen)
            WBPhotoRow(
              photo: t.foto,
              icon: Icons.article_outlined,
              label: t.titel,
              sub: t.kurz,
              onTap: () => _geh(context, BotschaftThemaScreen(thema: t)),
            ),
          if (kapitel.themen.isNotEmpty && kapitel.faelle.isNotEmpty)
            const WissenTitel('Was manche darin sehen'),
          for (final f in kapitel.faelle) _FallZeile(f),
        ],
      );
}

class _FallZeile extends StatelessWidget {
  const _FallZeile(this.fall);
  final BotschaftFall fall;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: () => _geh(context, BotschaftFallScreen(fall: fall)),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0x1FFFFFFF))),
            ),
            child: Row(children: [
              if (fall.vorschau case final bild?) ...[
                _Vorschau(bild),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fall.titel,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Text('${fall.jahr} · ${fall.kurz}', style: _sub),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ]),
          ),
        ),
      );
}

/// Small cut of a picture. The row beside it says what it is about.
class _Vorschau extends StatelessWidget {
  const _Vorschau(this.bild);
  final AktenBild bild;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 68,
          height: 68,
          child: Image.network(
            '${WBRemoteAsset.pagesBase}/${bild.datei}',
            fit: BoxFit.cover,
            cacheWidth: 400,
            excludeFromSemantics: true,
            errorBuilder: (_, __, ___) => const ColoredBox(
              color: Color(0xFF15161A),
              child: Icon(Icons.image_outlined, color: Colors.white38),
            ),
          ),
        ),
      );
}

/// One case: what there is to see, the claim and the answer with equal weight.
class BotschaftFallScreen extends StatelessWidget {
  const BotschaftFallScreen({
    super.key,
    required this.fall,
    this.service,
    this.initial,
  });

  final BotschaftFall fall;
  final BotschaftenService? service;
  final BotschaftStimmen? initial;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: fall.titel,
        children: [
          Text('${fall.jahr} · ${fall.kurz}', style: _sub),
          WissenTitel(fall.sehenTitel),
          Text(fall.sehen, style: _text),
          const SizedBox(height: 18),
          for (final b in fall.originale) AktenBildKarte(WBWorld.vorhang, b),
          for (final b in fall.bilder) BotschaftZeichnung(b),
          _Seite(titel: 'Was behauptet wird', text: fall.behauptung),
          const SizedBox(height: 12),
          _Seite(
              titel: 'Was Disney und die Beteiligten sagen',
              text: fall.stellungnahme),
          const WissenTitel('Was danach geschah'),
          Text(fall.danach, style: _text),
          const SizedBox(height: 22),
          if (fall.abstimmung) ...[
            BotschaftAbstimmung(
                fall: fall.id, service: service, initial: initial),
          ],
          const WissenTitel('Selbst nachlesen'),
          for (final q in fall.quellen) QuelleLink(q.name, q.url),
          const SizedBox(height: 14),
          const Text(botschaftenHinweis, style: _sub),
        ],
      );
}

class _Seite extends StatelessWidget {
  const _Seite({required this.titel, required this.text});
  final String titel;
  final String text;

  @override
  Widget build(BuildContext context) => WBPanel(
        world: WBWorld.vorhang,
        child: SizedBox(
          width: double.infinity,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titel,
                style: const TextStyle(
                    color: _gold, fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(text, style: _text),
          ]),
        ),
      );
}

/// One topic with its sections, each with its own sources.
class BotschaftThemaScreen extends StatelessWidget {
  const BotschaftThemaScreen({super.key, required this.thema});
  final DokumentThema thema;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: thema.titel,
        children: [
          Text(thema.kurz, style: _sub),
          if (thema.originale.isNotEmpty || thema.bilder.isNotEmpty)
            const SizedBox(height: 18),
          for (final b in thema.originale) AktenBildKarte(WBWorld.vorhang, b),
          for (final b in thema.bilder) BotschaftZeichnung(b),
          for (final a in thema.abschnitte) ...[
            WissenTitel(a.titel),
            Text(a.text, style: _text),
            if (a.originale.isNotEmpty) const SizedBox(height: 14),
            for (final b in a.originale) AktenBildKarte(WBWorld.vorhang, b),
            const SizedBox(height: 4),
            for (final q in a.quellen) QuelleLink(q.name, q.url),
          ],
          if (thema.mitCiaPapier) ...[
            const SizedBox(height: 18),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: _gold,
                side: const BorderSide(color: _gold),
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => _geh(context, const CiaPapierScreen()),
              icon: const Icon(Icons.article_outlined, size: 18),
              label: const Text('Das CIA-Papier lesen',
                  style: TextStyle(fontSize: 16)),
            ),
          ],
          if (thema.links.isNotEmpty) ...[
            const WissenTitel('Zum Weiterlesen und Ansehen'),
            for (final l in thema.links) _LinkZeile(l),
          ],
          const SizedBox(height: 18),
          const Text(botschaftenHinweis, style: _sub),
        ],
      );
}

class _LinkZeile extends StatelessWidget {
  const _LinkZeile(this.link);
  final BotschaftLink link;

  @override
  Widget build(BuildContext context) => Semantics(
        link: true,
        child: InkWell(
          onTap: () => oeffneQuelle(context, link.url),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.open_in_new, size: 18, color: _gold),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(link.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Text(link.hinweis, style: _sub),
                  ],
                ),
              ),
            ]),
          ),
        ),
      );
}
