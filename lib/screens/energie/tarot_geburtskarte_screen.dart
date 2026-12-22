// Birth cards: the pair of Major Arcana that belongs to a birth date, and
// the year card: the same sum with this year in place of the birth year.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/tarot_minor_arcana.dart' show TarotCard;
import '../../data/tarot_original.dart';
import '../../services/spirit_day.dart';
import '../../services/tarot_geburtskarte.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/energie/geburt_seite.dart';
import '../../widgets/energie/rechenweg_box.dart';
import '../../widgets/spirit_for_you.dart';
import '../shared/akten/akten_screen.dart';

class TarotGeburtskarteScreen extends StatelessWidget {
  const TarotGeburtskarteScreen({super.key, this.daten, this.jetzt});

  /// For pictures and tests.
  final GeburtDaten? daten;
  final DateTime? jetzt;

  /// "Inspiration, Neuanfang" from the first two key words.
  static String _worte(TarotCard k) => k.keywords.take(2).join(' und ');

  static String _aufgabe(int platz, int anzahl) {
    if (anzahl == 1) return 'Deine Geburtskarte';
    if (platz == 0) return 'Wie du durchs Leben gehst';
    if (platz == anzahl - 1) return 'Was dich im Inneren bewegt';
    return 'Was beides verbindet';
  }

  List<Widget> _ergebnis(BuildContext context, GeburtDaten d) {
    final geburt = d.person.birthDate;
    final g = TarotGeburtskarten(geburt);
    final karten = g.karten;
    final anzahl = karten.length;
    final erste = karten.first;
    final letzte = karten.last;
    final jahr = (jetzt ?? DateTime.now()).year;
    final jg = TarotGeburtskarten(DateTime(jahr, geburt.month, geburt.day));
    final jahresZahl = jg.zahlen.first;
    final jahresKarte = jg.karten.first;
    final wieGeburt = g.zahlen.contains(jahresZahl);
    final wer = d.istIch ? 'dich' : d.person.firstName;
    return [
      for (final (i, k) in karten.indexed)
        ZeichenKarte(
          titel: _aufgabe(i, anzahl),
          wert: '${g.zahlen[i]} ${k.name}',
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: AktenBildKarte(WBWorld.energie, k.original),
              ),
            ),
            Text(k.deutung.bild, style: geburtText),
            Text('Steht für: ${k.keywords.join(', ')}.', style: geburtText),
            Text(k.deutung.aufrecht.rat, style: geburtText),
          ],
        ),
      if (anzahl == 1)
        const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: OffenHinweis(
              'Viele Geburtstage ergeben zwei Karten. Bei diesem landet die '
              'Rechnung gleich bei einer einstelligen Zahl, darum ist es nur '
              'eine.'),
        ),
      if (anzahl == 3)
        const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: OffenHinweis(
              'Drei Karten sind selten. Das gibt es nur bei der 19: Sie wird '
              'erst zur 10 und dann zur 1.'),
        ),
      if (g.zahlen.first == 22)
        const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: OffenHinweis(
              'Der Narr trägt im Spiel die 0. Beim Rechnen kann nie eine 0 '
              'herauskommen, darum steht die 22 für ihn.'),
        ),
      ZeichenKarte(
        titel: 'Deine Jahreskarte $jahr',
        wert: '$jahresZahl ${jahresKarte.name}',
        children: [
          Text(
              'Für $jahr steht bei $wer ${jahresKarte.name}: '
              '${_worte(jahresKarte)}. ${jahresKarte.deutung.aufrecht.rat}',
              style: geburtText),
          Text(
              wieGeburt
                  ? 'Das ist zugleich eine deiner Geburtskarten. Man sagt: '
                      'In so einem Jahr bist du ganz bei deinem Thema.'
                  : 'Neben deinen Geburtskarten, die immer bleiben, bringt '
                      'jedes Jahr eine eigene Karte. Sie wechselt jedes Jahr '
                      'am 1. Januar.',
              style: geburtKlein),
        ],
      ),
      SpiritForYou(
        meaning: anzahl == 1
            ? '${erste.name} begleitet $wer das Leben lang und steht für '
                '${_worte(erste)}. ${erste.deutung.aufrecht.rat} In dieser '
                'Karte darfst du dich wiederfinden, musst es aber nicht.'
            : '${erste.name} steht für ${_worte(erste)}: So erleben andere '
                '$wer oft. ${letzte.name} steht für ${_worte(letzte)}: Das ist '
                'im Stillen wichtig. Dieses Jahr kommt ${jahresKarte.name} '
                'dazu, mit ${_worte(jahresKarte)}.',
        today: jahresKarte.step,
        question: letzte.question,
        source: 'Tarot-Geburtskarte',
        tool: 'Tarot-Lexikon',
        toolLabel: 'Alle Karten ansehen',
      ),
      const SizedBox(height: 6),
      RechenwegBox(
        tool: 'Tarot-Geburtskarte',
        ueberlieferung: 'geburtskarte',
        accent: geburtAkzent,
        merken: d.istIch,
        schritte: [
          RechenSchritt(
            anzahl == 1 ? 'Geburtskarte' : 'Geburtskarten',
            karten.map((k) => k.name).join(', '),
            rechnung: '${geburt.day} + ${geburt.month} + ${geburt.year} = '
                '${g.summe}. Dann zählen wir die Ziffern zusammen: ${g.weg}. '
                'Jede Zahl bis 22 ist eine Karte. Wir rechnen weiter, bis die '
                'Zahl einstellig ist.',
          ),
          RechenSchritt(
            'Jahreskarte $jahr',
            jahresKarte.name,
            merken: false,
            rechnung: 'Dieselbe Rechnung mit dem Jahr $jahr statt dem '
                'Geburtsjahr: ${geburt.day} + ${geburt.month} + $jahr = '
                '${jg.summe}, dann ${jg.weg}. Es zählt die erste Zahl bis 22.',
          ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => GeburtSeite(
        titel: 'Tarot-Geburtskarte',
        einleitung: 'Aus deinem Geburtstag ergeben sich eine, zwei oder '
            'drei der 22 großen Tarotkarten. Viele sehen darin ein Bild für '
            'ihren Weg. Das ist zum Nachdenken da und keine bewiesene '
            'Vorhersage.',
        daten: daten,
        ergebnis: _ergebnis,
      );
}
