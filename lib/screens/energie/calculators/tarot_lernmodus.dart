// Learning mode of the Tarot lexicon: a card is shown, the user picks its
// meaning from four (or turns it over), marks it "schon gelernt". Learned
// cards are kept on this phone; a wrong answer brings the card back soon.

import 'dart:async';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/tarot_minor_arcana.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_material.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_tarot_card.dart';

/// Which cards are learned, by [TarotCard.fullId].
class TarotLernSpeicher {
  const TarotLernSpeicher._();

  static const schluessel = 'tarot_lernen_gelernt_v1';

  static Future<Set<String>> gelernt() async =>
      ((await SharedPreferences.getInstance()).getStringList(schluessel) ??
              const <String>[])
          .toSet();

  static Future<bool> setze(String id, bool gelernt) async {
    final ids = await TarotLernSpeicher.gelernt();
    gelernt ? ids.add(id) : ids.remove(id);
    return (await SharedPreferences.getInstance())
        .setStringList(schluessel, ids.toList()..sort());
  }
}

/// What a card means in a few words, for the answers.
String tarotKurzbedeutung(TarotCard c) =>
    c.keywords.isNotEmpty ? c.keywords.take(3).join(', ') : c.meaning;

/// Pure logic of one question, so it can be tested.
class TarotLernFrage {
  const TarotLernFrage(this.karte, this.antworten, this.richtig);
  final TarotCard karte;
  final List<String> antworten;

  /// Index of the right answer in [antworten].
  final int richtig;

  /// The next card: first those not learned yet and those answered wrong,
  /// never the same twice in a row; four answers, only one fits.
  static TarotLernFrage naechste(List<TarotCard> alle, Set<String> gelernt,
      List<String> nochmal, String? letzte, math.Random zufall) {
    TarotCard? karte;
    for (final id in nochmal) {
      if (id == letzte) continue;
      for (final c in alle) {
        if (c.fullId == id) karte = c;
      }
      if (karte != null) break;
    }
    if (karte == null) {
      final offen = [
        for (final c in alle)
          if (!gelernt.contains(c.fullId) && c.fullId != letzte) c,
      ];
      final pool = offen.isNotEmpty
          ? offen
          : [
              for (final c in alle)
                if (c.fullId != letzte) c,
            ];
      karte = pool[zufall.nextInt(pool.length)];
    }
    final recht = tarotKurzbedeutung(karte);
    final andere = <String>{};
    final rest = [...alle]..shuffle(zufall);
    for (final c in rest) {
      final k = tarotKurzbedeutung(c);
      if (c.fullId != karte.fullId && k != recht) andere.add(k);
      if (andere.length == 3) break;
    }
    final antworten = [recht, ...andere]..shuffle(zufall);
    return TarotLernFrage(karte, antworten, antworten.indexOf(recht));
  }
}

class TarotLernmodus extends StatefulWidget {
  const TarotLernmodus({super.key, required this.karten, this.zufall});

  final List<TarotCard> karten;

  /// Fixed for pictures and tests.
  final math.Random? zufall;

  @override
  State<TarotLernmodus> createState() => _TarotLernmodusState();
}

