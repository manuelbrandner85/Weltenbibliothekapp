// Lord of the year: the house that is active from birthday to birthday and
// the planet that rules it.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/astrology_houses.dart';
import '../../data/geburt_extra_texte.dart';
import '../../data/jahresherrscher_texte.dart';
import '../../services/jahresherrscher.dart';
import '../../services/jahreshoroskop.dart';
import '../../services/natal_astrology_service.dart';
import '../../widgets/energie/geburt_seite.dart';
import '../../widgets/energie/rechenweg_box.dart';
import '../../widgets/spirit_for_you.dart';

class JahresherrscherScreen extends StatelessWidget {
  const JahresherrscherScreen({super.key, this.daten, this.jetzt});

  /// For pictures and tests.
  final GeburtDaten? daten;
  final DateTime? jetzt;

  List<Widget> _ergebnis(BuildContext context, GeburtDaten d) {
    final geburt = d.person.birthDate;
    // The sky at birth, the same way as for the yearly horoscope: with the
    // other sign when the ascendant stands near a border.
    final himmel = jahreshoroskop(
      moment: d.utc,
      zeitBekannt: d.zeitBekannt,
      latitude: d.person.latitude,
      longitude: d.person.longitude,
    );
    final asc = himmel.aszendent;
    final alter = lebensalter(geburt, jetzt ?? DateTime.now());
    final jahr = Profektionsjahr(geburt, alter, aszendent: asc);
    final haus = houseFor(jahr.haus)!;
    final planet = jahr.herrscher;
    final text = planet == null ? null : herrscherTexte[planet];
    final andere = himmel.aszendentAndere == null
        ? null
        : Profektionsjahr(geburt, alter, aszendent: himmel.aszendentAndere)
            .herrscher;
    final thema = jahrSonnenhaus[jahr.haus - 1];
    return [
      ZeichenKarte(
        titel: 'Vom ${datumLang(jahr.beginn)} bis ${datumLang(jahr.ende)}',
        wert: '${jahr.haus}. Haus',
        children: [
          Text('Dein Thema liegt in dieser Zeit $thema.', style: geburtText),
          Text(haus.text, style: geburtText),
          const Text(
              'Mit jedem Geburtstag wandert es ein Haus weiter. Nach zwölf '
              'Jahren beginnt die Runde neu.',
              style: geburtKlein),
        ],
      ),
      if (planet != null && text != null)
        ZeichenKarte(
          titel: 'Dein Jahresherrscher',
          wert: jahresherrscherNamen[planet],
          children: [
            Text('Steht für ${text.thema}.', style: geburtText),
            Text(text.text, style: geburtText),
            if (andere != null && andere != planet)
              OffenHinweis(
                  'Dein Aszendent liegt nah an einer Grenze. Stimmt die '
                  'Geburtszeit nicht auf die Minute, kann es auch '
                  '${jahresherrscherNamen[andere]} sein.'),
          ],
        )
      else
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: OffenHinweis(d.zeitBekannt
              ? 'Welcher Planet dein Jahr regiert, können wir ohne Geburtsort '
                  'nicht sagen. Das Haus stimmt trotzdem, es hängt nur am '
                  'Alter.'
              : 'Welcher Planet dein Jahr regiert, können wir ohne '
                  'Geburtszeit${d.ortBekannt ? '' : ' und Geburtsort'} nicht '
                  'sagen. Das Haus stimmt trotzdem, es hängt nur am Alter.'),
        ),
      ZeichenKarte(
        titel: 'Die Jahre davor und danach',
        wert: 'Zwölf Jahre, zwölf Themen',
        children: [
          Column(children: [
            for (final j in profektionsjahre(geburt, alter, aszendent: asc))
              ZeichenZeile(
                'ab ${j.beginn.day}.${j.beginn.month}.${j.beginn.year}\n'
                    'mit ${j.alter} ${j.alter == 1 ? 'Jahr' : 'Jahren'}',
                '${j.haus}. Haus'
                    '${j.herrscher == null ? '' : ', ${jahresherrscherNamen[j.herrscher!]}'}'
                    '${j.alter == alter ? ' (jetzt)' : ''}\n'
                    '${houseFor(j.haus)!.keyTopic}',
                stark: j.alter == alter,
              ),
          ]),
        ],
      ),
      SpiritForYou(
        meaning: text == null
            ? 'Schau in diesem Jahr besonders hin $thema.'
            : 'Schau in diesem Jahr besonders hin $thema. '
                '${jahresherrscherNamen[planet!]} hilft dir dabei mit '
                '${text.thema}.',
        today: text?.schritt ?? jahrSchritt[jahr.haus - 1],
        question: haus.question,
        source: 'Jahresherrscher',
      ),
      const SizedBox(height: 6),
      RechenwegBox(
        tool: 'Jahresherrscher',
        ueberlieferung: 'profektion',
        accent: geburtAkzent,
        merken: d.istIch,
        schritte: [
          RechenSchritt('Aktives Haus', '${jahr.haus}. Haus',
              rechnung: 'Du bist $alter. $alter geteilt durch 12 lässt den '
                  'Rest ${alter % 12}, und mit dem ersten Haus zählen wir '
                  'eins dazu. Das ergibt ${jahr.haus}.'),
          if (asc != null && planet != null)
            RechenSchritt('Jahresherrscher', jahresherrscherNamen[planet],
                rechnung: 'Dein Aszendent ist ${kZodiacSigns[asc]}, das ist '
                    'dein erstes Haus. Von dort gezählt liegt im '
                    '${jahr.haus}. Haus ${kZodiacSigns[jahr.zeichen!]}. Dieses '
                    'Zeichen gehört nach der alten Lehre zu '
                    '${jahresherrscherNamen[planet]}.'),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => GeburtSeite(
        titel: 'Jahresherrscher',
        einleitung: 'In der alten Astrologie gehört jedes Lebensjahr zu einem '
            'Bereich deines Lebens und zu einem Planeten. Hier siehst du, '
            'welche es gerade sind. Das ist ein Bild zum Nachdenken und keine '
            'bewiesene Vorhersage.',
        daten: daten,
        ergebnis: _ergebnis,
      );
}
