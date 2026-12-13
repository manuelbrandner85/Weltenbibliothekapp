// Videos chosen by hand for the lessons of the world Ursprung. They come first;
// the automatic search stays one tap away. Title and channel as on the page
// of the video. Lessons without an entry only have the search.

class LektionVideo {
  const LektionVideo(this.url, this.titel, this.kanal, this.hinweis,
      {this.englisch = false});
  final String url;
  final String titel;
  final String kanal;

  /// Who speaks, and what to keep in mind.
  final String hinweis;
  final bool englisch;

  /// Empty for a video that is not on YouTube.
  String get videoId => Uri.parse(url).queryParameters['v'] ?? '';
}

const lektionVideos = <String, List<LektionVideo>>{
  'U-QC-01': [
    LektionVideo(
      'https://www.youtube.com/watch?v=fK_jAWFXdTc',
      'Sternengeschichten Folge 538: Das holografische Universum',
      'Sternengeschichten',
      'Was Physiker mit dem Wort Hologramm meinen. Gut als Gegenstück zum '
          'Gateway-Bericht.',
    ),
    LektionVideo(
      'https://www.youtube.com/watch?v=WvpqD3NymQo',
      'Analyse und Bewertung des Gateway-Prozesses, deutsche Lesefassung',
      'Harmonic Brainwave Meditations',
      'Der Bericht von 1983, auf Deutsch vorgelesen. Das Original findest du '
          'in der Lektion als Seiten.',
    ),
  ],
  'U-QC-02': [
    LektionVideo(
      'https://www.youtube.com/watch?v=BciH9pV8UrQ',
      'Gateway Experience, Wave I: Orientation',
      'Hemi-Sync',
      'Die Einführung des Herstellers selbst.',
      englisch: true,
    ),
    LektionVideo(
      'https://www.youtube.com/watch?v=e9hA3tNCoZQ',
      'Bob Monroe on the Consciousness Enhancing Benefits of Gateway Voyage',
      'Monroe Institute',
      'Robert Monroe wirbt hier für seinen eigenen Kurs.',
      englisch: true,
    ),
  ],
  'U-QC-04': [
    LektionVideo(
      'https://www.youtube.com/watch?v=MyUm_vup0dA',
      'Understanding the planck length ft. Brian Cox',
      'Big Think',
      'Der Physiker Brian Cox über die kleinste sinnvolle Länge.',
      englisch: true,
    ),
  ],
  'U-QC-05': [
    LektionVideo(
      'https://www.youtube.com/watch?v=DVZ2P5pe0-Q',
      'The CIA’s Very Real Experiments into Psychic Powers',
      'Half as Interesting',
      'Ein kurzer Blick von außen auf die Versuche.',
      englisch: true,
    ),
  ],
  'U-QC-06': [
    LektionVideo(
      'https://www.youtube.com/watch?v=piOuZEDv6wY',
      'Intro to Focus 10, Gateway Experience Wave I',
      'Hemi-Sync',
      'Die Übung zu Focus 10 vom Hersteller. Bitte nie beim Autofahren hören.',
      englisch: true,
    ),
  ],
  'U-QC-07': [
    LektionVideo(
      'https://www.youtube.com/watch?v=QwGpPi0IzdA',
      'Focus 12 Explained: Expanded Awareness in the Gateway Process',
      'A Boy Named Sue',
      'Ein Anwender erklärt, wie er Focus 12 versteht.',
      englisch: true,
    ),
  ],
  'U-QC-08': [
    LektionVideo(
      'https://www.youtube.com/watch?v=xOA4kJeJwTY',
      'Bob Monroe Reveals the Secret to Super Focus',
      'Monroe Institute',
      'Robert Monroe in einer alten Aufnahme.',
      englisch: true,
    ),
  ],
  'U-QC-09': [
    LektionVideo(
      'https://www.youtube.com/watch?v=dVorPYkFG2Y',
      'What Happens Between Lifetimes?',
      'Monroe Institute',
      'Das Institut spricht über Erfahrungen, die es diesen Stufen zuordnet. '
          'Prüfen lassen sie sich von außen nicht.',
      englisch: true,
    ),
  ],
  'U-QC-10': [
    LektionVideo(
      'https://www.youtube.com/watch?v=ycs2x6KlbrY',
      'Have you experienced your I-There?',
      'Monroe Institute',
      'Was Monroe mit „I-There“ meinte, erzählt vom Institut.',
      englisch: true,
    ),
  ],
  'U-QC-11': [
    LektionVideo(
      'https://www.youtube.com/watch?v=Qc-mqA0TkzQ',
      'Gateway Process Essentials: How to Use the Energy Conversion Box',
      'A Boy Named Sue',
      'Die Kiste für die Sorgen, Schritt für Schritt.',
      englisch: true,
    ),
  ],
  'U-QC-12': [
    LektionVideo(
      'https://www.youtube.com/watch?v=Uitje2noDtI',
      'Don’t Skip Resonant Tuning!',
      'Hemi-Sync',
      'Das Tönen zu Beginn, erklärt vom Hersteller.',
      englisch: true,
    ),
  ],
  'U-QC-13': [
    LektionVideo(
      'https://www.youtube.com/watch?v=8B6zpYJ2UR4',
      'Understanding the Resonant Energy Balloon in the Gateway Process',
      'A Boy Named Sue',
      'Wie man sich den Ballon vorstellt.',
      englisch: true,
    ),
  ],
  'U-QC-14': [
    LektionVideo(
      'https://www.youtube.com/watch?v=mlw-NqQJN38',
      'Gateway Process Tools: The Energy Bar Technique Explained',
      'A Boy Named Sue',
      'Die Vorstellung vom Energiestab.',
      englisch: true,
    ),
    LektionVideo(
      'https://www.youtube.com/watch?v=OqpM1kfHvGg',
      'What Is the Living Body Map? Gateway Process Explained',
      'A Boy Named Sue',
      'Die Körperkarte. Sie ersetzt keine Untersuchung.',
      englisch: true,
    ),
  ],
  'U-QC-15': [
    LektionVideo(
      'https://www.youtube.com/watch?v=-CyWsefN-HU',
      'The Gateway Experience Color Breathing Guided Meditation',
      'Creating The Calm',
      'Eine geführte Übung zum Mitmachen.',
      englisch: true,
    ),
  ],
  'U-QC-16': [
    LektionVideo(
      'https://www.youtube.com/watch?v=fFSq_kB9wVQ',
      'Gateway Tapes Patterning: What Actually Happened',
      'A Boy Named Sue',
      'Ein Anwender berichtet, was bei ihm geschah. Ein Bericht, kein '
          'Versuch.',
      englisch: true,
    ),
  ],
  'U-QC-17': [
    LektionVideo(
      'https://www.youtube.com/watch?v=Wly9_qN-jZ0',
      'The Gateway Process: the CIA’s Classified Space & Time Travel System',
      'The Why Files',
      'Unterhaltsam erzählt, mit der fehlenden Seite 25. Prüfe es am '
          'Original in der Lektion.',
      englisch: true,
    ),
  ],
  'U-QC-18': [
    LektionVideo(
      'https://www.youtube.com/watch?v=VgX9FUWYoBQ',
      'Gabriele Oettingen: Wie man konstruktiver Optimist wird',
      'Zukunftsinstitut',
      'Die Psychologin erforscht, wann Träumen hilft und wann es bremst.',
    ),
    LektionVideo(
      'https://www.youtube.com/watch?v=H7Sfo3lMB8c',
      'The Neuroscience of Manifestation',
      'Stanford',
      'Ein Gespräch der Universität Stanford.',
      englisch: true,
    ),
  ],
  'U-QC-19': [
    LektionVideo(
      'https://www.youtube.com/watch?v=KzjfWG2s3jM',
      'Progressive Muskelentspannung nach Jacobson im Liegen',
      'Simon Josef Eckert',
      'Anspannen und loslassen, eine gut erforschte Schwester dieser Übung.',
    ),
  ],
  'U-QC-20': [
    LektionVideo(
      'https://www.youtube.com/watch?v=bZzsatv9uPo',
      'Fragerunde Gabriele Oettingen: Mentale Schlüsselfaktoren für die '
          'Zukunft',
      'BildungsTV',
      'Wunsch, Ergebnis, Hindernis, Plan: Fragen an die Forscherin.',
    ),
  ],
  'U-QC-21': [
    LektionVideo(
      'https://www.youtube.com/watch?v=9nY3hu76SyU',
      'Inside The Military’s Secret Psychic Unit',
      'Real Stories',
      'Eine Dokumentation über die Fernwahrnehmer der US-Armee.',
      englisch: true,
    ),
    LektionVideo(
      'https://www.youtube.com/watch?v=2B6-TMuudqE',
      'The Stargate Project: When the CIA Dabbled with the Psychic',
      'Megaprojects',
      'Die Geschichte des Programms in Kurzform.',
      englisch: true,
    ),
  ],
  'U-QC-22': [
    LektionVideo(
      'https://www.youtube.com/watch?v=4XAicmPRHUA',
      'Controlled Remote Viewing Training With Ingo Swann, and the Origin of '
          'the CRV „Manuals“',
      'Dr. Paul H. Smith',
      'Paul H. Smith war selbst in der Einheit und erzählt von der '
          'Ausbildung.',
      englisch: true,
    ),
  ],
  'U-QC-23': [
    LektionVideo(
      'https://www.youtube.com/watch?v=hhFyVguwCv4',
      'Real-Life Psychic and Remote Viewer #1 for the CIA: Joe McMoneagle',
      'Shawn Ryan Clips',
      'Joe McMoneagle erzählt im Gespräch aus seiner Sicht.',
      englisch: true,
    ),
  ],
  'U-QC-24': [
    LektionVideo(
      'https://www.youtube.com/watch?v=l-iRWpC66og',
      'What Makes A Good Remote Viewing Target',
      'Teresa Frisch',
      'Wie man Zielbilder für einen eigenen Versuch auswählt.',
      englisch: true,
    ),
  ],
  'U-01': [
    LektionVideo(
      'https://www.youtube.com/watch?v=LWUhJftQfvk',
      'Der Urknall: Endlich verstehen, wie alles anfing',
      'Quarks',
      'Das Wissenschaftsmagazin des WDR.',
    ),
  ],
  'U-02': [
    LektionVideo(
      'https://www.youtube.com/watch?v=29jEyEo7--w',
      'Leben und Sterben der Sterne',
      'Harald Lesch, Urknall, Weltall und das Leben',
      'Vom Gasnebel bis zum weißen Zwerg.',
    ),
    LektionVideo(
      'https://www.youtube.com/watch?v=rstzFgmMSgs',
      'Sternengeschichten Folge 6: Vom Leben und Sterben der Sterne',
      'Sternengeschichten',
      'Zum Hören.',
    ),
  ],
  'U-03': [
    LektionVideo(
      'https://www.youtube.com/watch?v=zUPpvatXy9s',
      'Unser Sonnensystem und die Entstehung der Planeten, Teil 1',
      'Harald Lesch, Urknall, Weltall und das Leben',
      'Ein Vortrag im Hörsaal.',
    ),
    LektionVideo(
      'https://www.youtube.com/watch?v=odFZsxv2Ew4',
      'Planeten, Grundlagen',
      'Harald Lesch, Urknall, Weltall und das Leben',
      'Gasriesen und Felsplaneten.',
    ),
  ],
  'U-04': [
    LektionVideo(
      'https://www.youtube.com/watch?v=FYh4dWI-bqQ',
      'Ist die Zukunft schon Vergangenheit? Das Zeit-Paradox',
      'Dinge Erklärt, Kurzgesagt',
      'Ein Zeichentrickfilm über eine schwierige Frage.',
    ),
    LektionVideo(
      'https://www.youtube.com/watch?v=CRee28w7PGY',
      'Die Relativitätstheorie für Einsteiger',
      'Terra X Lesch & Co',
      'Harald Lesch erklärt Einsteins Idee.',
    ),
    LektionVideo(
      'https://t.me/ArchivWeltenBibliothek/1155',
      'Relativitätstheorie für Laien',
      'Videoarchiv der Weltenbibliothek',
      'Ein Video aus unserem Kanal. Länge: 36 Minuten.',
    ),
    LektionVideo(
      'https://t.me/ArchivWeltenBibliothek/695',
      'Ist Zeit nur eine Illusion?',
      'Videoarchiv der Weltenbibliothek',
      'Eine Sendung von ARTE in unserem Kanal. Länge: 52 Minuten.',
    ),
  ],
  'U-05': [
    LektionVideo(
      'https://www.youtube.com/watch?v=8kxijhQAmD4',
      'Offene Fragen der Physik: Warum Naturkonstanten feste Werte haben',
      'Harald Lesch, Urknall, Weltall und das Leben',
      'Eine Frage, auf die es noch keine Antwort gibt.',
    ),
    LektionVideo(
      'https://t.me/ArchivWeltenBibliothek/583',
      'Dr. Quantum im Flatland',
      'Videoarchiv der Weltenbibliothek',
      'Wie sähe die dritte Dimension für ein flaches Wesen aus?',
    ),
    LektionVideo(
      'https://t.me/ArchivWeltenBibliothek/449',
      'Die 11 Dimensionen',
      'Videoarchiv der Weltenbibliothek',
      'Die Idee der höheren Dimensionen. Länge: 15 Minuten.',
      englisch: true,
    ),
  ],
};
