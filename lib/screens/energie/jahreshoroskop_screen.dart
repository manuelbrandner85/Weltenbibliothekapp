// Yearly horoscope: the sky at the moment when the sun comes back to its
// place at birth. Second tab: the lord of the year (annual profection), which
// used to be a tool of its own. Both houses come from one calculation
// (jahrHaeuser), so the two tabs never contradict each other.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/geburt_extra_texte.dart';
import '../../services/jahreshoroskop.dart';
import '../../services/natal_astrology_service.dart';
import '../../services/spirit_calculations/sterne_mond.dart';
import '../../widgets/energie/geburt_seite.dart';
import '../../widgets/energie/rechenweg_box.dart';
import '../../widgets/spirit_for_you.dart';
import 'jahresherrscher_screen.dart' show jahresherrscherTeile;

class JahreshoroskopScreen extends StatelessWidget {
  const JahreshoroskopScreen({
    super.key,
    this.daten,
    this.jetzt,
    this.reiter = 0,
  });

  /// For pictures and tests.
  final GeburtDaten? daten;
  final DateTime? jetzt;

  /// Tab at the start: 0 the new year (solar return), 1 the lord of the year.
  final int reiter;

  @override
  Widget build(BuildContext context) => GeburtSeite(
        titel: 'Jahreshoroskop',
        einleitung: 'Einmal im Jahr kommt die Sonne an den Platz zurück, an '
            'dem sie bei deiner Geburt stand. Der Himmel in diesem Moment '
            'steht für dein ganzes neues Lebensjahr. Im zweiten Reiter siehst '
            'du deinen Jahresherrscher: Nach alter Lehre gehört jedes '
            'Lebensjahr zu einem Lebensbereich und einem Planeten. Das ist ein '
            'Bild zum Nachdenken und keine bewiesene Vorhersage.',
        daten: daten,
        ergebnis: (context, d) =>
            [_JahrReiter(daten: d, jetzt: jetzt, start: reiter)],
      );
}

/// Both houses of the year for [d] at [jetzt].
JahrHaeuser jahrHaeuserFuer(GeburtDaten d, DateTime jetzt) => jahrHaeuser(
      geburtstag: d.person.birthDate,
      geburtUtc: d.utc,
      jetzt: jetzt,
      zeitBekannt: d.zeitBekannt,
      latitude: d.person.latitude,
      longitude: d.person.longitude,
    );

/// The card that explains both houses together. Shown in both tabs.
Widget jahrVergleichKarte(JahrHaeuser h) {
  final s = h.sonnenhaus;
  return ZeichenKarte(
    titel: 'Zwei Wege, ein Jahr',
    wert: s == null
        ? '${h.profektion}. Haus nach Lebensjahren'
        : h.gleich
            ? 'Beide zeigen das $s. Haus'
            : '$s. Haus und ${h.profektion}. Haus',
    children: [Text(h.vergleich, style: geburtText)],
  );
}

class _JahrReiter extends StatefulWidget {
  const _JahrReiter({required this.daten, this.jetzt, this.start = 0});

  final GeburtDaten daten;
  final DateTime? jetzt;
  final int start;

  @override
  State<_JahrReiter> createState() => _JahrReiterState();
}

class _JahrReiterState extends State<_JahrReiter> {
  late int _reiter = widget.start == 1 ? 1 : 0;

  List<Widget> _neuesJahr(GeburtDaten d, DateTime now) {
    final birth = d.utc;
    final start = laufendeRueckkehr(birth, now);
    final next = laufendeRueckkehr(birth, start.add(const Duration(days: 370)));
    final h = jahreshoroskop(
      moment: start,
      zeitBekannt: d.zeitBekannt,
      latitude: d.person.latitude,
      longitude: d.person.longitude,
    );
    final haeuser = jahrHaeuserFuer(d, now);
    final jahr = (start.difference(birth).inDays / 365.2425).round() + 1;
    final lokal = start.toLocal();
    final asc = h.aszendent;
    final zeichen = [
      if (asc != null) asc,
      if (asc != null && h.aszendentAndere != null) h.aszendentAndere!,
    ];
    final haus = h.sonnenhaus;
    final mond = h.mondzeichen;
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
            for (final s in zeichen) Text(jahrAszendent[s], style: geburtText),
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
        wert: 'Mond ${mond.map(imZeichen).join(' oder ')}',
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
                  'deines Jahres und den Bereich, der besonders hell ist. Ohne '
                  'Geburtszeit nennen wir dafür kein Haus. Du kannst beides im '
                  'Profil eintragen.'),
        ),
      jahrVergleichKarte(haeuser),
      SpiritForYou(
        meaning: [
          if (zeichen.length == 1) jahrAszendent[zeichen.first],
          if (haus != null)
            'Schau in diesem Jahr besonders hin ${jahrSonnenhaus[haus - 1]}.',
          if (zeichen.length != 1) 'Gönn dir in diesem Jahr $wohltat.',
        ].join(' '),
        // Without birth time there is no house, so no step of a house.
        today: haus != null
            ? jahrSchritt[haus - 1]
            : 'Nimm dir heute zehn Minuten und schreib auf, was dir in diesem '
                'Lebensjahr guttun soll.',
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
          if (haus != null)
            RechenSchritt('Haus der Sonne', '$haus. Haus',
                merken: false,
                rechnung: 'Gleich große Häuser ab dem Jahres-Aszendenten, je '
                    '30 Grad. Dieses Haus braucht Geburtszeit und Geburtsort.'),
        ],
      ),
    ];
  }

  Widget _chip(String label, int i) => ChoiceChip(
        label: Text(label),
        selected: _reiter == i,
        onSelected: (_) => setState(() => _reiter = i),
      );

  @override
  Widget build(BuildContext context) {
    final now = widget.jetzt ?? DateTime.now();
    final d = widget.daten;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Wrap(spacing: 8, runSpacing: 4, children: [
            _chip('Dein neues Jahr', 0),
            _chip('Jahresherrscher', 1),
          ]),
        ),
        ...(_reiter == 0
            ? _neuesJahr(d, now)
            : jahresherrscherTeile(context, d, now)),
      ],
    );
  }
}
