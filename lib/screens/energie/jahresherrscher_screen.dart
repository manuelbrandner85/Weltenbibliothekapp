// Lord of the year: the house that is active from birthday to birthday and
// the planet that rules it. Now the second tab of the yearly horoscope;
// JahresherrscherScreen opens it there, so old links and favourites work.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/astrology_houses.dart';
import '../../data/geburt_extra_texte.dart';
import '../../data/jahresherrscher_texte.dart';
import '../../services/jahresherrscher.dart';
import '../../services/jahreshoroskop.dart';
import '../../services/natal_astrology_service.dart';
import '../../services/spirit_calculations/sterne_mond.dart';
import '../../widgets/energie/geburt_seite.dart';
import '../../widgets/energie/rechenweg_box.dart';
import '../../widgets/spirit_for_you.dart';
import 'jahreshoroskop_screen.dart';

class JahresherrscherScreen extends StatelessWidget {
  const JahresherrscherScreen({super.key, this.daten, this.jetzt});

  /// For pictures and tests.
  final GeburtDaten? daten;
  final DateTime? jetzt;

  @override
  Widget build(BuildContext context) =>
      JahreshoroskopScreen(daten: daten, jetzt: jetzt, reiter: 1);
}

String _grad(double v) => '${v.floor()}°';

/// Where the lord of the year stands today, compared with the birth.
Widget _amHimmel(GeburtDaten d, int planet, DateTime now) {
  final key = jahresherrscherSchluessel[planet];
  final name = jahresherrscherNamen[planet];
  final heute = himmelsStand(key, now);
  // Without a birth time the moon can stand in another sign.
  final geburt =
      key == 'moon' && !d.zeitBekannt ? null : himmelsStand(key, d.utc);
  final gleich = geburt != null && geburt.zeichen == heute.zeichen;
  return ZeichenKarte(
    titel: 'Wo dein Jahresherrscher gerade steht',
    wert: '$name ${imZeichen(heute.zeichen)}',
    children: [
      Text(
          'Heute steht $name bei ${_grad(heute.grad)} '
          '${imZeichen(heute.zeichen)}.'
          '${heute.ruecklaeufig ? ' Von der Erde aus gesehen läuft $name gerade '
              'rückwärts. Dann gilt die Zeit als gut, um zu überprüfen statt '
              'neu zu beginnen.' : ''}',
          style: geburtText),
      if (geburt != null)
        Text(
            gleich
                ? 'Bei deiner Geburt stand $name im selben Zeichen. Das Thema '
                    'deines Jahres fühlt sich darum vielleicht vertraut an.'
                : 'Bei deiner Geburt stand $name '
                    '${imZeichen(geburt.zeichen)}. Achte darauf, ob du in '
                    'diesem Jahr etwas von '
                    '${kZodiacSigns[heute.zeichen]} in dir entdeckst.',
            style: geburtText),
      const Text(
          'Gerechnet auf dem Handy aus den Bahnen der Planeten, auf etwa ein '
          'Grad genau.',
          style: geburtKlein),
    ],
  );
}

/// The tab "Jahresherrscher" of the yearly horoscope.
List<Widget> jahresherrscherTeile(
    BuildContext context, GeburtDaten d, DateTime now) {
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
  final alter = lebensalter(geburt, now);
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
    if (planet != null) _amHimmel(d, planet, now),
    jahrVergleichKarte(jahrHaeuserFuer(d, now)),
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
