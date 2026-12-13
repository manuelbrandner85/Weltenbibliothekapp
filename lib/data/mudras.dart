// Hand gestures with photos of real hands and of old statues. No drawings
// and no generated hands: every finger has to be where it belongs.

import 'akten/akten_modell.dart';

class Mudra {
  const Mudra(
      {required this.id,
      required this.name,
      required this.kurz,
      required this.sinn,
      required this.herkunft,
      required this.geschichte,
      required this.schritte,
      required this.wann,
      required this.bild});
  final String id;
  final String name;

  /// What the hands do, in a few words.
  final String kurz;
  final String sinn;
  final String herkunft;
  final String geschichte;
  final List<String> schritte;
  final String wann;
  final AktenBild bild;
}

const mudraRolle = AktenBild(
  datei: 'mudras/rolle.webp',
  breite: 1200,
  hoehe: 646,
  text: 'Japanische Bildrolle mit Handhaltungen, 11. bis 12. Jahrhundert.',
  herkunft: 'The Metropolitan Museum of Art, CC0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:%E7%99%BD%E6%8F%8F%E5%8D%B0%E7%9B%B8%E5%9B%B3%E5%B7%BB-Scroll_of_Mudras_MET_DP234314.jpg',
);

const mudraQuellen = [
  AktenQuelle('Mudra, Wikipedia', 'https://de.wikipedia.org/wiki/Mudra'),
  AktenQuelle(
      'Mudra, englische Wikipedia', 'https://en.wikipedia.org/wiki/Mudra'),
];

