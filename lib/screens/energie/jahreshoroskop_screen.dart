// Yearly horoscope: the sky at the moment when the sun comes back to its
// place at birth.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/geburt_extra_texte.dart';
import '../../services/jahreshoroskop.dart';
import '../../services/natal_astrology_service.dart';
import '../../widgets/energie/geburt_seite.dart';
import '../../widgets/energie/rechenweg_box.dart';
import '../../widgets/spirit_for_you.dart';

class JahreshoroskopScreen extends StatelessWidget {
  const JahreshoroskopScreen({super.key, this.daten, this.jetzt});

  /// For pictures and tests.
  final GeburtDaten? daten;
  final DateTime? jetzt;

  List<Widget> _ergebnis(BuildContext context, GeburtDaten d) {
    final now = jetzt ?? DateTime.now();
    final birth = d.utc;
    final start = laufendeRueckkehr(birth, now);
    final next = laufendeRueckkehr(birth, start.add(const Duration(days: 370)));
    final h = jahreshoroskop(
      moment: start,
      zeitBekannt: d.zeitBekannt,
      latitude: d.person.latitude,
      longitude: d.person.longitude,
    );
    final jahr = (start.difference(birth).inDays / 365.2425).round() + 1;
    final lokal = start.toLocal();
    final asc = h.aszendent;
    final zeichen = [
      if (asc != null) asc,
      if (asc != null && h.aszendentAndere != null) h.aszendentAndere!,
    ];
    final haus = h.sonnenhaus;
    final mond = h.mondzeichen;
    final mondName = mond.map((s) => kZodiacSigns[s]).join(' oder ');
    final wohltat = mond.map((s) => jahrMond[s]).join(' oder ');
    return [
      ZeichenKarte(
        titel: 'Dein neues Jahr begann',
        wert: 'am ${datumLang(lokal)}',
        children: [
          Text(
              d.zeitBekannt
                  ? 'Um etwa ${uhrzeit(lokal)} Uhr stand die Sonne wieder '
                      'genau dort, wo sie bei deiner Geburt stand. Es ist dein '
                      '$jahr. Lebensjahr.'
                  : 'Um diesen Tag stand die Sonne wieder dort, wo sie bei '
                      'deiner Geburt stand. Es ist dein $jahr. Lebensjahr.',
              style: geburtText),
          Text('Das nächste beginnt am ${datumLang(next.toLocal())}.',
              style: geburtText),
        ],
      ),
      if (asc != null)
        ZeichenKarte(
          titel: 'Die Stimmung deines Jahres',
          wert: zeichen.map((s) => kZodiacSigns[s]).join(' oder '),
          children: [
            for (final s in zeichen)
              Text(jahrAszendent[s], style: geburtText),
            const Text(
                'Das ist der Aszendent deines Jahres: das Zeichen, das in '
                'diesem Moment am Geburtsort aufging.',
                style: geburtKlein),
            if (zeichen.length > 1)
              const OffenHinweis(
                  'Der Moment liegt nah an einer Grenze. Darum nennen wir dir '
                  'beide Zeichen.'),
          ],
        ),
      if (haus != null)
        ZeichenKarte(
          titel: 'Hier scheint dein Jahr',
          wert: '$haus. Haus',
          children: [
            Text('In diesem Jahr liegt viel Licht ${jahrSonnenhaus[haus - 1]}.',
                style: geburtText),
          ],
        ),
      ZeichenKarte(
        titel: 'Dein Gefühl in diesem Jahr',
        wert: 'Mond in $mondName',
        children: [
          Text('Gut tut dir: $wohltat.', style: geburtText),
          if (mond.length > 1)
            const OffenHinweis(
                'Ohne Geburtszeit kann der Moment einen halben Tag früher oder '
                'später liegen. Darum sind zwei Zeichen möglich.'),
        ],
      ),
      if (asc == null)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: OffenHinweis(d.zeitBekannt
              ? 'Mit deinem Geburtsort siehst du auch die Stimmung deines '
                  'Jahres und den Bereich, der besonders hell ist. Du kannst '
                  'ihn im Profil eintragen.'
              : 'Mit Geburtszeit und Geburtsort siehst du auch die Stimmung '
                  'deines Jahres und den Bereich, der besonders hell ist. Du '
                  'kannst beides im Profil eintragen.'),
        ),
      SpiritForYou(
        meaning: [
          if (zeichen.length == 1) jahrAszendent[zeichen.first],
          if (haus != null)
            'Schau in diesem Jahr besonders hin ${jahrSonnenhaus[haus - 1]}.',
          if (zeichen.length != 1)
            'Gönn dir in diesem Jahr $wohltat.',
        ].join(' '),
        today: jahrSchritt[(haus ?? 5) - 1],
        question: 'Was soll am Ende dieses Jahres anders sein als jetzt?',
        source: 'Jahreshoroskop',
      ),
      const SizedBox(height: 6),
      RechenwegBox(
        tool: 'Jahreshoroskop',
        ueberlieferung: 'jahreshoroskop',
        accent: geburtAkzent,
        schritte: [
          RechenSchritt('Beginn', datumLang(lokal),
              merken: false,
              rechnung: 'Wir suchen den Moment, in dem die Sonne wieder auf '
                  'demselben Grad steht wie bei deiner Geburt. Er ist auf '
                  'etwa zehn Minuten genau und steht hier in der Zeit deines '
                  'Handys.'),
          if (zeichen.length == 1)
            RechenSchritt('Jahres-Aszendent', kZodiacSigns[zeichen.first],
                merken: d.istIch,
                rechnung: 'Gerechnet für deinen Geburtsort. Manche nehmen den '
                    'Ort, an dem du gerade lebst. Dann kann ein anderes '
                    'Zeichen herauskommen.'),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => GeburtSeite(
        titel: 'Jahreshoroskop',
        einleitung: 'Einmal im Jahr kommt die Sonne an den Platz zurück, an '
            'dem sie bei deiner Geburt stand. Der Himmel in diesem Moment '
            'steht für dein ganzes neues Lebensjahr.',
        daten: daten,
        ergebnis: _ergebnis,
      );
}
