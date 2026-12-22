// The one list of mantras in the app: the Mantra-Guide, the Mantra-Praxis,
// the Mantra-Bibliothek and the mantra of the day all read it.

library;

class MantraEntry {
  final String id;
  final String sanskrit; // ॐ नमः शिवाय
  final String translit; // Om Namah Shivaya
  final String pronunciation; // Om Nah-mah Shi-vai-ah
  final String simpleTranslation; // Verneigung vor Shiva (Bewusstsein)
  final String beginnerExplanation; // Was bedeutet das fuer mich?
  final List<String> effects; // 'Beruhigung','Mut','Konzentration'
  final List<String> situations; // 'Vor Auftritt','Beim Einschlafen'
  final int? recommendedReps; // 9/27/54/108
  final String emoji;

  /// Day of the week it belongs to in the practice, if any.
  final String? wochentag;

  /// Element it belongs to in the practice, if any.
  final String? element;

  /// What the voice says; else the pronunciation without remarks.
  final String? sprechText;

  /// Short meaning shown in the practice instead of the long explanation.
  final String? kurzSinn;

  /// How the mantra is written in capitals in the library. The counters of
  /// the library are saved under this text, so it never changes.
  final String? bibliothekText;

  const MantraEntry({
    required this.id,
    required this.sanskrit,
    required this.translit,
    required this.pronunciation,
    required this.simpleTranslation,
    required this.beginnerExplanation,
    required this.effects,
    required this.situations,
    this.recommendedReps,
    this.emoji = '🕉️',
    this.wochentag,
    this.element,
    this.sprechText,
    this.kurzSinn,
    this.bibliothekText,
  });

  /// The text in capitals in the library.
  String get bibliothek => bibliothekText ?? translit.toUpperCase();

  /// The syllables to speak along with, in their order. Hyphens and spaces
  /// of the pronunciation split them, remarks in brackets are left out.
  List<String> get silben {
    final quelle = (sprechText ?? pronunciation).split('(').first;
    return [
      for (final wort in quelle.split(RegExp(r'[\s.,]+')))
        for (final s in wort.split('-'))
          if (s.trim().isNotEmpty) s.trim(),
    ];
  }
}

