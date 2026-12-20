// Plants of visions: history, rites, effect, risks and the law in Germany.
// Own words after Erowid, PsychonautWiki and Wikipedia. On purpose there is
// no preparation, extraction or dose anywhere in this file.

import '../akten/akten_modell.dart';

class Visionspflanze {
  const Visionspflanze({
    required this.id,
    required this.name,
    required this.lat,
    required this.kurz,
    required this.herkunft,
    required this.geschichte,
    required this.wirkung,
    required this.risiken,
    required this.recht,
    required this.bild,
    required this.quellen,
  });

  final String id;
  final String name;
  final String lat;

  /// One sentence for the list.
  final String kurz;

  /// Where and by whom it was used.
  final String herkunft;
  final List<String> geschichte;
  final String wirkung;

  /// What goes wrong, and how people protect themselves.
  final String risiken;

  /// The law in Germany, as of December 2026.
  final String recht;
  final AktenBild bild;
  final List<AktenQuelle> quellen;
}

/// Rules that hold for every plant of this list.
const visionsGrundregeln = <String>[
  'Set und Setting: Wie es dir geht und wo du bist, prägt das Erlebnis mehr '
      'als die Pflanze. Angst, Trauer oder Streit verstärken sich.',
  'Nie allein: Eine nüchterne Begleitperson, der du vertraust, bleibt die '
      'ganze Zeit dabei.',
  'Nichts mischen: Mehrere Mittel, Alkohol oder Medikamente zusammen sind '
      'die häufigste Ursache für Notfälle. Wer Antidepressiva nimmt, muss '
      'besonders aufpassen.',
  'Psychosen in der Familie, Herzleiden, Schwangerschaft: Dann lieber gar '
      'nicht.',
  'Bei Krampfanfall, Bewusstlosigkeit, Atemnot oder starker Verwirrung '
      'sofort 112 rufen und sagen, was genommen wurde. Ehrlichkeit rettet '
      'Leben, Sanitäter rufen nicht die Polizei.',
];

const visionsHinweis = 'Das hier ist Wissen über Geschichte und Kultur, keine '
    'Aufforderung. Viele dieser Pflanzen sind in Deutschland verboten oder '
    'giftig. Mengen und Zubereitungen nennen wir bewusst nicht.';

const _pw = 'https://psychonautwiki.org/wiki/';
const _ero = 'https://erowid.org/';
const _wiki = 'https://de.wikipedia.org/wiki/';

