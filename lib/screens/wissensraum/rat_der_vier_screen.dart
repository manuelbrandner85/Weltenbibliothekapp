// Weltenbibliothek 7.0, item 32 "Vier KI-Mentoren 2.0".
//
//   RatDerVierScreen          one question, four mentors side by side: the
//                             Forscher (Materie), the Heiler (Energie), the
//                             Stratege (Vorhang) and the Alchemist (Ursprung),
//                             each in his own tone, each with his sources
//   zeigeMentorGedaechtnis()  what the mentors remember of the user's path,
//                             on this phone only: delete single steps or all,
//                             or switch the memory off
//
// Uses the existing mentor route of the worker (/api/mentor/chat); no new
// AI service. The answers are not stored.

import 'package:weltenbibliothek/widgets/loeschen.dart';
import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/mentor_service.dart';
import '../../services/wissen_service.dart';
import '../../services/wissensraum/mentor_weg.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/wissen/lese_begleiter.dart' show WissenTrefferZeile;
import 'wr_stil.dart';

/// Sends one question to the mentor of one world; replaced in tests.
typedef MentorFrage = Future<MentorResponse> Function(
    String frage, String welt);

Future<MentorResponse> _frageMentor(String frage, String welt) =>
    MentorService().sendMessage(
      personality: mentorForWorld(welt),
      message: frage,
      history: const [],
      world: welt,
    );

class RatDerVierScreen extends StatefulWidget {
  const RatDerVierScreen({super.key, this.frage, this.fragen});

  /// Question or topic to ask right away.
  final String? frage;
  final MentorFrage? fragen;

  @override
  State<RatDerVierScreen> createState() => _RatDerVierScreenState();
}

class _Antwort {
  _Antwort();
  MentorResponse? antwort;
  String? fehler;
}

class _RatDerVierScreenState extends State<RatDerVierScreen> {
  final _eingabe = TextEditingController();
  final _antworten = <String, _Antwort>{};
  String _gefragt = '';
  int _lauf = 0;

  @override
  void initState() {
    super.initState();
    unawaited(MentorWeg.laden());
    final f = widget.frage?.trim() ?? '';
    if (f.isNotEmpty) {
      // A bare topic becomes a question all four can answer.
      _eingabe.text = f.endsWith('?') ? f : 'Was weißt du über $f?';
      WidgetsBinding.instance.addPostFrameCallback((_) => _fragen());
    }
  }

  @override
  void dispose() {
    _eingabe.dispose();
    super.dispose();
  }

  void _fragen() {
    final frage = _eingabe.text.trim();
    if (frage.length < 3) return;
    FocusScope.of(context).unfocus();
    final lauf = ++_lauf;
    setState(() {
      _gefragt = frage;
      _antworten
        ..clear()
        ..addAll({for (final w in wrWeltNamen.keys) w: _Antwort()});
    });
    final senden = widget.fragen ?? _frageMentor;
    for (final w in wrWeltNamen.keys) {
      unawaited(senden(frage, w).then((r) {
        if (!mounted || lauf != _lauf) return;
        setState(() => _antworten[w]!.antwort = r);
      }).catchError((Object e) {
        if (!mounted || lauf != _lauf) return;
        final text = e.toString().replaceFirst('Exception: ', '');
        setState(() => _antworten[w]!.fehler = text.contains('Rate-Limit')
            ? 'Gerade zu viele Fragen. Bitte warte einen Moment.'
            : 'Dieser Mentor antwortet gerade nicht. Bitte gleich noch '
                'einmal versuchen.');
      }));
    }
  }

