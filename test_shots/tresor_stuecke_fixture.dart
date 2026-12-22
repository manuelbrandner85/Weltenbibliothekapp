// Exhibits for preview pictures and tests, in the shape of the database rows.
import 'package:weltenbibliothek/data/tresor/tresor_stuecke.dart';

const _nsa = 'https://nsarchive2.gwu.edu/news/20010430/';

Map<String, Object?> _z(String teil, String titel, String text,
        {String zeit = '',
        String bild = '',
        String? medien,
        Map<String, Object?>? data}) =>
    {
      'id': 'b-$teil-$titel',
      'part': teil,
      'title': titel,
      'body': text,
      'date_text': zeit,
      'image_url': bild,
      'image_credit': bild.isEmpty ? '' : 'US-Verteidigungsministerium, gemeinfrei',
      'media_url':
          medien ?? (teil == 'ton' ? 'https://archive.org/download/x/x.mp3' : ''),
      'source_title': 'National Security Archive',
      'source_url': _nsa,
      'data': data ?? const {},
    };

const _bild =
    'https://upload.wikimedia.org/wikipedia/commons/0/0c/Operation_Northwoods.png';

final tresorBeispielStuecke = [
  for (final r in [
    _z('zahl', 'Seiten im Plan', '', data: {'wert': '15'}),
    _z('zahl', 'Jahre unter Verschluss', '', data: {'wert': '35'}),
    _z('kapitel', 'Der Plan auf dem Schreibtisch',
        'Im März 1962 legten die Stabschefs dem Verteidigungsminister ein Papier vor. ' * 6),
    _z('kapitel', 'Wie er ans Licht kam',
        'Erst eine Prüfstelle für die Kennedy-Akten gab die Seiten frei. ' * 6),
    _z('andere', 'Ein fertiger Plan', 'James Bamford nennt ihn in seinem Buch den verkommensten Plan der US-Regierung.'),
    _z('offiziell', 'Ein Entwurf, der abgelehnt wurde', 'Das Verteidigungsministerium verweist darauf, dass der Plan nie genehmigt wurde.'),
    _z('frage', 'Wer hat ihn abgelehnt?', 'Ein Protokoll des Gesprächs fehlt bis heute.'),
    _z('zeit', 'Der Plan wird vorgelegt', 'Die Stabschefs unterschreiben.', zeit: '13. März 1962'),
    _z('zeit', 'Kennedy lehnt ab', 'Ein Einsatz der Armee komme nicht in Frage.', zeit: '16. März 1962'),
    _z('zeit', 'Die Akte wird frei', 'Das Archiv veröffentlicht sie im Netz.', zeit: '30. April 2001'),
    _z('bild', 'Das Deckblatt', 'Oben der Stempel, unten die Unterschrift des Vorsitzenden.', zeit: '13. März 1962', bild: _bild),
    _z('bild', 'Lyman Lemnitzer', 'Der Vorsitzende der Stabschefs.', bild: _bild),
    _z('dokument', 'Anlage A, Seite 7', 'Der Abschnitt über ein Schiff im Hafen. Deutsch: „Wir könnten ein US-Schiff in der Bucht von Guantanamo sprengen und Kuba die Schuld geben.“',
        bild: _bild, data: {'original': 'We could blow up a US ship in Guantanamo Bay and blame Cuba.', 'sprache': 'en'}),
    _z('nachricht', 'Vermerk für den Minister',
        'Die Vereinigten Stabschefs haben das beigefügte Papier geprüft.',
        zeit: '13. März 1962',
        data: {'form': 'vermerk', 'von': 'Vorsitzender der Stabschefs', 'an': 'Verteidigungsminister',
          'original': 'The Joint Chiefs of Staff have considered the attached Memorandum.', 'sprache': 'en',
          'einordnung': 'Mit diesem Satz beginnt das Anschreiben.'}),
    _z('dokument', 'Volltext: Das Memorandum vom 13. März 1962',
        'Das freigegebene Anschreiben an den Verteidigungsminister, ganz.',
        data: {
          'sprache': 'en',
          'original_lang': 'en',
          'full_de': tresorBeispielVolltext,
          'original': tresorBeispielVolltextEn,
        }),
    _z('ton', 'Kennedy über Kuba', 'Aufnahme einer Pressekonferenz.', zeit: '1962'),
    _z('video', 'Die Anhörung vor dem Ausschuss',
        'Mitschnitt der Sitzung, rund eine Stunde, Englisch.',
        zeit: '1975',
        data: {
          'sprache': 'en',
          'summary': 'Der Ausschuss fragt nach Plänen gegen Kuba. Ein früherer '
              'Offizier bestätigt, dass Entwürfe wie Northwoods im Stab kursierten.',
          'transcript_note': 'Zeitmarken ungefähr, ins Deutsche übertragen.',
          'transcript': [
            {'t': 0, 'text': 'Die Sitzung ist eröffnet.'},
            {'t': 12, 'text': 'Wir hören heute einen Zeugen zu den Plänen gegen Kuba.'},
            {'t': 75, 'text': 'Haben Sie das Papier vom März 1962 gesehen?'},
            {'t': 81, 'text': 'Ja, es lag im Stab vor. Es wurde nicht umgesetzt.'},
          ],
        }),
    _z('geld', 'Kosten des Kuba-Programms', 'Der Senat nannte 50 Millionen Dollar im Jahr.'),
  ])
    TresorStueck.aus(r),
];

/// German full text of the sample memorandum, long enough to scroll.
const tresorBeispielVolltext = 'VEREINIGTE STABSCHEFS\n'
    'Washington 25, D.C.\n'
    '13. März 1962\n\n'
    'MEMORANDUM FÜR DEN VERTEIDIGUNGSMINISTER\n\n'
    'Betreff: Rechtfertigung für ein militärisches Eingreifen der USA in Kuba\n\n'
    '1. Die Vereinigten Stabschefs haben das beigefügte Memorandum geprüft, '
    'das ihnen als Antwort auf eine Bitte um kurze, aber genaue Beschreibungen '
    'von Vorwänden vorgelegt wurde.\n\n'
    '2. Die Vereinigten Stabschefs empfehlen, dass der vorgeschlagene Plan als '
    'Vorplanung für einen solchen Zweck dient. Sie empfehlen außerdem, die '
    'Verantwortung für offene und verdeckte militärische Vorgänge dem Stab zu '
    'übertragen.\n\n'
    '3. Die Anlage zeigt, was an Schritten denkbar wäre, und ist nicht als '
    'Beschluss zu lesen.\n\n'
    'Für die Vereinigten Stabschefs:\n'
    'L. L. Lemnitzer, Vorsitzender';

/// The same memorandum in English.
const tresorBeispielVolltextEn = 'THE JOINT CHIEFS OF STAFF\n'
    'Washington 25, D.C.\n'
    '13 March 1962\n\n'
    'MEMORANDUM FOR THE SECRETARY OF DEFENSE\n\n'
    'Subject: Justification for US Military Intervention in Cuba\n\n'
    '1. The Joint Chiefs of Staff have considered the attached Memorandum '
    'which responds to a request for brief but precise descriptions of '
    'pretexts.\n\n'
    '2. The Joint Chiefs of Staff recommend that the proposed memorandum be '
    'forwarded as a preliminary submission suitable for planning purposes. '
    'It is further recommended that the responsibility for both overt and '
    'covert military operations be assigned to the Joint Chiefs of Staff.\n\n'
    '3. The annex lists what steps could be taken and is not to be read as a '
    'decision.\n\n'
    'For the Joint Chiefs of Staff:\n'
    'L. L. Lemnitzer, Chairman';