const visionsPflanzen = <Visionspflanze>[
  Visionspflanze(
    id: 'ayahuasca',
    name: 'Ayahuasca',
    lat: 'Banisteriopsis caapi',
    kurz: 'Der Ranken-Trank aus dem Amazonas',
    herkunft: 'Amazonasgebiet in Peru, Brasilien, Kolumbien und Ecuador',
    geschichte: [
      'Ayahuasca heißt in der Sprache Quechua etwa „Ranke der Seelen“. Völker '
          'am Amazonas trinken den Sud seit Jahrhunderten. Ein Heiler, der '
          'Curandero, leitet die Zeremonie in der Nacht und singt dabei '
          'Lieder, die Icaros heißen.',
      'Der Sud verbindet zwei Pflanzen. Die Ranke hemmt ein Enzym im Darm. '
          'Erst dadurch wirkt der Stoff DMT aus den Blättern eines Strauchs. '
          'Wie die Menschen diese Verbindung unter Tausenden Pflanzen fanden, '
          'ist bis heute ein Rätsel.',
      'In Brasilien entstanden im 20. Jahrhundert Kirchen wie Santo Daime '
          'und União do Vegetal, die den Trank als Sakrament nutzen. Dort ist '
          'das für Religionsgemeinschaften erlaubt.',
    ],
    wirkung: 'Nach Übelkeit und Erbrechen, das als Reinigung gilt, folgen '
        'mehrere Stunden mit Bildern hinter geschlossenen Augen, Gefühlen '
        'und Erinnerungen. Studien untersuchen den Trank bei Depression und '
        'Sucht, belegt ist eine Heilwirkung noch nicht.',
    risiken: 'Lebensgefährlich mit Antidepressiva (SSRI), manchen '
        'Erkältungsmitteln und Aufputschmitteln: Es droht ein '
        'Serotonin-Syndrom. Blutdruck und Puls steigen. Bei sogenannten '
        'Retreats für Touristen kam es zu Todesfällen und Übergriffen, '
        'deshalb nie bei Unbekannten ohne Prüfung.',
    recht: 'In Deutschland verboten, weil DMT im Betäubungsmittelgesetz '
        'steht. Auch Einfuhr ist strafbar.',
    bild: AktenBild(
        datei: 'heilkunde/ent_ayahuasca.webp',
        breite: 800,
        hoehe: 600,
        text: 'Die Ranke Banisteriopsis caapi mit grünen Blättern und '
            'Namensschild',
        herkunft: 'Wowbobwow12, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Caapi.jpg'),
    quellen: [
      AktenQuelle('PsychonautWiki: Ayahuasca (englisch)', '${_pw}Ayahuasca'),
      AktenQuelle(
          'Erowid: Ayahuasca (englisch)', '${_ero}chemicals/ayahuasca/'),
      AktenQuelle('Wikipedia: Ayahuasca', '${_wiki}Ayahuasca'),
    ],
  ),
  Visionspflanze(
    id: 'psilocybin',
    name: 'Zauberpilze',
    lat: 'Psilocybe',
    kurz: 'Die heiligen Pilze Mexikos',
    herkunft: 'Weltweit, besonders bekannt aus Mexiko',
    geschichte: [
      'Die Azteken nannten die Pilze Teonanácatl, „Fleisch der Götter“. '
          'Spanische Mönche beschrieben im 16. Jahrhundert entsetzt, wie sie '
          'bei Festen gegessen wurden, und verboten sie.',
      'Im Hochland von Oaxaca hielt sich das Wissen im Verborgenen. Die '
          'Heilerin María Sabina ließ 1955 den Bankier Gordon Wasson an einer '
          'Nachtzeremonie teilnehmen. Sein Bericht im Magazin Life machte die '
          'Pilze weltberühmt und brachte Scharen von Fremden in ihr Dorf, '
          'was sie später bereute.',
      'Der Schweizer Chemiker Albert Hofmann fand 1958 den Wirkstoff '
          'Psilocybin. Heute erforschen Kliniken ihn gegen schwere '
          'Depressionen. Australien erlaubt seit 2023 Ärzten, ihn in der '
          'Therapie einzusetzen.',
    ],
    wirkung: 'Für einige Stunden verändern sich Sehen, Zeitgefühl und '
        'Denken. Viele berichten von tiefen Einsichten, andere von großer '
        'Angst. Was überwiegt, hängt stark von Stimmung und Umgebung ab.',
    risiken: 'Die größte Gefahr ist die Verwechslung: Beim Sammeln kann man '
        'tödlich giftige Pilze wie den Gifthäubling erwischen. Angstzustände '
        'können zu gefährlichem Verhalten führen. Bei Veranlagung kann eine '
        'Psychose ausbrechen.',
    recht: 'In Deutschland verboten, Pilze und Pilzteile stehen im '
        'Betäubungsmittelgesetz.',
    bild: AktenBild(
        datei: 'heilkunde/ent_psilocybin.webp',
        breite: 800,
        hoehe: 533,
        text: 'Mehrere Pilze der Art Psilocybe cubensis auf feuchtem Boden '
            'in Mexiko',
        herkunft: 'Alan Rockefeller, CC BY-SA 4.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Cubensis_Xalapa.jpg'),
    quellen: [
      AktenQuelle('PsychonautWiki: Psilocybin mushrooms (englisch)',
          '${_pw}Psilocybin_mushrooms'),
      AktenQuelle('Erowid: Psilocybin Mushrooms (englisch)',
          '${_ero}plants/mushrooms/'),
      AktenQuelle('Wikipedia: María Sabina', '${_wiki}María_Sabina'),
    ],
  ),
  Visionspflanze(
    id: 'peyote',
    name: 'Peyote',
    lat: 'Lophophora williamsii',
    kurz: 'Der kleine Kaktus der Huichol',
    herkunft: 'Wüsten im Norden Mexikos und im Süden von Texas',
    geschichte: [
      'Funde aus Höhlen in Texas zeigen, dass Menschen Peyote schon vor über '
          '5000 Jahren nutzten. Für das Volk der Huichol ist der Kaktus ein '
          'Teil ihres Gottes. Jedes Jahr pilgern sie Hunderte Kilometer in die '
          'Wüste Wirikuta, um ihn zu sammeln.',
      'Im 19. Jahrhundert verbreitete sich der Kult unter den Völkern '
          'Nordamerikas. Daraus wurde die Native American Church, die Peyote '
          'als Sakrament verwendet. Nach langen Gerichtsstreits ist das ihren '
          'Mitgliedern in den USA heute erlaubt.',
    ],
    wirkung: 'Der Wirkstoff Meskalin löst nach einer Phase von Übelkeit '
        'stundenlang leuchtende Farben, Muster und starke Gefühle aus.',
    risiken: 'Starke Übelkeit, Herzrasen und hoher Blutdruck. Der Kaktus '
        'wächst nur wenige Millimeter im Jahr und ist durch Raubbau '
        'gefährdet.',
    recht: 'Meskalin ist in Deutschland verboten. Den Kaktus als Zierpflanze '
        'zu halten, ist erlaubt, ihn zum Rausch zu nutzen, strafbar.',
    bild: AktenBild(
        datei: 'heilkunde/ent_peyote.webp',
        breite: 960,
        hoehe: 637,
        text: 'Mehrere runde, graugrüne Peyote-Kakteen ohne Stacheln',
        herkunft: 'gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Peyote_Cactus.jpg'),
    quellen: [
      AktenQuelle('PsychonautWiki: Mescaline (englisch)', '${_pw}Mescaline'),
      AktenQuelle('Erowid: Peyote (englisch)', '${_ero}plants/peyote/'),
      AktenQuelle('Wikipedia: Peyote', '${_wiki}Peyote'),
    ],
  ),
  Visionspflanze(
    id: 'sanpedro',
    name: 'San-Pedro-Kaktus',
    lat: 'Echinopsis pachanoi',
    kurz: 'Der Kaktus der Anden, benannt nach dem Himmelspförtner',
    herkunft: 'Anden in Peru und Ecuador',
    geschichte: [
      'Am Tempel von Chavín de Huántar in Peru, gebaut um 900 vor Christus, '
          'hält eine Steinfigur einen Kaktus in der Hand. Der Kaktus ist also '
          'seit fast 3000 Jahren Teil von Ritualen.',
      'Nach der Eroberung durch Spanien gaben ihm Heiler einen christlichen '
          'Namen: San Pedro, der heilige Petrus, der die Schlüssel zum Himmel '
          'hält. So konnten sie ihre Zeremonien vor der Kirche tarnen. Bis '
          'heute halten Curanderos im Norden Perus nächtliche Heilrituale, '
          'die Mesa heißen.',
    ],
    wirkung: 'Wie Peyote enthält er Meskalin. Die Wirkung beginnt langsam und '
        'hält viele Stunden an.',
    risiken: 'Übelkeit, Herzklopfen, Blutdruckanstieg. Bei Herzkrankheiten '
        'gefährlich. Sehr lange Wirkung, die man nicht abbrechen kann.',
    recht: 'Der Kaktus ist als Zierpflanze in Gartencentern erhältlich. Ihn '
        'zum Rausch zu verwenden, ist nach dem Betäubungsmittelgesetz '
        'strafbar.',
    bild: AktenBild(
        datei: 'heilkunde/ent_sanpedro.webp',
        breite: 960,
        hoehe: 1280,
        text: 'Hohe, säulenförmige San-Pedro-Kakteen in einem Garten',
        herkunft: 'Forest und Kim Starr, CC BY 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Starr_070320-5799_Echinopsis_pachanoi.jpg'),
    quellen: [
      AktenQuelle('PsychonautWiki: Mescaline (englisch)', '${_pw}Mescaline'),
      AktenQuelle('Erowid: Kakteen (englisch)', '${_ero}plants/cacti/'),
      AktenQuelle(
          'Wikipedia: Echinopsis pachanoi', '${_wiki}Echinopsis_pachanoi'),
    ],
  ),
  Visionspflanze(
    id: 'fliegenpilz',
    name: 'Fliegenpilz',
    lat: 'Amanita muscaria',
    kurz: 'Rot mit weißen Punkten, der Pilz der Schamanen Sibiriens',
    herkunft: 'Wälder der ganzen Nordhalbkugel, auch in Deutschland',
    geschichte: [
      'Bei Völkern in Sibirien wie den Korjaken nutzten Schamanen den Pilz, '
          'um mit Geistern zu reden. Reisende berichteten im 18. Jahrhundert, '
          'dass sogar der Urin derer getrunken wurde, die ihn gegessen '
          'hatten, weil der Wirkstoff ihn unverändert verlässt.',
      'Gordon Wasson vermutete 1968, der geheimnisvolle Trank Soma aus den '
          'alten Veden Indiens sei aus Fliegenpilzen gemacht. Bewiesen ist '
          'das nicht. Auch die Vorstellung vom Weihnachtsmann im rot-weißen '
          'Mantel wird gern mit dem Pilz verbunden, Belege dafür fehlen.',
    ],
    wirkung: 'Die Stoffe Muscimol und Ibotensäure machen benommen, '
        'traumartig und oft sehr schläfrig. Mit Psilocybin-Pilzen hat das '
        'wenig zu tun.',
    risiken: 'Giftig: Erbrechen, Verwirrung, Krampfanfälle, Bewusstlosigkeit. '
        'Gefährlich ist auch die Verwechslung mit dem noch giftigeren '
        'Pantherpilz. Bei Verdacht den Giftnotruf anrufen.',
    recht: 'In Deutschland nicht verboten. Lebensmittelbehörden warnen vor '
        'Fliegenpilz-Produkten aus dem Netz.',
    bild: AktenBild(
        datei: 'heilkunde/ent_fliegenpilz.webp',
        breite: 720,
        hoehe: 540,
        text: 'Mehrere rote Fliegenpilze mit weißen Flocken auf dem '
            'Waldboden',
        herkunft: 'Kieran Roy Powell, CC BY 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Amanita_muscaria_Aberystwyth_2023.jpg'),
    quellen: [
      AktenQuelle('PsychonautWiki: Amanita muscaria (englisch)',
          '${_pw}Amanita_muscaria'),
      AktenQuelle('Erowid: Amanitas (englisch)', '${_ero}plants/amanitas/'),
      AktenQuelle('Wikipedia: Fliegenpilz', '${_wiki}Fliegenpilz'),
    ],
  ),
  Visionspflanze(
    id: 'iboga',
    name: 'Iboga',
    lat: 'Tabernanthe iboga',
    kurz: 'Die Wurzel der Bwiti aus Gabun',
    herkunft: 'Regenwälder in Gabun und Kamerun',
    geschichte: [
      'Für die Religion Bwiti in Gabun ist die Wurzelrinde heilig. Junge '
          'Menschen nehmen sie bei der Einweihung in einer langen Nacht mit '
          'Trommeln, Tänzen und Gesängen. Sie sollen dabei ihren Ahnen '
          'begegnen und ihr Leben von außen sehen.',
      'In den 1960er Jahren entdeckte der Amerikaner Howard Lotsof, dass der '
          'Wirkstoff Ibogain seine Sucht nach Heroin beendete. Seitdem gibt '
          'es Kliniken, vor allem in Mexiko, die Ibogain gegen Sucht '
          'anbieten. Eine Zulassung als Medikament gibt es nirgends in der EU.',
    ],
    wirkung: 'Sehr lange, oft über einen Tag, mit traumartigen Rückblicken '
        'auf das eigene Leben, danach Erschöpfung.',
    risiken: 'Ibogain kann den Herzrhythmus gefährlich stören. Es sind '
        'Todesfälle belegt, auch in Kliniken. Ohne ärztliche Überwachung '
        'mit Herz-Monitor ist es lebensgefährlich.',
    recht: 'Ibogain steht in Deutschland nicht im Betäubungsmittelgesetz, ist '
        'aber nicht als Arzneimittel zugelassen.',
    bild: AktenBild(
        datei: 'heilkunde/ent_iboga.webp',
        breite: 800,
        hoehe: 1200,
        text: 'Ein Iboga-Strauch mit länglichen orangefarbenen Früchten',
        herkunft: 'Marco Schmidt, CC BY-SA 2.5, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Tabernanthe_iboga_MS_4098.jpg'),
    quellen: [
      AktenQuelle('PsychonautWiki: Ibogaine (englisch)', '${_pw}Ibogaine'),
      AktenQuelle('Erowid: Iboga (englisch)', '${_ero}plants/iboga/'),
      AktenQuelle('Wikipedia: Bwiti', '${_wiki}Bwiti'),
    ],
  ),
  Visionspflanze(
    id: 'hexenkraeuter',
    name: 'Hexenkräuter',
    lat: 'Hyoscyamus niger und Verwandte',
    kurz:
        'Bilsenkraut, Stechapfel und Tollkirsche, die Zutaten der Hexensalben',
    herkunft: 'Europa, als Unkraut an Wegen und auf Schutt',
    geschichte: [
      'Bilsenkraut, Stechapfel, Tollkirsche und Alraune gehören zu den '
          'Nachtschattengewächsen. Schon die Germanen sollen Bilsenkraut ins '
          'Bier gemischt haben. Das Reinheitsgebot von 1516 verbot später '
          'alle Zutaten außer Gerste, Hopfen und Wasser.',
      'In den Hexenprozessen der frühen Neuzeit tauchten Salben auf, mit '
          'denen Frauen angeblich zum Hexensabbat flogen. Forscher vermuten, '
          'dass die Kräuter beim Einreiben Träume vom Fliegen auslösten. Was '
          'Geständnis unter Folter war und was echt, lässt sich kaum trennen.',
    ],
    wirkung: 'Die Stoffe Scopolamin und Atropin lösen keine Visionen im '
        'schönen Sinn aus, sondern ein Delirium: Man sieht Dinge, die nicht '
        'da sind, und erinnert sich danach kaum.',
    risiken: 'Hochgiftig. Schon kleine Mengen führen zu Herzrasen, Fieber, '
        'Verwirrung und Atemlähmung. Jedes Jahr landen Menschen deshalb auf '
        'der Intensivstation. Das ist die gefährlichste Gruppe dieser Liste.',
    recht: 'Die Pflanzen selbst sind nicht verboten, wachsen wild und dürfen '
        'als Zierpflanze gehalten werden.',
    bild: AktenBild(
        datei: 'heilkunde/ent_bilsenkraut.webp',
        breite: 481,
        hoehe: 587,
        text: 'Alte Zeichnung des Schwarzen Bilsenkrauts mit Blüten und '
            'Samenkapseln',
        herkunft: 'Franz Eugen Köhler, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Hyoscyamus_niger_-_K%C3%B6hler%E2%80%93s_Medizinal-Pflanzen-073.jpg'),
    quellen: [
      AktenQuelle(
          'PsychonautWiki: Scopolamine (englisch)', '${_pw}Scopolamine'),
      AktenQuelle('Erowid: Henbane (englisch)', '${_ero}plants/henbane/'),
      AktenQuelle('Wikipedia: Hexensalbe', '${_wiki}Hexensalbe'),
    ],
  ),
  Visionspflanze(
    id: 'kava',
    name: 'Kava',
    lat: 'Piper methysticum',
    kurz: 'Das Getränk der Versöhnung in der Südsee',
    herkunft: 'Inseln im Pazifik wie Fidschi, Vanuatu, Samoa und Tonga',
    geschichte: [
      'Auf den Inseln des Pazifiks wird Kava seit über 3000 Jahren getrunken. '
          'Bei Zeremonien empfängt man so Gäste, schließt Frieden und ehrt '
          'Häuptlinge. Wer eingeladen wird, klatscht, trinkt die Schale in '
          'einem Zug und sagt „Bula“.',
      'James Cook beschrieb das Getränk 1777. Heute gibt es auf Fidschi und '
          'in Hawaii Kava-Bars, in denen man sich abends trifft wie anderswo '
          'in der Kneipe.',
    ],
    wirkung: 'Entspannt, löst Angst und macht gesellig, ohne den Kopf zu '
        'vernebeln. Visionen gibt es keine.',
    risiken: 'In seltenen Fällen Leberschäden, besonders zusammen mit Alkohol '
        'oder Medikamenten. Bei Lebererkrankungen meiden.',
    recht: 'Das Bundesinstitut für Arzneimittel nahm Kava-Arzneien 2002 wegen '
        'Leberschäden vom Markt. Das Verwaltungsgericht Köln hob das 2014 '
        'auf. Im Handel ist Kava heute trotzdem selten.',
    bild: AktenBild(
        datei: 'heilkunde/ent_kava.webp',
        breite: 960,
        hoehe: 720,
        text: 'Große herzförmige Blätter der Kava-Pflanze',
        herkunft: 'Forest und Kim Starr, CC BY 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Starr_070515-7054_Piper_methysticum.jpg'),
    quellen: [
      AktenQuelle('PsychonautWiki: Kava (englisch)', '${_pw}Kava'),
      AktenQuelle('Erowid: Kava (englisch)', '${_ero}plants/kava/'),
      AktenQuelle('Wikipedia: Kava', '${_wiki}Kava'),
    ],
  ),
  Visionspflanze(
    id: 'hanf',
    name: 'Hanf',
    lat: 'Cannabis sativa',
    kurz: 'Seit Jahrtausenden Faser, Medizin und Rauschmittel',
    herkunft: 'Zentralasien, heute weltweit',
    geschichte: [
      'In einem Grab in den Pamir-Bergen in China fanden Forscher Holzschalen '
          'mit Spuren verbrannten Hanfs, etwa 2500 Jahre alt. Der griechische '
          'Geschichtsschreiber Herodot berichtete, dass die Skythen Hanfsamen '
          'auf heißen Steinen verbrannten und vor Freude heulten.',
      'In Indien gehört Bhang, ein Getränk aus Hanf, zum Fest Holi und wird '
          'mit dem Gott Shiva verbunden. Hanf war zugleich jahrhundertelang '
          'die wichtigste Faser für Seile und Segel.',
    ],
    wirkung: 'Entspannt, verändert Wahrnehmung und Zeitgefühl, macht hungrig. '
        'Hohe Mengen können Herzrasen und Panik auslösen.',
    risiken: 'Bei Jugendlichen kann regelmäßiger Konsum die Entwicklung des '
        'Gehirns stören. Bei Veranlagung steigt das Risiko für Psychosen. '
        'Abhängigkeit ist möglich. Nie bekifft Auto fahren.',
    recht: 'Seit April 2024 dürfen Erwachsene in Deutschland bis zu 25 Gramm '
        'mitführen, zu Hause bis zu 50 Gramm besitzen und drei Pflanzen '
        'anbauen. Für Jugendliche bleibt es verboten.',
    bild: AktenBild(
        datei: 'heilkunde/ent_hanf.webp',
        breite: 960,
        hoehe: 1279,
        text: 'Eine Hanfpflanze mit gefingerten Blättern im Freien',
        herkunft: 'Thayne Tuason, CC BY-SA 4.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Cannabis_sativa_2.jpg'),
    quellen: [
      AktenQuelle('PsychonautWiki: Cannabis (englisch)', '${_pw}Cannabis'),
      AktenQuelle('Erowid: Cannabis (englisch)', '${_ero}plants/cannabis/'),
      AktenQuelle(
          'Wikipedia: Konsumcannabisgesetz', '${_wiki}Konsumcannabisgesetz'),
    ],
  ),
];