const List<MantraEntry> mantraLibrary = [
  MantraEntry(
    id: 'om',
    sanskrit: 'ॐ',
    translit: 'OM (AUM)',
    pronunciation: 'Aaa-Uuu-Mmm (drei Klang-Phasen)',
    simpleTranslation: 'Der Urklang -- Vibration aus der alles entsteht',
    beginnerExplanation: 'Das einfachste und mächtigste Mantra. Wenn du nicht '
        'weißt womit anfangen: nimm OM. Drei Klangphasen (Aa-Uu-Mmm) entsprechen '
        'Schöpfung, Erhaltung, Auflösung. Jeder kann OM tönen -- selbst leise '
        'gedacht wirkt es.',
    effects: ['Beruhigung', 'Erdung', 'Meditation', 'Klarheit'],
    situations: [
      'Beim Einschlafen',
      'Vor Meditation',
      'Bei innerer Unruhe',
      'Beim Spazieren'
    ],
    recommendedReps: 108,
    emoji: '🕉️',
    wochentag: 'Alle Tage',
    element: 'Äther',
    sprechText: 'Aaa-Uuu-Mmm',
    kurzSinn:
        'Urklang des Universums · Brahman · Schöpfung-Erhaltung-Auflösung',
    bibliothekText: 'OM',
  ),
  MantraEntry(
    id: 'soham',
    sanskrit: 'सो ऽहम्',
    translit: 'So Ham',
    pronunciation: 'Sooo (Einatmen) - Hammm (Ausatmen)',
    simpleTranslation: 'Ich bin Das -- der natürliche Atem',
    beginnerExplanation: 'Das natürliche Atem-Mantra. Beim Einatmen denkst du '
        '"So", beim Ausatmen "Ham". Dein Atem macht das ohnehin schon -- du '
        'machst es nur bewusst. Perfekt für Anfänger und beim Einschlafen.',
    effects: ['Beruhigung', 'Schlaf', 'Atemarbeit', 'Sanfte Praxis'],
    situations: [
      'Beim Einschlafen',
      'Bei Schlafproblemen',
      'In der U-Bahn',
      'Bei Angst-Wellen',
      'Vor schwerem Gespräch'
    ],
    recommendedReps: 27,
    emoji: '🌬️',
    wochentag: 'Montag (Mond · Stille)',
    element: 'Wasser',
    sprechText: 'So Ham',
    kurzSinn: 'Ich bin Das · natürliches Atem-Mantra (Hamsa)',
  ),
  MantraEntry(
    id: 'omnamahshivaya',
    sanskrit: 'ॐ नमः शिवाय',
    translit: 'Om Namah Shivaya',
    pronunciation: 'Om Nah-mah Shi-vai-ah',
    simpleTranslation: 'Verneigung vor dem reinen Bewusstsein',
    beginnerExplanation: 'Eines der bekanntesten Mantras. Shiva ist hier kein '
        'Gott "da oben", sondern das reine Bewusstsein in dir. Du verneigst '
        'dich vor deinem eigenen tiefsten Wesen. Wirkt transformativ bei '
        'tiefen Lebensumbrüchen.',
    effects: ['Transformation', 'Loslassen', 'Mut', 'Spirituelle Vertiefung'],
    situations: [
      'Bei Lebenswende',
      'Nach Trennung',
      'Vor wichtiger Entscheidung',
      'Bei Sinnsuche'
    ],
    recommendedReps: 108,
    emoji: '🔱',
    wochentag: 'Montag (Shiva-Tag)',
    element: 'Äther',
    sprechText: 'Om Nah-mah Shi-vai-ah',
    kurzSinn: 'Verneigung vor Shiva · Bewusstsein selbst · Transformation',
  ),
  MantraEntry(
    id: 'manipadme',
    sanskrit: 'ॐ मणि पद्मे हूँ',
    translit: 'Om Mani Padme Hum',
    pronunciation: 'Om Mah-ni Pad-meh Hum',
    simpleTranslation: 'Das Juwel im Lotus -- universelles Mitgefühl',
    beginnerExplanation: 'Das Mitgefühls-Mantra des tibetischen Buddhismus. '
        'Du rufst die Qualität des Mitgefühls in dir wach -- für dich und '
        'für andere. Besonders schön wenn du wütend, urteilend oder hart '
        'gegen dich selbst bist.',
    effects: ['Mitgefühl', 'Selbstmitgefühl', 'Versöhnung', 'Sanftheit'],
    situations: [
      'Bei Streit',
      'Bei Selbstkritik',
      'Bei Trauer',
      'Beim Gehen mit anderen',
      'Vor Versöhnungs-Gespräch'
    ],
    recommendedReps: 108,
    emoji: '🪷',
    wochentag: 'Mittwoch (Bodhisattva-Praxis)',
    element: 'Wasser',
    sprechText: 'Om Mah-ni Pad-meh Hum',
    kurzSinn: 'Das Juwel im Lotus · Mitgefühl (Avalokiteshvara)',
  ),
  MantraEntry(
    id: 'gayatri',
    sanskrit: 'ॐ भूर्भुवः स्वः',
    translit: 'Gayatri-Mantra',
    pronunciation: 'Om Bhuur Bhuu-vah Sva-ha. Tat Sa-vee-tur Va-rein-yam.',
    simpleTranslation: 'Anrufung des Sonnen-Lichts -- Erleuchtung des Geistes',
    beginnerExplanation: 'Das älteste und ehrwürdigste Mantra der vedischen '
        'Tradition. Du rufst das Licht der Sonne in deinen Geist. '
        'Klassisch bei Sonnenaufgang gesungen. Wirkt klärend und erhebend.',
    effects: ['Klarheit', 'Erleuchtung', 'Konzentration', 'Morgenenergie'],
    situations: [
      'Morgens beim Aufstehen',
      'Vor Prüfung',
      'Vor wichtiger Arbeit',
      'Beim Lernen'
    ],
    recommendedReps: 27,
    emoji: '☀️',
    wochentag: 'Sonntag (Sonne)',
    element: 'Feuer',
    sprechText:
        'Om Bhuur Bhuu-vah Sva-ha. Tat Sa-vee-tur Va-rein-yam. Bhar-go De-vas-ya Dhee-ma-hi. Dhee-yo Yo Nah Pra-cho-da-yaat',
    kurzSinn: 'Erleuchte unseren Geist · Sonnen-Hymnus (Rigveda)',
    bibliothekText:
        'OM BHUR BHUVAH SVAHA, TAT SAVITUR VARENYAM, BHARGO DEVASYA DHIMAHI, DHIYO YO NAH PRACHODAYAT',
  ),
  MantraEntry(
    id: 'ganapati',
    sanskrit: 'ॐ गं गणपतये नमः',
    translit: 'Om Gam Ganapataye Namaha',
    pronunciation: 'Om Gam Ga-na-pa-tai-eh Na-ma-ha',
    simpleTranslation: 'Anrufung Ganeshas -- der die Hindernisse beseitigt',
    beginnerExplanation: 'Vor jedem Neubeginn klassisch gesungen. Ganesha (der '
        'Elefantenkopf-Gott) steht für die Beseitigung von Hindernissen. '
        'Innerlich gesehen: du räumst innere Blockaden weg.',
    effects: ['Neuanfang', 'Hindernis-Lösung', 'Mut', 'Klarheit'],
    situations: [
      'Vor neuem Projekt',
      'Vor Geschäftsstart',
      'Bei Blockade',
      'Vor Job-Wechsel',
      'Vor Umzug'
    ],
    recommendedReps: 108,
    emoji: '🐘',
    wochentag: 'Mittwoch (Merkur · neue Anfänge)',
    element: 'Erde',
    sprechText: 'Om Gam Ga-na-pa-tai-eh Na-ma-ha',
    kurzSinn:
        'Anrufung Ganeshas · Beseitiger der Hindernisse · vor jedem Beginnen',
  ),
  MantraEntry(
    id: 'shanti',
    sanskrit: 'ॐ शान्तिः शान्तिः शान्तिः',
    translit: 'Om Shanti Shanti Shanti',
    pronunciation: 'Om Shaaan-ti Shaaan-ti Shaaan-ti',
    simpleTranslation: 'Friede in Körper, Geist und Seele',
    beginnerExplanation:
        'Friedens-Mantra. Drei Shanti = Friede auf drei Ebenen '
        '(Körper, Geist, Seele). Ideal als Abschluss von Meditation oder '
        'wenn du zur Ruhe kommen willst.',
    effects: ['Friede', 'Beruhigung', 'Abschluss', 'Sanftheit'],
    situations: [
      'Nach stressigem Tag',
      'Vor dem Schlafen',
      'Nach Streit',
      'Als Meditations-Abschluss'
    ],
    recommendedReps: 9,
    emoji: '🕊️',
    wochentag: 'Freitag (Venus · Harmonie)',
    element: 'Luft',
    sprechText: 'Om Shaaan-ti Shaaan-ti Shaaan-ti',
    kurzSinn: 'Friede × 3 · Körper · Geist · Seele',
  ),
  MantraEntry(
    id: 'lokah',
    sanskrit: 'लोकाः समस्ताः सुखिनो भवन्तु',
    translit: 'Lokah Samastah Sukhino Bhavantu',
    pronunciation: 'Lo-kah Sa-mas-taah Sukh-ee-no Bha-van-tu',
    simpleTranslation: 'Mögen alle Wesen glücklich sein',
    beginnerExplanation: 'Wunsch für alle Wesen. Du sendest gutes mit deinem '
        'Atem in die Welt. Wirkt erstaunlich tief auch für dich selbst -- '
        'wenn du Gluck wünscht, wirst du selbst empfänglicher dafür.',
    effects: ['Mitgefühl', 'Verbundenheit', 'Freude', 'Großzügigkeit'],
    situations: [
      'Wenn du einsam bist',
      'Bei Frust mit anderen',
      'Beim Beten',
      'Bei Naturwanderung'
    ],
    recommendedReps: 27,
    emoji: '🌍',
    wochentag: 'Donnerstag (Jupiter · Wohlwollen)',
    element: 'Äther',
    sprechText: 'Lo-kah Sa-mas-taah Sukh-ee-no Bha-van-tu',
    kurzSinn: 'Mögen alle Wesen glücklich sein · universelle Heilsformel',
  ),
  // Neue Mantras (M-Erweiterung)
  MantraEntry(
    id: 'sat-nam',
    sanskrit: 'सत् नाम',
    translit: 'Sat Nam',
    pronunciation: 'Saaat Naaam',
    simpleTranslation: 'Wahrheit ist mein Name -- ich bin Wahrheit',
    beginnerExplanation: 'Kundalini-Yoga-Mantra. Sehr direkt: du erinnerst '
        'dich daran, dass dein innerstes Wesen wahr und echt ist. Bei '
        'Unsicherheit über dich selbst sehr klärend.',
    effects: ['Authentizität', 'Selbstvertrauen', 'Klarheit'],
    situations: [
      'Vor wichtigem Gespräch',
      'Bei Selbstzweifel',
      'Morgens als Affirmation'
    ],
    recommendedReps: 27,
    emoji: '💫',
  ),
  MantraEntry(
    id: 'om-shrim',
    sanskrit: 'ॐ श्रीं महालक्ष्म्यै नमः',
    translit: 'Om Shrim Mahalakshmiyei Namaha',
    pronunciation: 'Om Shriim Ma-ha-laksh-mi-jei Na-ma-ha',
    simpleTranslation: 'Anrufung der Fülle (Lakshmi-Mantra)',
    beginnerExplanation: 'Klassisches Wohlstands- und Fülle-Mantra. Lakshmi '
        'steht für Reichtum in allen Formen -- Liebe, Gesundheit, materiell. '
        'Bei chronischer Mangel-Stimmung sehr nützlich.',
    effects: ['Wohlstand', 'Fülle', 'Empfänglichkeit', 'Dankbarkeit'],
    situations: [
      'Bei Geldsorgen',
      'Vor Verhandlungen',
      'Bei Karriere-Themen',
      'Beim Vision-Boarding'
    ],
    recommendedReps: 108,
    emoji: '💰',
  ),
  MantraEntry(
    id: 'om-tare',
    sanskrit: 'ॐ तारे तुत्तारे तुरे स्वाहा',
    translit: 'Om Tare Tuttare Ture Soha',
    pronunciation: 'Om Ta-reh Tut-ta-reh Tu-reh So-ha',
    simpleTranslation: 'Anrufung von Tara -- der Mutter der Befreiung',
    beginnerExplanation: 'Tibetisches Mantra der Grünen Tara. Sie ist die '
        'schnelle, mitfühlende Beschützerin. Bei akuter Angst oder Panik '
        'sehr stark.',
    effects: ['Schutz', 'Mut', 'Angstauflösung', 'Sanftheit'],
    situations: [
      'Bei Angstattacke',
      'Bei Reise-Angst',
      'Bei Krankheit',
      'Bei Gefahr'
    ],
    recommendedReps: 108,
    emoji: '🛡️',
  ),
  MantraEntry(
    id: 'wahe-guru',
    sanskrit: 'वाहे गुरू',
    translit: 'Wahe Guru',
    pronunciation: 'Wa-heh Guu-ruu',
    simpleTranslation: 'Wow -- das Lehrende! Ehrfurcht vor der Weisheit',
    beginnerExplanation: 'Sikh-Mantra des Staunens. "Wahe" ist der Ausruf von '
        'Wow -- das tiefe Staunen vor dem Wunder des Lebens. Wenn du in '
        'Trockenheit lebst, erweckt es Lebendigkeit.',
    effects: ['Freude', 'Staunen', 'Ekstase', 'Lebendigkeit'],
    situations: [
      'Bei depressiver Stimmung',
      'Bei Routine-Stress',
      'Beim Naturerlebnis',
      'Vor wichtigem Erlebnis'
    ],
    recommendedReps: 27,
    emoji: '✨',
  ),
  // Short entries from the former Mantra-Bibliothek, now in the one list.
  MantraEntry(
    id: 'om-dum',
    sanskrit: 'ॐ दुं दुर्गायै नमः',
    translit: 'Om Dum Durgayei Namaha',
    pronunciation: 'Om Dum Dur-ga-jei Na-ma-ha',
    simpleTranslation: 'Verneigung vor Durga',
    beginnerExplanation: 'Durga steht in Indien für Mut und Schutz. Sprich das '
        'Mantra im Stehen, laut und in deinem eigenen Tempo.',
    effects: ['Mut', 'Schutz'],
    situations: ['Vor einer schwierigen Aufgabe'],
    recommendedReps: 27,
    bibliothekText: 'OM DUM DURGAYEI NAMAHA',
  ),
  MantraEntry(
    id: 'om-aim-sarasvatyei-namaha',
    sanskrit: 'Om Aim Sarasvatyei Namaha',
    translit: 'Om Aim Sarasvatyei Namaha',
    pronunciation: 'Om Aim Sarasvatyei Namaha',
    simpleTranslation: 'Verneigung vor Sarasvati',
    beginnerExplanation: 'Lernen, Sprache und Kunst.',
    effects: [],
    situations: [],
    bibliothekText: 'OM AIM SARASVATYEI NAMAHA',
  ),
  MantraEntry(
    id: 'om-krim-kalikayei-namaha',
    sanskrit: 'Om Krim Kalikayei Namaha',
    translit: 'Om Krim Kalikayei Namaha',
    pronunciation: 'Om Krim Kalikayei Namaha',
    simpleTranslation: 'Verneigung vor Kali',
    beginnerExplanation: 'Loslassen und Wandlung.',
    effects: [],
    situations: [],
    bibliothekText: 'OM KRIM KALIKAYEI NAMAHA',
  ),
  MantraEntry(
    id: 'om-namo-narayanaya',
    sanskrit: 'Om Namo Narayanaya',
    translit: 'Om Namo Narayanaya',
    pronunciation: 'Om Namo Narayanaya',
    simpleTranslation: 'Verneigung vor Narayana (Vishnu)',
    beginnerExplanation: 'Vertrauen und Geborgenheit.',
    effects: [],
    situations: [],
    bibliothekText: 'OM NAMO NARAYANAYA',
  ),
  MantraEntry(
    id: 'om-namo-bhagavate-vasudevaya',
    sanskrit: 'Om Namo Bhagavate Vasudevaya',
    translit: 'Om Namo Bhagavate Vasudevaya',
    pronunciation: 'Om Namo Bhagavate Vasudevaya',
    simpleTranslation: 'Verneigung vor dem göttlichen Vasudeva (Krishna)',
    beginnerExplanation: 'Hingabe und Freiheit.',
    effects: [],
    situations: [],
    bibliothekText: 'OM NAMO BHAGAVATE VASUDEVAYA',
  ),
  MantraEntry(
    id: 'hare-krishna-hare-krishna',
    sanskrit:
        'Hare Krishna Hare Krishna, Krishna Krishna Hare Hare, Hare Rama Hare Rama, Rama Rama Hare Hare',
    translit:
        'Hare Krishna Hare Krishna, Krishna Krishna Hare Hare, Hare Rama Hare Rama, Rama Rama Hare Hare',
    pronunciation:
        'Hare Krishna Hare Krishna, Krishna Krishna Hare Hare, Hare Rama Hare Rama, Rama Rama Hare Hare',
    simpleTranslation: 'Anrufung von Hari, Krishna und Rama',
    beginnerExplanation: 'Freude und Hingabe.',
    effects: [],
    situations: [],
    bibliothekText:
        'HARE KRISHNA HARE KRISHNA, KRISHNA KRISHNA HARE HARE, HARE RAMA HARE RAMA, RAMA RAMA HARE HARE',
  ),
  MantraEntry(
    id: 'om-sri-ramaya-namaha',
    sanskrit: 'Om Sri Ramaya Namaha',
    translit: 'Om Sri Ramaya Namaha',
    pronunciation: 'Om Sri Ramaya Namaha',
    simpleTranslation: 'Verneigung vor Rama',
    beginnerExplanation: 'Aufrichtigkeit und innere Kraft.',
    effects: [],
    situations: [],
    bibliothekText: 'OM SRI RAMAYA NAMAHA',
  ),
  MantraEntry(
    id: 'om-sri-hanumate-namaha',
    sanskrit: 'Om Sri Hanumate Namaha',
    translit: 'Om Sri Hanumate Namaha',
    pronunciation: 'Om Sri Hanumate Namaha',
    simpleTranslation: 'Verneigung vor Hanuman',
    beginnerExplanation: 'Ausdauer, Treue und Kraft.',
    effects: [],
    situations: [],
    bibliothekText: 'OM SRI HANUMATE NAMAHA',
  ),
  MantraEntry(
    id: 'om-suryaya-namaha',
    sanskrit: 'Om Suryaya Namaha',
    translit: 'Om Suryaya Namaha',
    pronunciation: 'Om Suryaya Namaha',
    simpleTranslation: 'Verneigung vor der Sonne',
    beginnerExplanation: 'Lebenskraft am Morgen.',
    effects: [],
    situations: [],
    bibliothekText: 'OM SURYAYA NAMAHA',
  ),
  MantraEntry(
    id: 'om-chandraya-namaha',
    sanskrit: 'Om Chandraya Namaha',
    translit: 'Om Chandraya Namaha',
    pronunciation: 'Om Chandraya Namaha',
    simpleTranslation: 'Verneigung vor dem Mond',
    beginnerExplanation: 'Ruhe und Gefühl.',
    effects: [],
    situations: [],
    bibliothekText: 'OM CHANDRAYA NAMAHA',
  ),
  MantraEntry(
    id: 'om-tryambakam-yajamahe-sugandhim',
    sanskrit:
        'Om Tryambakam Yajamahe, Sugandhim Pushtivardhanam, Urvarukamiva Bandhanan, Mrityor Mukshiya Mamritat',
    translit:
        'Om Tryambakam Yajamahe, Sugandhim Pushtivardhanam, Urvarukamiva Bandhanan, Mrityor Mukshiya Mamritat',
    pronunciation:
        'Om Tryambakam Yajamahe, Sugandhim Pushtivardhanam, Urvarukamiva Bandhanan, Mrityor Mukshiya Mamritat',
    simpleTranslation:
        'Mahamrityunjaya-Mantra: Anrufung des dreiäugigen Shiva um Befreiung',
    beginnerExplanation: 'Heilung und Zuversicht.',
    effects: [],
    situations: [],
    bibliothekText:
        'OM TRYAMBAKAM YAJAMAHE, SUGANDHIM PUSHTIVARDHANAM, URVARUKAMIVA BANDHANAN, MRITYOR MUKSHIYA MAMRITAT',
  ),
  MantraEntry(
    id: 'asato-ma-sad-gamaya',
    sanskrit:
        'Asato Ma Sad Gamaya, Tamaso Ma Jyotir Gamaya, Mrityor Ma Amritam Gamaya',
    translit:
        'Asato Ma Sad Gamaya, Tamaso Ma Jyotir Gamaya, Mrityor Ma Amritam Gamaya',
    pronunciation:
        'Asato Ma Sad Gamaya, Tamaso Ma Jyotir Gamaya, Mrityor Ma Amritam Gamaya',
    simpleTranslation:
        'Führe mich vom Unwirklichen zum Wirklichen, vom Dunkel zum Licht, vom Tod zur Unsterblichkeit',
    beginnerExplanation: 'Innere Führung.',
    effects: [],
    situations: [],
    bibliothekText:
        'ASATO MA SAD GAMAYA, TAMASO MA JYOTIR GAMAYA, MRITYOR MA AMRITAM GAMAYA',
  ),
  MantraEntry(
    id: 'aham-brahmasmi',
    sanskrit: 'Aham Brahmasmi',
    translit: 'Aham Brahmasmi',
    pronunciation: 'Aham Brahmasmi',
    simpleTranslation: 'Ich bin Brahman',
    beginnerExplanation: 'Einheit von Selbst und Ganzem.',
    effects: [],
    situations: [],
    bibliothekText: 'AHAM BRAHMASMI',
  ),
  MantraEntry(
    id: 'tat-tvam-asi',
    sanskrit: 'Tat Tvam Asi',
    translit: 'Tat Tvam Asi',
    pronunciation: 'Tat Tvam Asi',
    simpleTranslation: 'Das bist du',
    beginnerExplanation: 'Sich selbst im anderen erkennen.',
    effects: [],
    situations: [],
    bibliothekText: 'TAT TVAM ASI',
  ),
  MantraEntry(
    id: 'om-ah-hum-vajra',
    sanskrit: 'Om Ah Hum Vajra Guru Padma Siddhi Hum',
    translit: 'Om Ah Hum Vajra Guru Padma Siddhi Hum',
    pronunciation: 'Om Ah Hum Vajra Guru Padma Siddhi Hum',
    simpleTranslation: 'Anrufung von Padmasambhava',
    beginnerExplanation: 'Kraft auf dem spirituellen Weg.',
    effects: [],
    situations: [],
    bibliothekText: 'OM AH HUM VAJRA GURU PADMA SIDDHI HUM',
  ),
  MantraEntry(
    id: 'om-a-ra-pa',
    sanskrit: 'Om A Ra Pa Tsa Na Dhih',
    translit: 'Om A Ra Pa Tsa Na Dhih',
    pronunciation: 'Om A Ra Pa Tsa Na Dhih',
    simpleTranslation: 'Mantra des Manjushri',
    beginnerExplanation: 'Weisheit und klares Denken.',
    effects: [],
    situations: [],
    bibliothekText: 'OM A RA PA TSA NA DHIH',
  ),
  MantraEntry(
    id: 'tayata-om-bekandze-bekandze',
    sanskrit: 'Tayata Om Bekandze Bekandze Maha Bekandze Radza Samudgate Soha',
    translit: 'Tayata Om Bekandze Bekandze Maha Bekandze Radza Samudgate Soha',
    pronunciation:
        'Tayata Om Bekandze Bekandze Maha Bekandze Radza Samudgate Soha',
    simpleTranslation: 'Mantra des Medizinbuddha',
    beginnerExplanation: 'Heilung und Mitgefühl.',
    effects: [],
    situations: [],
    bibliothekText:
        'TAYATA OM BEKANDZE BEKANDZE MAHA BEKANDZE RADZA SAMUDGATE SOHA',
  ),
  MantraEntry(
    id: 'gate-gate-paragate-parasamgate',
    sanskrit: 'Gate Gate Paragate Parasamgate Bodhi Svaha',
    translit: 'Gate Gate Paragate Parasamgate Bodhi Svaha',
    pronunciation: 'Gate Gate Paragate Parasamgate Bodhi Svaha',
    simpleTranslation:
        'Gegangen, gegangen, hinübergegangen, ganz hinübergegangen, Erwachen',
    beginnerExplanation: 'Herz-Sutra: Loslassen und Einsicht.',
    effects: [],
    situations: [],
    bibliothekText: 'GATE GATE PARAGATE PARASAMGATE BODHI SVAHA',
  ),
  MantraEntry(
    id: 'namu-amida-butsu',
    sanskrit: 'Namu Amida Butsu',
    translit: 'Namu Amida Butsu',
    pronunciation: 'Namu Amida Butsu',
    simpleTranslation: 'Ich nehme Zuflucht zu Amida Buddha',
    beginnerExplanation: 'Vertrauen und Dankbarkeit.',
    effects: [],
    situations: [],
    bibliothekText: 'NAMU AMIDA BUTSU',
  ),
  MantraEntry(
    id: 'namu-myoho-renge-kyo',
    sanskrit: 'Namu Myoho Renge Kyo',
    translit: 'Namu Myoho Renge Kyo',
    pronunciation: 'Namu Myoho Renge Kyo',
    simpleTranslation: 'Hingabe an das Lotos-Sutra',
    beginnerExplanation: 'Entschlossenheit und Lebensmut.',
    effects: [],
    situations: [],
    bibliothekText: 'NAMU MYOHO RENGE KYO',
  ),
];