  @override
  Widget build(BuildContext context) {
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Rat der vier Mentoren',
      children: [
        const WrKopf(
          foto: 'assets/images/tools/intro_neu.webp',
          text: 'Eine Frage, vier Antworten: der Forscher prüft Fakten, der '
              'Heiler denkt an Körper und Ruhe, der Stratege an Macht und '
              'Einfluss, der Alchemist an alte Lehren. Jeder nennt seine '
              'Fundstellen aus der Bibliothek.',
        ),
        TextField(
          controller: _eingabe,
          minLines: 1,
          maxLines: 3,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _fragen(),
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: InputDecoration(
            hintText: 'Deine Frage an alle vier',
            hintStyle: const TextStyle(color: Colors.white60),
            filled: true,
            fillColor: const Color(0xFF15161A),
            suffixIcon: IconButton(
              tooltip: 'Fragen',
              onPressed: _fragen,
              icon: const Icon(Icons.send_rounded, color: Colors.white70),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 6),
        ValueListenableBuilder<List<WegSchritt>>(
          valueListenable: MentorWeg.schritte,
          builder: (context, weg, _) => Row(children: [
            Expanded(
              child: Text(
                MentorWeg.an.value && weg.isNotEmpty
                    ? 'Die Mentoren kennen deine letzten ${weg.length > 8 ? 8 : weg.length} Schritte in der Bibliothek.'
                    : 'Die Mentoren merken sich gerade nichts von deinem Weg.',
                style: wrLeise,
              ),
            ),
            TextButton(
              onPressed: () => zeigeMentorGedaechtnis(context),
              child: const Text('Ansehen'),
            ),
          ]),
        ),
        if (_gefragt.isNotEmpty) ...[
          const SizedBox(height: 8),
          for (final w in wrWeltNamen.keys) _karte(w),
          const WrHinweis('Die Mentoren sind eine KI. Was sie nicht aus einer '
              'Fundstelle haben, ist ihre eigene Einschätzung.'),
        ],
      ],
    );
  }

  Widget _karte(String welt) {
    final a = _antworten[welt];
    final name = mentorDisplayName(mentorForWorld(welt));
    final r = a?.antwort;
    return WrKarte(
      welt: welt,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name,
            style: TextStyle(
                color: wrHell(welt),
                fontSize: 17,
                fontWeight: FontWeight.w600)),
        Text('${wrWeltNamen[welt]} · ${wrWeltBlick[welt]}', style: wrLeise),
        const SizedBox(height: 8),
        if (r == null && a?.fehler == null)
          const Text('Denkt nach ...', style: wrLeise),
        if (a?.fehler != null) WrHinweis(a!.fehler!),
        if (r != null) ...[
          SelectableText(r.reply, style: wrText),
          if (r.fundstellen.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text('Fundstellen', style: wrLeise),
            for (var i = 0; i < r.fundstellen.length; i++)
              WissenTrefferZeile(treffer: r.fundstellen[i], nummer: i + 1),
          ],
        ],
      ]),
    );
  }
}

String _wann(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 60) return 'vor ${d.inMinutes < 1 ? 1 : d.inMinutes} Min.';
  if (d.inHours < 24) return 'vor ${d.inHours} Std.';
  if (d.inDays == 1) return 'gestern';
  return 'vor ${d.inDays} Tagen';
}

/// What the mentors remember. Everything can be deleted here.
Future<void> zeigeMentorGedaechtnis(BuildContext context) async {
  await MentorWeg.laden();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF15161A),
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (ctx, scroll) => ValueListenableBuilder<List<WegSchritt>>(
        valueListenable: MentorWeg.schritte,
        builder: (ctx, weg, _) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            const Text('Was die Mentoren sich merken', style: wrTitel),
            const SizedBox(height: 6),
            const Text(
              'Titel der Seiten, die du gelesen hast, und deine Fragen an '
              'die Mentoren. Das liegt nur auf diesem Handy. Mit einer '
              'Frage gehen die letzten acht Schritte mit, damit die Antwort '
              'an dein Wissen anknüpft.',
              style: wrLeise,
            ),
            ValueListenableBuilder<bool>(
              valueListenable: MentorWeg.an,
              builder: (ctx, an, _) => SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: an,
                title: const Text('Meinen Weg merken',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                subtitle: const Text('Ausschalten löscht auch alles Gemerkte.',
                    style: wrLeise),
                onChanged: (v) => MentorWeg.setzeAn(v),
              ),
            ),
            if (weg.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Noch nichts gemerkt.', style: wrLeise),
              ),
            for (final s in weg)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  s.art == 'gefragt'
                      ? Icons.chat_bubble_outline_rounded
                      : Icons.menu_book_rounded,
                  color: s.welt.isEmpty ? Colors.white54 : wrHell(s.welt),
                ),
                title: Text(s.titel,
                    style: const TextStyle(color: Colors.white, fontSize: 15)),
                subtitle: Text(
                  [
                    s.art == 'gefragt' ? 'Gefragt' : 'Gelesen',
                    if (s.welt.isNotEmpty) wrWeltNamen[s.welt]!,
                    _wann(s.zeit),
                  ].join(' · '),
                  style: wrLeise,
                ),
                trailing: IconButton(
                  tooltip: 'Diesen Schritt löschen',
                  onPressed: () => MentorWeg.entfernen(s),
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.white54),
                ),
              ),
            if (weg.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () async {
                    if (await fragLoeschen(context,
                        titel: 'Deinen Weg löschen?',
                        text: 'Alles, was du gefragt und gelesen hast, '
                            'verschwindet aus dieser Liste.')) {
                      await MentorWeg.loeschen();
                    }
                  },
                  icon: const Icon(Icons.delete_sweep_rounded),
                  label: const Text('Alles löschen'),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// For pages that show a short list of answers with their sources.
List<Widget> fundstellenZeilen(List<WissenTreffer> liste) => [
      for (var i = 0; i < liste.length; i++)
        WissenTrefferZeile(treffer: liste[i], nummer: i + 1),
    ];
