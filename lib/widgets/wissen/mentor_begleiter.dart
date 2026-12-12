// The mentor of each world as a visible companion.
//
//   MentorBereich(world: ...)   top of every world start page: statue, name,
//                               one sentence for the user's situation, the
//                               next best thing and "Frag mich zu ..."
//   MentorKnopf(world: ...)     the one mentor button in the top bar of every
//                               page of a world (see WBGlassAppBar)
//   oeffneMentor(context, ...)  opens the mentor; he knows the page the user
//                               is reading (MentorKontext) and names sources
//
// Calm words only: the mentor reminds, he never pushes.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../screens/ursprung/mentor_session_screen.dart';
import '../../screens/wissen/lernkarten_screen.dart';
import '../../screens/wissen/wissen_ort.dart';
import '../../services/mentor_kontext.dart';
import '../../services/mentor_service.dart';
import '../../services/wissen_service.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../wb/wb_panel.dart';
import 'lese_begleiter.dart' show kWissenGold;

/// Opens the mentor of [world]; the current page goes along as context.
Future<void> oeffneMentor(BuildContext context, WBWorld world,
    {String? frage}) {
  final welt = world == WBWorld.neutral ? 'materie' : world.name;
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      settings: const RouteSettings(name: 'mentor'),
      builder: (_) => MentorSessionScreen(
        personality: mentorForWorld(welt),
        world: welt,
        kontext: MentorKontext.fuer(welt),
        ersteFrage: frage,
      ),
    ),
  );
}

/// Topics each mentor offers when nothing was read yet.
const _themen = {
  WBWorld.materie: 'Quellen prüfen',
  WBWorld.energie: 'innerer Ruhe',
  WBWorld.vorhang: 'Manipulation erkennen',
  WBWorld.ursprung: 'alten Kulturen',
};

class MentorKnopf extends StatelessWidget {
  const MentorKnopf({super.key, required this.world, this.color});

  final WBWorld world;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final name = mentorDisplayName(mentorForWorld(world.name));
    return IconButton(
      tooltip: '$name fragen',
      icon: Icon(Icons.psychology_outlined, color: color ?? kWissenGold),
      onPressed: () => oeffneMentor(context, world),
    );
  }
}

/// Situation of the user in one world, read from the phone only.
class MentorLage {
  const MentorLage({this.zuletzt, this.faellig = 0});
  final WissenZuletzt? zuletzt;
  final int faellig;

  static Future<MentorLage> laden(String welt) async => MentorLage(
        zuletzt: await WissenVerlauf.zuletzt(welt),
        faellig: (await Lernkarten.faellige(welt: welt)).length,
      );

  /// The sentence the mentor says on the start page.
  String satz(WBWorld world) {
    if (faellig > 0) {
      final was = faellig == 1 ? 'eine Frage' : '$faellig Fragen';
      return 'Du hast $was zum Wiederholen. Wenn du magst, gehen wir sie kurz durch.';
    }
    final z = zuletzt;
    if (z != null) {
      return 'Zuletzt warst du bei „${z.titel}“. Magst du dort weitermachen?';
    }
    return switch (world) {
      WBWorld.materie => 'Ich helfe dir, Behauptungen sachlich und mit Quellen zu prüfen.',
      WBWorld.energie => 'Ich höre zu und begleite dich in Ruhe.',
      WBWorld.vorhang => 'Ich zeige dir, wie Macht wirkt, damit du dich schützen kannst.',
      WBWorld.ursprung => 'Ich verbinde altes Wissen mit dem, was die Wissenschaft heute weiß.',
      WBWorld.neutral => 'Frag mich, was dich beschäftigt.',
    };
  }
}

class MentorBereich extends StatefulWidget {
  const MentorBereich({super.key, required this.world, this.lage});

  final WBWorld world;

  /// For tests and pictures: replaces reading the phone storage.
  final MentorLage? lage;

  @override
  State<MentorBereich> createState() => _MentorBereichState();
}

class _MentorBereichState extends State<MentorBereich> {
  MentorLage _lage = const MentorLage();

  @override
  void initState() {
    super.initState();
    _laden();
  }

  Future<void> _laden() async {
    if (widget.lage != null) {
      _lage = widget.lage!;
      return;
    }
    try {
      final l = await MentorLage.laden(widget.world.name);
      if (mounted) setState(() => _lage = l);
    } catch (_) {
      // Without stored data the mentor greets with his general sentence.
    }
  }

  Future<void> _weiter() async {
    if (_lage.faellig > 0) {
      await Navigator.of(context).push<void>(MaterialPageRoute(
          builder: (_) => LernkartenScreen(welt: widget.world.name)));
      _laden();
      return;
    }
    final z = _lage.zuletzt;
    if (z != null) {
      await oeffneWissenOrt(context, z.ort,
          titel: z.titel, welt: widget.world.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final world = widget.world;
    final name = mentorDisplayName(mentorForWorld(world.name));
    final z = _lage.zuletzt;
    final weiterText = _lage.faellig > 0
        ? 'Jetzt wiederholen'
        : (z != null ? 'Weiterlesen' : null);
    final thema = z?.titel ?? _themen[world] ?? '';
    return WBPanel(
      world: world,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                image: true,
                label: 'Statue: $name',
                child: ClipOval(
                  child: Image.asset(
                    'assets/avatars/mentor_${world == WBWorld.neutral ? 'materie' : world.name}.webp',
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox(
                      width: 64,
                      height: 64,
                      child: Icon(Icons.psychology_outlined,
                          color: kWissenGold, size: 34),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Dein Begleiter',
                        style: TextStyle(
                            color: Colors.white60, fontSize: 14)),
                    Text(name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(_lage.satz(world),
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 15, height: 1.45)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (weiterText != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _weiter,
                icon: const Icon(Icons.arrow_forward_rounded,
                    color: kWissenGold, size: 20),
                label: Text(weiterText,
                    style: const TextStyle(color: kWissenGold, fontSize: 15)),
              ),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (thema.isNotEmpty)
                ActionChip(
                  avatar: const Icon(Icons.forum_outlined,
                      color: kWissenGold, size: 18),
                  label: Text('Frag mich zu $thema',
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  onPressed: () => oeffneMentor(context, world,
                      frage: z == null
                          ? 'Erzähl mir etwas zu $thema.'
                          : 'Was ist das Wichtigste an „${z.titel}“?'),
                ),
              ActionChip(
                avatar: const Icon(Icons.chat_bubble_outline,
                    color: kWissenGold, size: 18),
                label: const Text('Mit mir sprechen'),
                onPressed: () => oeffneMentor(context, world),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