/// Alle einzigartigen Wirkungen aus der Datenbank.
List<String> get allMantraEffects {
  final set = <String>{};
  for (final m in mantraLibrary) {
    set.addAll(m.effects);
  }
  return set.toList()..sort();
}

/// Alle einzigartigen Situationen.
List<String> get allMantraSituations {
  final set = <String>{};
  for (final m in mantraLibrary) {
    set.addAll(m.situations);
  }
  return set.toList()..sort();
}

/// Mantras gefiltert nach Wirkung.
List<MantraEntry> mantrasForEffect(String effect) =>
    mantraLibrary.where((m) => m.effects.contains(effect)).toList();

/// Mantras gefiltert nach Situation.
List<MantraEntry> mantrasForSituation(String s) =>
    mantraLibrary.where((m) => m.situations.contains(s)).toList();

// ── 21-Tage-Beruhigungs-Praxis ────────────────────────────────────────
// Bereich M6: Anfaenger-Plan, leichte Steigerung.
const List<Map<String, String>> mantraJourney21Days = [
  {'day': '1', 'mantra': 'om', 'focus': 'Erste Berührung', 'reps': '9'},
  {'day': '2', 'mantra': 'om', 'focus': 'Atem spüren', 'reps': '9'},
  {'day': '3', 'mantra': 'soham', 'focus': 'Atem als Mantra', 'reps': '27'},
  {'day': '4', 'mantra': 'soham', 'focus': 'Beim Einschlafen', 'reps': '27'},
  {'day': '5', 'mantra': 'shanti', 'focus': 'Frieden-Schluss', 'reps': '9'},
  {'day': '6', 'mantra': 'om', 'focus': 'Vor dem Frühstück', 'reps': '27'},
  {'day': '7', 'mantra': 'soham', 'focus': '7-Tage-Reflexion', 'reps': '27'},
  {'day': '8', 'mantra': 'manipadme', 'focus': 'Selbstmitgefühl', 'reps': '27'},
  {
    'day': '9',
    'mantra': 'manipadme',
    'focus': 'Anderen wohlgesonnen',
    'reps': '27'
  },
  {'day': '10', 'mantra': 'lokah', 'focus': 'Wünsche für alle', 'reps': '27'},
  {'day': '11', 'mantra': 'om', 'focus': 'Vertiefen', 'reps': '54'},
  {
    'day': '12',
    'mantra': 'soham',
    'focus': 'Stille zwischen Atem',
    'reps': '54'
  },
  {
    'day': '13',
    'mantra': 'shanti',
    'focus': 'Friede mit dem Tag',
    'reps': '27'
  },
  {
    'day': '14',
    'mantra': 'manipadme',
    'focus': '2-Wochen-Reflexion',
    'reps': '54'
  },
  {'day': '15', 'mantra': 'om-tare', 'focus': 'Schutz für dich', 'reps': '27'},
  {'day': '16', 'mantra': 'lokah', 'focus': 'Welt-Heilsformel', 'reps': '27'},
  {'day': '17', 'mantra': 'wahe-guru', 'focus': 'Staunen', 'reps': '27'},
  {'day': '18', 'mantra': 'soham', 'focus': 'Tiefer Atem', 'reps': '108'},
  {
    'day': '19',
    'mantra': 'manipadme',
    'focus': 'Volles Mitgefühl',
    'reps': '108'
  },
  {'day': '20', 'mantra': 'om', 'focus': 'Mit allem verbunden', 'reps': '108'},
  {
    'day': '21',
    'mantra': 'shanti',
    'focus': 'Abschluss & Friede',
    'reps': '108'
  },
];