const List<Mudra> mudras = [
  Mudra(
    id: 'anjali',
    name: 'Anjali',
    kurz: 'Hände vor der Brust',
    sinn: 'Gruß, Dank und Sammlung',
    herkunft: 'Indien, heute in ganz Asien',
    geschichte:
        'In Indien begrüßt man sich so und sagt dazu Namaste. In Japan heißt die Geste Gassho, man macht sie vor dem Essen, im Tempel und beim Verabschieden. Auch die betenden Hände in Europa sehen genauso aus.',
    schritte: [
      'Leg beide Handflächen aneinander, die Finger zeigen nach oben.',
      'Halte die Hände vor die Mitte der Brust. Die Daumen berühren dich leicht.',
      'Lass die Schultern sinken und neige den Kopf ein wenig.',
      'Bleib drei ruhige Atemzüge so.',
    ],
    wann:
        'Am Anfang und am Ende einer Übung, vor dem Essen oder als stiller Dank.',
    bild: AktenBild(
      datei: 'mudras/anjali.webp',
      breite: 678,
      hoehe: 672,
      text:
          'Gefaltete Hände vor der Brust mit einer Gebetskette am Handgelenk.',
      herkunft: 'Barry Graham, gemeinfrei, Ausschnitt, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Dogo_3.jpg',
    ),
  ),
  Mudra(
    id: 'jnana',
    name: 'Jnana',
    kurz: 'Daumen und Zeigefinger als Ring',
    sinn: 'Wissen und Klarheit',
    herkunft: 'Yoga, Indien',
    geschichte:
        'Diese Haltung sieht man bei fast jedem Bild von Yoga und Meditation. Der Zeigefinger steht in vielen Deutungen für den einzelnen Menschen, der Daumen für das große Ganze. Zeigt die Handfläche nach oben, nennen viele sie Chin-Mudra.',
    schritte: [
      'Setz dich bequem und aufrecht hin.',
      'Leg die Handrücken locker auf die Knie.',
      'Führ die Spitzen von Daumen und Zeigefinger zusammen. Drück nicht, sie berühren sich nur.',
      'Die anderen drei Finger bleiben lang und entspannt.',
    ],
    wann: 'Beim Sitzen in Stille und bei ruhigen Atemübungen.',
    bild: AktenBild(
      datei: 'mudras/jnana.webp',
      breite: 1200,
      hoehe: 630,
      text: 'Eine rechte Hand, Daumen und Zeigefinger bilden einen Ring.',
      herkunft: 'Subcommandante, CC BY-SA 3.0, Ausschnitt, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Fingerjoga3066.jpg',
    ),
  ),
  Mudra(
    id: 'dhyana',
    name: 'Dhyana',
    kurz: 'Hände im Schoß',
    sinn: 'Stille und Meditation',
    herkunft: 'Buddhismus, Indien bis Japan',
    geschichte:
        'So sitzt der Buddha, wenn er meditiert. Im Zen legt man die Hände heute genauso in den Schoß. Beim großen Buddha von Kamakura siehst du eine Abwandlung: Dort sind die Zeigefinger aufgestellt und berühren die Daumen. Sie gehört zu Buddha Amida.',
    schritte: [
      'Leg eine Hand mit der Innenseite nach oben in den Schoß.',
      'Leg die andere Hand darauf, die Finger liegen übereinander. Oft liegt die rechte oben, im Zen die linke.',
      'Führ die Daumenspitzen zusammen, so leicht, als läge ein Blatt Papier dazwischen.',
      'Werden die Daumen schwer, merkst du, dass du müde wirst. Richte sie dann wieder auf.',
    ],
    wann: 'Für längeres Sitzen, weil die Arme ganz ausruhen können.',
    bild: AktenBild(
      datei: 'mudras/dhyana.webp',
      breite: 1200,
      hoehe: 652,
      text: 'Die Hände des großen Amida-Buddha im Kotoku-in in Kamakura.',
      herkunft:
          'Ethan Doyle White, CC BY-SA 4.0, Ausschnitt, Wikimedia Commons',
      url:
          'https://commons.wikimedia.org/wiki/File:Hands_of_Amida_Buddha_at_K%C5%8Dtoku-in.jpg',
    ),
  ),
  Mudra(
    id: 'abhaya',
    name: 'Abhaya',
    kurz: 'Erhobene offene Hand',
    sinn: 'Fürchte dich nicht',
    herkunft: 'Buddhismus und Hinduismus',
    geschichte:
        'Die offene Hand zeigt, dass niemand etwas zu befürchten hat. In einer alten Erzählung beruhigt der Buddha damit einen wütenden Elefanten. Auch Shiva und andere Götter halten eine Hand so.',
    schritte: [
      'Heb die rechte Hand bis auf Höhe der Schulter.',
      'Dreh die Handfläche nach vorn, die Finger zeigen nach oben und liegen aneinander.',
      'Die linke Hand ruht im Schoß oder hängt locker herab.',
      'Stell dir beim Ausatmen vor, dass du Ruhe nach vorn gibst.',
    ],
    wann: 'Wenn du dir oder anderen Mut machen möchtest.',
    bild: AktenBild(
      datei: 'mudras/abhaya.webp',
      breite: 853,
      hoehe: 1200,
      text: 'Rechte Hand eines Buddha aus Kalkstein, China, um 550 bis 560.',
      herkunft: 'The Metropolitan Museum of Art, CC0, Wikimedia Commons',
      url:
          'https://commons.wikimedia.org/wiki/File:%E5%8C%97%E9%BD%8A_%E5%8C%97%E9%9F%BF%E5%A0%82%E5%B1%B1%E5%8C%97%E7%AA%9F_%E7%9F%B3%E9%9B%95%E4%BD%9B%E6%89%8B%EF%BC%88%E7%9F%B3%E7%81%B0%E5%B2%A9%EF%BC%89-Right_Hand_of_Buddha_MET_DP170110.jpg',
    ),
  ),
  Mudra(
    id: 'varada',
    name: 'Varada',
    kurz: 'Offene Hand nach unten',
    sinn: 'Geben und Schenken',
    herkunft: 'Buddhismus und Hinduismus',
    geschichte:
        'Die Hand ist leer und offen, sie gibt etwas her. Die Grüne Tara auf dem Bild legt die rechte Hand so auf ihr Knie. In Tibet und Nepal gilt sie als Helferin, die schnell kommt.',
    schritte: [
      'Setz dich aufrecht hin und leg einen Handrücken auf das Knie.',
      'Öffne die Hand nach vorn, die Finger zeigen nach unten.',
      'Lass die Finger weich, als würde etwas aus der Hand gleiten.',
      'Denk an etwas, das du heute verschenken kannst, Zeit zählt auch.',
    ],
    wann: 'Wenn du dich in Großzügigkeit üben willst.',
    bild: AktenBild(
      datei: 'mudras/varada.webp',
      breite: 900,
      hoehe: 1200,
      text:
          'Grüne Tara aus Bronze, Nepal, 15. bis 16. Jahrhundert, Patan Museum.',
      herkunft: 'MiraclePotato, CC BY-SA 4.0, Ausschnitt, Wikimedia Commons',
      url:
          'https://commons.wikimedia.org/wiki/File:Green_Tara,_Patan_Museum.jpg',
    ),
  ),
  Mudra(
    id: 'bhumisparsha',
    name: 'Bhumisparsha',
    kurz: 'Die Erde berühren',
    sinn: 'Standhaft bleiben',
    herkunft: 'Buddhismus',
    geschichte:
        'In der Nacht seiner Erleuchtung wollte der Versucher Mara wissen, wer für Siddhartha zeugt. Siddhartha berührte den Boden und rief die Erde als Zeugin an. In Thailand sitzen die meisten Buddhas so.',
    schritte: [
      'Setz dich auf den Boden, die linke Hand liegt offen im Schoß.',
      'Leg die rechte Hand über das rechte Knie, der Handrücken zeigt nach vorn.',
      'Lass die Fingerspitzen zum Boden sinken. Reichen sie nicht ganz, ist das auch gut.',
      'Spür, wie der Boden dich trägt.',
    ],
    wann: 'Wenn du zweifelst und Halt suchst.',
    bild: AktenBild(
      datei: 'mudras/bhumisparsha.webp',
      breite: 900,
      hoehe: 1200,
      text: 'Die Hand des Buddha Phra Achana im Wat Si Chum, Sukhothai.',
      herkunft: 'Gzzz, CC BY-SA 4.0, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Hand_of_Wat_Si_Chum.jpg',
    ),
  ),
  Mudra(
    id: 'dharmachakra',
    name: 'Dharmachakra',
    kurz: 'Das Rad drehen',
    sinn: 'Lehren und Weitergeben',
    herkunft: 'Buddhismus',
    geschichte:
        'In Sarnath hielt der Buddha seine erste Rede. Man sagt, damit habe er das Rad der Lehre in Bewegung gesetzt. Die berühmteste Figur dazu steht noch heute im Museum von Sarnath, sie ist rund 1500 Jahre alt.',
    schritte: [
      'Bilde mit jeder Hand einen Ring aus Daumen und Zeigefinger.',
      'Heb beide Hände vor die Brust.',
      'Die rechte Handfläche zeigt nach vorn, die linke zu dir.',
      'Die beiden Ringe berühren sich, die anderen Finger bleiben locker gestreckt.',
    ],
    wann: 'Wenn du etwas erklären oder lernen möchtest.',
    bild: AktenBild(
      datei: 'mudras/dharmachakra.webp',
      breite: 834,
      hoehe: 826,
      text: 'Sitzender Buddha aus Sandstein, um 475, Museum Sarnath.',
      herkunft:
          'Phra Maha Devaprabhas Vajirañanamedhi, CC BY-SA 3.0, Ausschnitt, Wikimedia Commons',
      url:
          'https://commons.wikimedia.org/wiki/File:Buddha_in_Sarnath_Museum_(Dhammajak_Mutra)_(cropped).jpg',
    ),
  ),
  Mudra(
    id: 'vitarka',
    name: 'Vitarka',
    kurz: 'Erhobener Ring',
    sinn: 'Erklären und Besprechen',
    herkunft: 'Buddhismus',
    geschichte:
        'Wer etwas erklärt, hebt oft von selbst die Hand und legt Daumen und Zeigefinger zusammen. Genau das ist Vitarka. Auf dem Bild macht es der tibetische Lehrer Dilgo Khyentse Rinpoche im Jahr 1976.',
    schritte: [
      'Heb die rechte Hand vor die Brust oder bis zur Schulter.',
      'Dreh die Handfläche nach vorn.',
      'Führ Daumen und Zeigefinger zu einem Ring zusammen.',
      'Streck die anderen drei Finger nach oben.',
    ],
    wann: 'Zum Sammeln, bevor du etwas Wichtiges sagst.',
    bild: AktenBild(
      datei: 'mudras/vitarka.webp',
      breite: 965,
      hoehe: 1200,
      text: 'Dilgo Khyentse Rinpoche, 1976 in Seattle.',
      herkunft: 'Wonderlane, CC BY 2.0, Ausschnitt, Wikimedia Commons',
      url:
          'https://commons.wikimedia.org/wiki/File:HH_Dilgo_Khyentse_Rinpoche_displaying_the_vitarka_mudr%C4%81,_Teaching,_Giving_Instruction,_Reason,_Preaching,_Transmission_of_the_Dharma_mudra,_after_a_visit_to_the_Sakya_Dharma_Center,_1976,_SeaTac_Airport,_Seattle,_Washington,_USA.jpg',
    ),
  ),
  Mudra(
    id: 'varuna',
    name: 'Varuna',
    kurz: 'Daumen und kleiner Finger',
    sinn: 'Das Wasser',
    herkunft: 'Neuzeitliches Finger-Yoga',
    geschichte:
        'Im Finger-Yoga steht jeder Finger für ein Element, der kleine für das Wasser. Varuna ist der indische Gott des Wassers. Diese Haltung kommt aus Büchern des 20. Jahrhunderts, auf alten Figuren findet man sie kaum.',
    schritte: [
      'Leg die Hände mit den Innenflächen nach oben auf die Oberschenkel.',
      'Führ die Spitzen von Daumen und kleinem Finger zusammen.',
      'Zeige-, Mittel- und Ringfinger bleiben gestreckt, ohne Spannung.',
      'Atme einige Minuten ruhig weiter.',
    ],
    wann: 'Für eine kurze Pause, zum Beispiel neben einem Glas Wasser.',
    bild: AktenBild(
      datei: 'mudras/varuna.webp',
      breite: 1200,
      hoehe: 630,
      text: 'Eine Hand, deren Daumen den kleinen Finger berührt.',
      herkunft: 'Subcommandante, CC BY-SA 3.0, Ausschnitt, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Fingerjoga3082.jpg',
    ),
  ),
  Mudra(
    id: 'bodhyangi',
    name: 'Bodhyangi',
    kurz: 'Faust der Weisheit',
    sinn: 'Alles gehört zusammen',
    herkunft: 'Buddhismus in Korea und Japan',
    geschichte:
        'Eine Hand umschließt den Zeigefinger der anderen. So wird der Buddha Vairocana gezeigt, besonders in Korea und Japan. Die Geste heißt auch Faust der Weisheit oder Geste der sechs Elemente.',
    schritte: [
      'Ball beide Hände locker zur Faust.',
      'Streck den linken Zeigefinger nach oben.',
      'Umschließ ihn mit der rechten Hand.',
      'Halte beide Hände vor der Brust, die Ellbogen hängen locker.',
    ],
    wann: 'Wenn viele Gedanken durcheinandergehen und du sie sammeln willst.',
    bild: AktenBild(
      datei: 'mudras/bodhyangi.webp',
      breite: 990,
      hoehe: 1200,
      text:
          'Vairocana aus Eisen, Korea, etwa 9. bis 10. Jahrhundert, Nationalmuseum Seoul.',
      herkunft: 'Gary Todd, CC0, Ausschnitt, Wikimedia Commons',
      url:
          'https://commons.wikimedia.org/wiki/File:Iron_Vairocana_Buddha,_Late_Unified_Silla_to_Early_Goryeo_(17132422434).jpg',
    ),
  ),
  Mudra(
    id: 'uttarabodhi',
    name: 'Uttarabodhi',
    kurz: 'Zeigefinger nach oben',
    sinn: 'Wach und ausgerichtet',
    herkunft: 'Buddhismus',
    geschichte:
        'Die Hände sind verschränkt, nur die Zeigefinger zeigen zusammen nach oben. Der Name bedeutet etwa höchste Erleuchtung. Du siehst sie hier an einem Buddha im Tempel Fo Guang Shan in London.',
    schritte: [
      'Verschränk die Finger beider Hände vor der Brust.',
      'Streck die beiden Zeigefinger aus und leg sie aneinander, sie zeigen nach oben.',
      'Kreuz die Daumen oder leg sie nebeneinander.',
      'Atme ein und werde im Rücken lang, atme aus und lass die Schultern sinken.',
    ],
    wann: 'Als kurze Pause, wenn du dich müde fühlst.',
    bild: AktenBild(
      datei: 'mudras/uttarabodhi.webp',
      breite: 940,
      hoehe: 1200,
      text: 'Vergoldeter Buddha im Tempel Fo Guang Shan, London.',
      herkunft: 'Akuppa John Wigham, CC BY 2.0, Ausschnitt, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Buddha_(4618488018).jpg',
    ),
  ),
  Mudra(
    id: 'mandala',
    name: 'Mandala-Geste',
    kurz: 'Die ganze Welt schenken',
    sinn: 'Alles hergeben',
    herkunft: 'Tibetischer Buddhismus',
    geschichte:
        'Beim Mandala-Opfer verschenkt man in Gedanken die ganze Welt. Die beiden Ringfinger in der Mitte stehen für den Weltberg Meru, die Fingerpaare um ihn herum für die vier Kontinente. Viele halten dabei eine Gebetskette.',
    schritte: [
      'Dreh beide Handflächen nach oben und verschränk die Finger.',
      'Halte mit jedem Daumen die Spitze des gegenüberliegenden kleinen Fingers.',
      'Zieh mit jedem Zeigefinger den Mittelfinger der anderen Hand zu dir.',
      'Stell die beiden Ringfinger Rücken an Rücken senkrecht auf.',
    ],
    wann:
        'Sie braucht etwas Geduld. Lass dir Zeit, beim dritten Mal geht es leichter.',
    bild: AktenBild(
      datei: 'mudras/mandala.webp',
      breite: 1200,
      hoehe: 1034,
      text: 'Mandala-Geste mit Gebetskette im Kloster Tharlam, Kathmandu.',
      herkunft: 'Wonderlane, CC BY 2.0, Ausschnitt, Wikimedia Commons',
      url:
          'https://commons.wikimedia.org/wiki/File:Wonderlane,_Mandala_Offering_Mudra.jpg',
    ),
  ),
  Mudra(
    id: 'regen',
    name: 'Regen rufen',
    kurz: 'Beide Arme nach unten',
    sinn: 'Bitte um Regen',
    herkunft: 'Laos',
    geschichte:
        'Diese Haltung ist typisch für Laos. Der Buddha steht aufrecht, beide Arme liegen gerade am Körper, die Finger zeigen zur Erde. Auf dem Land ist Regen lebenswichtig, darum bittet man hier den Himmel um Wasser für die Felder.',
    schritte: [
      'Stell dich aufrecht hin, die Füße stehen nebeneinander.',
      'Lass beide Arme lang an den Seiten hängen.',
      'Streck die Finger zum Boden, die Handflächen zeigen zum Körper.',
      'Spür die Füße und atme ein paar Mal tief aus.',
    ],
    wann: 'Im Stehen, gern draußen und barfuß.',
    bild: AktenBild(
      datei: 'mudras/regen.webp',
      breite: 673,
      hoehe: 1200,
      text: 'Alte Buddhafigur im Haw Phra Kaew, Vientiane.',
      herkunft: 'Mx. Granger, CC0, Ausschnitt, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Calling_for_rain_2.jpg',
    ),
  ),
];