class _TarotLernmodusState extends State<TarotLernmodus> {
  late final math.Random _zufall = widget.zufall ?? math.Random();
  Set<String>? _gelernt;
  final List<String> _nochmal = [];
  TarotLernFrage? _frage;
  int? _gewaehlt;
  bool _aufgedeckt = false;
  int _richtig = 0;
  int _gefragt = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    Set<String> g;
    try {
      g = await TarotLernSpeicher.gelernt();
    } catch (_) {
      g = {};
    }
    if (!mounted) return;
    setState(() {
      _gelernt = g;
      _neu();
    });
  }

  void _neu() {
    _frage = TarotLernFrage.naechste(
        widget.karten, _gelernt ?? {}, _nochmal, _frage?.karte.fullId, _zufall);
    _gewaehlt = null;
    _aufgedeckt = false;
  }

  void _antworte(int i) {
    final f = _frage;
    if (f == null || _gewaehlt != null) return;
    setState(() {
      _gewaehlt = i;
      _aufgedeckt = true;
      _gefragt++;
      if (i == f.richtig) {
        _richtig++;
        _nochmal.remove(f.karte.fullId);
      } else if (!_nochmal.contains(f.karte.fullId)) {
        // Comes back after one other card.
        _nochmal.add(f.karte.fullId);
      }
    });
  }

  Future<void> _merke(bool gelernt) async {
    final f = _frage;
    if (f == null) return;
    final ok = await TarotLernSpeicher.setze(f.karte.fullId, gelernt);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Das ließ sich nicht speichern. Bitte versuch es '
              'noch einmal.')));
      return;
    }
    setState(() {
      gelernt
          ? _gelernt!.add(f.karte.fullId)
          : _gelernt!.remove(f.karte.fullId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final f = _frage;
    final gelernt = _gelernt;
    if (f == null || gelernt == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final alle = widget.karten.length;
    final zahl = widget.karten.where((c) => gelernt.contains(c.fullId)).length;
    final istGelernt = gelernt.contains(f.karte.fullId);
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Text('$zahl von $alle Karten gelernt',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: alle == 0 ? 0 : zahl / alle,
            minHeight: 6,
            backgroundColor: Colors.white12,
            color: geburtAkzent,
          ),
        ),
        if (_gefragt > 0) ...[
          const SizedBox(height: 4),
          Text('Heute: $_richtig von $_gefragt richtig', style: geburtKlein),
        ],
        const SizedBox(height: 16),
        Center(
          child: WBTarotCard(
            f.karte.fullId,
            height: 260,
            semanticLabel: f.karte.name,
            fallback: Center(
              child: Text(f.karte.emoji, style: const TextStyle(fontSize: 64)),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(f.karte.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        const Text('Wofür steht diese Karte?',
            textAlign: TextAlign.center, style: geburtKlein),
        const SizedBox(height: 12),
        for (final (i, a) in f.antworten.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: _gewaehlt == null
                    ? null
                    : i == f.richtig
                        ? const Color(0xFF2E7D4F).withValues(alpha: .45)
                        : i == _gewaehlt
                            ? const Color(0xFF8E2E3A).withValues(alpha: .45)
                            : null,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                alignment: Alignment.centerLeft,
              ),
              onPressed: _gewaehlt == null ? () => _antworte(i) : null,
              child: Text(a, style: const TextStyle(fontSize: 15)),
            ),
          ),
        if (!_aufgedeckt)
          TextButton(
            onPressed: () => setState(() => _aufgedeckt = true),
            child: const Text('Ich weiß es nicht, zeig die Bedeutung'),
          ),
        if (_aufgedeckt) ...[
          const SizedBox(height: 6),
          WBPanel(
            world: WBWorld.energie,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_gewaehlt != null)
                  Text(
                      _gewaehlt == f.richtig
                          ? 'Richtig.'
                          : 'Nicht ganz. Die Karte kommt gleich noch einmal.',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('Aufrecht: ${f.karte.meaning}', style: geburtText),
                const SizedBox(height: 6),
                Text('Umgekehrt: ${f.karte.reversedMeaning}',
                    style: geburtKlein),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => unawaited(_merke(!istGelernt)),
                icon: Icon(
                    istGelernt
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 18),
                label: Text(istGelernt ? 'Gelernt' : 'Schon gelernt'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: () => setState(_neu),
                child: const Text('Nächste Karte'),
              ),
            ),
          ]),
        ],
        const SizedBox(height: 18),
        SpiritForYou(
          meaning: zahl == 0
              ? 'Jede Karte, die du dir merkst, macht das Legen leichter. Du '
                  'musst nicht alle 78 auf einmal können.'
              : 'Du kennst schon $zahl der $alle Karten. Was sitzt, bleibt '
                  'gespeichert, auch beim nächsten Mal.',
          today: 'Lerne heute fünf Karten und zieh am Abend eine davon. '
              'Erinnerst du dich an ihre Bedeutung?',
          source: 'Tarot-Lernmodus',
        ),
      ],
    );
  }
}
