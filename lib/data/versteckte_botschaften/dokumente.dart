// Topics about war, state, boycotts and subliminal messages. Pages under [quellen] were opened and
// read in December 2026; [links] say themselves what we could not check.

import '../akten/akten_modell.dart';
import 'modelle.dart';

/// The six pages of the CIA paper, served from pages_extra/botschaften/.
const ciaSeiten = 6;
String ciaSeite(int n) => 'botschaften/cia_unterschwellig_$n.webp';
const ciaOriginal =
    'https://www.cia.gov/resources/csi/static/Potential-of-Subliminal-Perception.pdf';

const _kriegsproduktion = BotschaftQuelle(
    'Wikipedia (englisch): Disneys Kriegsproduktion',
    'https://en.wikipedia.org/wiki/Walt_Disney%27s_World_War_II_propaganda_production');

const themaFbi = DokumentThema(
  id: 'fbi',
  titel: 'Walt Disney, das FBI und der Kongress',
  kurz: 'Informant oder hilfsbereiter Kontakt?',
  foto: 'assets/images/tools/vorhang_leaks.webp',
  abschnitte: [
    DokumentAbschnitt(
      'Was ein Buch 1993 behauptete',
      'Der Autor Marc Eliot beschrieb Walt Disney als Informanten des FBI '
          'von 1940 bis 1966. Er stützte sich auf Akten, in denen viel '
          'geschwärzt ist. Welche Namen Disney genannt haben soll, lasse '
          'sich daraus nicht ablesen. Das FBI habe Disneyland nutzen '
          'dürfen, Disney habe im FBI-Hauptquartier drehen dürfen.',
      [
        BotschaftQuelle('Deseret News / AP, 7.5.1993',
            'https://www.deseret.com/1993/5/7/19045538/disney-was-an-fbi-informant-for-3-decades-biographer-says'),
        BotschaftQuelle('Euronews, 10.11.2023',
            'https://www.euronews.com/culture/2023/11/10/did-you-know-that-walt-disney-was-a-spy-for-the-fbi'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/hoover_1940.webp',
          breite: 500,
          hoehe: 625,
          text: 'J. Edgar Hoover, Leiter des FBI, im April 1940 in seinem '
              'Büro.',
          herkunft: 'Harris & Ewing, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:J._Edgar_Hoover,_Dir._of_F.B.I.,_in_his_office,_April_1940_LCCN2016877385.jpg',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Was andere in denselben Akten lesen',
      'Der Eintrag „SAC Contact“ von 1954 bezeichne nur einen '
          'hilfsbereiten Ansprechpartner, keinen Spitzel. Die Akte handle '
          'überwiegend davon, dass sich das FBI über seine Darstellung in '
          'zwei Disney-Filmen beschwerte.',
      [
        BotschaftQuelle('CBR: Was in der Akte steht',
            'https://www.cbr.com/walt-disney-fbi-informant-seriously/'),
      ],
    ),
    DokumentAbschnitt(
      'Die Aussage vor dem Kongress 1947',
      'Am 24. Oktober 1947 sagte Disney vor dem Ausschuss für '
          'unamerikanische Umtriebe aus. Für den Streik in seinem Studio von '
          '1941 machte er Kommunisten verantwortlich. Er nannte auch '
          'Menschen, die seiner Meinung nach dazugehörten. Ihre Namen '
          'stehen hier nicht, weil es nur seine Meinung über andere war.',
      [
        BotschaftQuelle('Wortlaut der Aussage, encyclopedia.com',
            'https://encyclopedia.com/history/dictionaries-thesauruses-pictures-and-press-releases/testimony-walter-e-disney-house-committee-un-american-activities-24-october-1947'),
      ],
    ),
  ],
  links: [
    BotschaftLink(
      'FBI-Archiv: Akte Walter Elias Disney',
      'https://vault.fbi.gov/walter-elias-disney',
      'Hier stellt das FBI die Akte selbst bereit. Wir konnten die Seite '
          'bei unserer Prüfung nicht öffnen. Was oben steht, stammt aus den '
          'genannten Berichten, nicht aus der Akte.',
    ),
  ],
);

const themaKrieg = DokumentThema(
  id: 'krieg',
  titel: 'Trickfilm als Propaganda',
  kurz: 'Disney arbeitet im Zweiten Weltkrieg für den Staat',
  foto: 'assets/images/tools/materie_propaganda.webp',
  abschnitte: [
    DokumentAbschnitt(
      'Ein Studio im Krieg',
      'Am 8. Dezember 1941, einen Tag nach dem Angriff auf Pearl Harbor, '
          'ging es um einen Vertrag mit der Marine über 20 Filme für 90.000 '
          'Dollar. Später arbeiteten über 90 Prozent der Belegschaft für '
          'Aufträge aus dem Krieg.',
      [_kriegsproduktion],
      originale: [
        AktenBild(
          datei: 'botschaften/abzeichen.webp',
          breite: 500,
          hoehe: 594,
          text: 'Entwurf von Disney für ein Abzeichen der '
              'US-Marineinfanterie, 17. Flugabwehrbataillon.',
          herkunft: 'Bildzitat: Abzeichen, Walt Disney Studio, Zweiter '
              'Weltkrieg, © Disney, Archiv des US Marine Corps, CC BY 2.0',
          url:
              'https://commons.wikimedia.org/wiki/File:17th_AAA_Battalion_insignia.jpg',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Steuern zahlen mit Donald Duck',
      '„The New Spirit“ (1942) warb im Auftrag von Finanzminister Henry '
          'Morgenthau dafür, die Steuern zu zahlen. Der Minister wollte lieber '
          'einen erfundenen Durchschnittsbürger als Donald, Disney setzte sich '
          'durch. Der Kongress weigerte sich, die 80.000 Dollar zu bezahlen. '
          'Die Fortsetzung „The Spirit of ’43“ sahen rund 26 Millionen '
          'Menschen. In einer Gallup-Umfrage sagten 37 Prozent, der Film habe '
          'sie beeinflusst.',
      [
        _kriegsproduktion,
        BotschaftQuelle('Wikipedia (englisch): The New Spirit',
            'https://en.wikipedia.org/wiki/The_New_Spirit'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/spirit_43.webp',
          breite: 800,
          hoehe: 600,
          text: 'Filmbild aus „The Spirit of ’43“: Die sparsame Ente im '
              'Schottenrock mahnt Donald, Geld für die Steuern zurückzulegen.',
          herkunft: 'Bildzitat: „The Spirit of ’43“, 1943, Disney für das '
              'US-Finanzministerium, in den USA gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:Spirit_43_-_Scrooge_-_Oncle_Picsou_-_Garrepa.JPG',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Spott und Warnung',
      '„Der Fuehrer’s Face“ kam am 1. Januar 1943 heraus und bekam einen '
          'Oscar. Zwei Wochen später folgte „Education for Death“ nach dem Buch '
          'eines amerikanischen Lehrers, der lange in Deutschland gelebt '
          'hatte. Es zeigt, wie ein Junge zum gehorsamen Soldaten erzogen '
          'wird. Hier war die Botschaft nicht versteckt, sie war der Zweck.',
      [
        BotschaftQuelle('Walt Disney Family Museum: Der Fuehrer’s Face',
            'https://www.waltdisney.org/blog/der-fuehrers-face'),
        BotschaftQuelle('Wikipedia (englisch): Education for Death',
            'https://en.wikipedia.org/wiki/Education_for_Death'),
      ],
    ),
    DokumentAbschnitt(
      'Ein Film für den Luftkrieg',
      '„Victory Through Air Power“ (Juli 1943) warb für den Krieg mit weit '
          'fliegenden Bombern. Disney bezahlte den Film selbst und machte '
          'Verlust. Oft heißt es, Churchill und Roosevelt hätten ihn in '
          'Quebec gesehen und danach ihre Pläne geändert. Das erzählten '
          'Disney und der Buchautor. Ein Historiker suchte in vielen Archiven '
          'und fand keinen Beleg für die Vorführung. Die gemeinsamen '
          'Luftangriffe hatten außerdem schon zwei Monate vorher begonnen.',
      [
        BotschaftQuelle('Churchill-Gesellschaft: Sahen sie den Film?',
            'https://winstonchurchill.org/publications/finest-hour/finest-hour-185/the-artist-and-the-aviator-the-case-for-churchill-and-roosevelt-viewing-victory-through-air-power/'),
        BotschaftQuelle('Walt Disney Family Museum: Entstehung und Wirkung',
            'https://waltdisney.org/blog/walt-disneys-victory-through-air-power-behind-scenes-look-making-and-impact-film'),
        BotschaftQuelle('Wikipedia (englisch): Victory Through Air Power',
            'https://en.wikipedia.org/wiki/Victory_Through_Air_Power_(film)'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/quebec_1943.webp',
          breite: 1280,
          hoehe: 1008,
          text: 'Quebec, August 1943: Roosevelt und Churchill mit ihren '
              'Gastgebern. Ob sie dort den Film sahen, ist die Frage.',
          herkunft: 'War Office, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:The_Quebec_Conference,_Canada,_August_1943_TR1347.jpg',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Mit Wernher von Braun ins All',
      'Ab 1954 beriet der Raketeningenieur Wernher von Braun das Studio bei '
          'drei Fernsehfilmen über die Raumfahrt. Den ersten, „Man in Space“, '
          'sahen am 9. März 1955 rund 40 Millionen Menschen. Im Krieg hatte '
          'von Braun für Nazi-Deutschland die Rakete V2 entwickelt, bei deren '
          'Bau Tausende Zwangsarbeiter starben. Danach holten ihn die USA '
          'heimlich ins Land. Für ihn waren die Filme eine Gelegenheit, für '
          'die Raumfahrt zu werben.',
      [
        BotschaftQuelle('Wikipedia (englisch): Wernher von Braun',
            'https://en.wikipedia.org/wiki/Wernher_von_Braun'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/braun_1954.webp',
          breite: 1009,
          hoehe: 1280,
          text: 'Walt Disney und Wernher von Braun 1954 mit dem Modell eines '
              'Raumschiffs.',
          herkunft: 'NASA, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:Walt_Disney_and_Dr._Wernher_von_Braun_-_GPN-2000-000060.jpg',
        ),
      ],
    ),
  ],
  links: [
    BotschaftLink(
      'Internet Archive: The New Spirit (1942)',
      'https://archive.org/details/TheNewSpirit',
      'Der Film beim Internet Archive, auf Englisch. Dort steht, er sei '
          'gemeinfrei. Das ist die Angabe der Person, die ihn hochgeladen '
          'hat. Ob das auch in Deutschland gilt, wissen wir nicht, deshalb '
          'nur der Link.',
    ),
  ],
);

const themaBoykott = DokumentThema(
  id: 'boykott',
  titel: 'Acht Jahre Boykott und eine Klage',
  kurz: 'Wer protestierte und worum es dabei ging',
  foto: 'assets/images/tools/materie_medien.webp',
  abschnitte: [
    DokumentAbschnitt(
      'Der Boykott der Southern Baptists',
      'Die Southern Baptists, eine große Kirche in den USA, riefen im Juni '
          '1997 zum Boykott von Disney auf und beendeten ihn im Juni 2005. '
          'Ihr Grund waren nicht versteckte Bilder. Sie störte, wie das '
          'Unternehmen Homosexualität, Untreue und Ehebruch darstellte.',
      [
        BotschaftQuelle('Southern Baptist Convention: erster Beschluss',
            'https://www.sbc.net/resource-library/resolutions/resolution-on-moral-stewardship-and-the-disney-company/'),
        BotschaftQuelle('Southern Baptist Convention: Beschluss zum Ende',
            'https://www.sbc.net/resource-library/resolutions/on-the-disney-boycott/'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/baptisten_1978.webp',
          breite: 1280,
          hoehe: 877,
          text: 'Eine große Versammlung der Baptisten in Atlanta, Juni 1978, '
              'mit Präsident Jimmy Carter. Knapp 20 Jahre später beschlossen '
              'die Southern Baptists den Boykott.',
          herkunft: 'Weißes Haus, Nationalarchiv der USA, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:Jimmy_Carter_and_Rosalynn_Carter_at_the_Southern_Baptist_Convention_in_Atlanta,_GA._-_NARA_-_179897.tif',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Wer die Vorwürfe von 1995 erhob',
      'Die American Life League boykottierte Disney schon, bevor sie über '
          'den Staub im König der Löwen sprach. Anlass war der Spielfilm '
          '„Priest“.',
      [
        BotschaftQuelle('Spokesman-Review, 31.8.1995',
            'https://www.spokesman.com/stories/1995/aug/31/sex-scene-in-lion-king-upsets-group-conservatives/'),
      ],
    ),
  ],
  links: [
    BotschaftLink(
      'Eine Klage gegen Disney (1996)',
      'https://repository.law.miami.edu/umeslr/vol13/iss2/5',
      'In Arkansas wurde wegen Disney-Kassetten geklagt. Diese Seite einer '
          'juristischen Zeitschrift verzeichnet die Entscheidung von 1996. '
          'Den Text konnten wir nicht öffnen, deshalb sagen wir nichts über '
          'den Ausgang.',
    ),
  ],
);

const themaUnterschwellig = DokumentThema(
  id: 'unterschwellig',
  titel: 'Wirkt, was man nicht bemerkt?',
  kurz: 'Popcorn im Kino, ein CIA-Papier und Gesichter in Wolken',
  foto: 'assets/images/tools/materie_manipulation.webp',
  mitCiaPapier: true,
  abschnitte: [
    DokumentAbschnitt(
      'Das Popcorn-Experiment',
      '1957 erklärte der Werbefachmann James Vicary, er habe in einem Kino '
          'Werbesätze für eine Dreitausendstelsekunde eingeblendet. Bei '
          '45.699 Besuchern sei der Verkauf von Popcorn um 57,5 Prozent '
          'gestiegen, der von Cola um 18,1 Prozent. Der Kinoleiter sagte, '
          'es habe keinen solchen Versuch gegeben. 1962 nannte Vicary selbst '
          'die Sache einen Trick, seine Daten seien zu klein, um etwas zu '
          'bedeuten.',
      [
        BotschaftQuelle('Wikipedia (englisch): James Vicary',
            'https://en.wikipedia.org/wiki/James_Vicary'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/ki_popcorn.webp',
          breite: 1120,
          hoehe: 832,
          text: 'Popcorn an der Kinokasse, wie es um 1957 ausgesehen haben '
              'kann. Ein Foto von Vicarys Versuch gibt es nicht.',
          herkunft: 'Nachgestellt mit KI, kein freies Original',
          url: '',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Was Versuche im Labor fanden',
      'In einer Studie von 2006 sahen Menschen am Bildschirm für 23 '
          'Tausendstelsekunden den Namen eines Eistees. Wer durstig war, '
          'wählte ihn danach öfter. Wer keinen Durst hatte, ließ sich nicht '
          'beeinflussen. Die Wirkung war kurz und knüpfte an ein Bedürfnis '
          'an, das schon da war.',
      [
        BotschaftQuelle(
            'Scientific American: die Kraft versteckter Botschaften',
            'https://www.scientificamerican.com/article/the-subtle-power-of-hidden-messages/'),
      ],
    ),
    DokumentAbschnitt(
      'Was die CIA davon hielt',
      'Richard Gafford schrieb für die hauseigene Zeitschrift der CIA einen '
          'damals geheimen Aufsatz darüber, ob sich Menschen so steuern '
          'ließen. Er erwähnt das Popcorn-Experiment und bemängelt große '
          'Gedankensprünge. Im Labor brauche es lange Vorbereitung und die '
          'Mithilfe der Person. Die Schwelle sei bei jedem anders, und '
          'manche täten das Gegenteil. Sein Schluss: Der praktische Nutzen '
          'sei äußerst begrenzt. Das Papier trägt den Vermerk „Freigegeben '
          '1994“. Du kannst es unten lesen.',
      [
        BotschaftQuelle(
            'CIA, Studies in Intelligence: Original (PDF)', ciaOriginal),
        BotschaftQuelle('CIA: Seite zum Aufsatz',
            'https://www.cia.gov/resources/csi/studies-in-intelligence/archives/vol-2-no-2/the-operational-potential-of-subliminal-perception/'),
      ],
    ),
    DokumentAbschnitt(
      'Gesichter, wo keine sind',
      'Das Gehirn findet Gesichter auch in Wolken oder Steckdosen. '
          'Fachleute sagen dazu Pareidolie. Eine Studie von 2020 zeigte: '
          'Solche Scheingesichter verarbeitet das Gehirn zuerst fast wie '
          'echte, nach etwa einer Viertelsekunde wie gewöhnliche Dinge. Die '
          'Studie handelt von Gesichtern, nicht von Disney-Filmen. Ob '
          'dasselbe bei Staub und Türmen geschieht, zeigt sie nicht.',
      [
        BotschaftQuelle(
            'Wardle u. a. 2020, Nature Communications (Kurzfassung)',
            'https://ideas.repec.org/a/nat/natcom/v11y2020i1d10.1038_s41467-020-18325-8.html'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/mars_1976.webp',
          breite: 500,
          hoehe: 369,
          text: 'Aufnahme der Raumsonde Viking 1 vom 25. Juli 1976. Viele '
              'sahen im Hügel oben ein Gesicht.',
          herkunft: 'NASA, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:Martian_face_viking.jpg',
        ),
        AktenBild(
          datei: 'botschaften/steckdose.webp',
          breite: 809,
          hoehe: 838,
          text: 'Eine alte Steckdose an einer Scheune in Göttingen.',
          herkunft: 'Nadar13a, CC BY-SA 4.0',
          url:
              'https://commons.wikimedia.org/wiki/File:Historische_Steckdose_an_der_Au%C3%9Fenmauer_einer_alten_Scheune_zu_G%C3%B6ttingen.jpg',
        ),
      ],
    ),
  ],
  links: [
    BotschaftLink(
      'Video von TED-Ed',
      'https://www.youtube.com/watch?v=zpOoBtFNYuw',
      'Englisch, öffnet YouTube. Die Forscherin Susan G. Wardle erklärt, '
          'warum wir Gesichter in Dingen sehen. Wir haben nur geprüft, dass '
          'es das Video gibt.',
    ),
    BotschaftLink(
      'Video von Vox',
      'https://www.youtube.com/watch?v=E1dMloUfN1o',
      'Englisch, öffnet YouTube. Wir haben nur geprüft, dass es das Video '
          'gibt.',
    ),
    BotschaftLink(
      'Video mit dem Zeichner Tom Bancroft',
      'https://www.youtube.com/watch?v=pRHi-MOvGP0',
      'Englisch, öffnet YouTube. Wir haben nur geprüft, dass es das Video '
          'gibt.',
    ),
  ],
);

const _familienmuseumReise = BotschaftQuelle(
    'Walt Disney Family Museum: die Reise',
    'https://www.waltdisney.org/blog/walt-and-goodwill-tour');

const themaSuedamerika = DokumentThema(
  id: 'suedamerika',
  titel: 'Die Reise nach Südamerika',
  kurz: 'Micky als Botschafter der Regierung, 1941',
  foto: 'assets/images/tools/materie_reise.webp',
  originale: [
    AktenBild(
      datei: 'botschaften/reise_suedamerika.webp',
      breite: 792,
      hoehe: 1100,
      text: 'Südamerika aus dem All. Die Gruppe reiste 1941 von Rio de Janeiro '
          'über Argentinien bis an die Küste am Pazifik.',
      herkunft: 'NASA, Blue Marble, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:South_America_-_Blue_Marble_orthographic.jpg',
    ),
  ],
  bilder: [BotschaftAblauf.reise],
  abschnitte: [
    DokumentAbschnitt(
      'Wer sie wollte',
      'Vor dem Kriegseintritt suchten die USA Freunde in Lateinamerika, wo '
          'auch Nazi-Deutschland Einfluss hatte. Das Amt von Nelson '
          'Rockefeller, zuständig für diese Länder, bat Walt Disney um eine '
          'Reise. Er fuhr als beliebter Gast, mit 15 Leuten aus dem Studio.',
      [
        _familienmuseumReise,
        BotschaftQuelle('Wikipedia (englisch): Saludos Amigos',
            'https://en.wikipedia.org/wiki/Saludos_Amigos'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/rockefeller.webp',
          breite: 1280,
          hoehe: 985,
          text: 'Nelson Rockefeller 1940, im Jahr seiner Berufung.',
          herkunft: 'Royden Dixon, US-Regierung, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:OCIAA-Nelson-Rockefeller.jpg',
        ),
        AktenBild(
          datei: 'botschaften/disney_argentinien.webp',
          breite: 500,
          hoehe: 371,
          text: 'Walt Disney rechts, als Gaucho gekleidet, im September 1941 '
              'in Argentinien. In der Mitte jemand im Kostüm von Donald Duck.',
          herkunft: 'Unbekannt, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:Disney_argentina_1941.jpg',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Was daraus wurde',
      'Aus den Skizzen entstanden „Saludos Amigos“ (1942) und „The Three '
          'Caballeros“ (1944). Der Staat hatte zugesagt, die Kosten zu '
          'tragen. Disney sagte später, das sei nicht nötig gewesen, weil die '
          'Filme genug einspielten.',
      [_familienmuseumReise],
      originale: [
        AktenBild(
          datei: 'botschaften/disney_molina.webp',
          breite: 1280,
          hoehe: 901,
          text: 'Walt Disney und der argentinische Maler Florencio Molina '
              'Campos, 1941.',
          herkunft: 'Unbekannt, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:Walt_Disney_Molina_Campos.jpg',
        ),
        AktenBild(
          datei: 'botschaften/disney_villa_lobos.webp',
          breite: 956,
          hoehe: 1280,
          text: 'Walt Disney und der Komponist Heitor Villa-Lobos, 1941.',
          herkunft: 'Correio da Manhã, Nationalarchiv Brasilien, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:Villa-Lobos_e_Walt_Disney,_1941.tif',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Freundschaft oder Werbung?',
      'Für die einen war es ein echter Austausch, der moderne Städte zeigte, '
          'die viele in den USA nicht kannten. Für andere war es Werbung des '
          'Staates mit Trickfiguren. Beides steht in der Geschichte dieser '
          'Filme nebeneinander.',
      [
        BotschaftQuelle('Wikipedia (englisch): Saludos Amigos',
            'https://en.wikipedia.org/wiki/Saludos_Amigos'),
      ],
    ),
  ],
);

const themaStreik = DokumentThema(
  id: 'streik',
  titel: 'Der Streik von 1941',
  kurz: 'Als die Zeichner vor dem Tor standen',
  foto: 'assets/images/tools/materie_beitraege.webp',
  abschnitte: [
    DokumentAbschnitt(
      'Warum gestreikt wurde',
      'Die Löhne lagen zwischen 12 und 300 Dollar in der Woche. Viele '
          'störte auch, dass nur Disneys Name groß erschien. Als er 17 '
          'Mitglieder der Gewerkschaft entließ, legten am 29. Mai 1941 mehr '
          'als 200 Leute die Arbeit nieder.',
      [
        BotschaftQuelle('Wikipedia (englisch): Disney animators’ strike',
            'https://en.wikipedia.org/wiki/Disney_animators%27_strike'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/streik_tor.webp',
          breite: 960,
          hoehe: 754,
          text: 'Streikende vor dem Studio, 1941. Das große Schild verspottet '
              'Walt Disney als Drachen.',
          herkunft: 'Unbekannt, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:Sign_of_Walt_Disney_on_strike_at_Disney_film_studios.jpg',
        ),
        AktenBild(
          datei: 'botschaften/streik_zug.webp',
          breite: 1280,
          hoehe: 961,
          text: 'Der erste Streiktag, 29. Mai 1941. Ein Schild spielt auf '
              'Pinocchio an: „There are no strings on me“.',
          herkunft: 'Los Angeles Times, CC BY 4.0',
          url:
              'https://commons.wikimedia.org/wiki/File:Screen_Cartoonist%27s_Guild_strike_at_Disney.jpg',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Wie er ausging',
      'Während Disney in Südamerika war, wurde verhandelt. Das Studio '
          'erkannte die Gewerkschaft an, holte Entlassene zurück und ordnete '
          'die Löhne neu. Viele gingen trotzdem zu anderen Studios.',
      [
        BotschaftQuelle('Wikipedia (englisch): Disney animators’ strike',
            'https://en.wikipedia.org/wiki/Disney_animators%27_strike'),
        _familienmuseumReise,
      ],
    ),
    DokumentAbschnitt(
      'Was Disney darüber sagte',
      'In einem Brief schrieb er, der Streik habe im Studio aufgeräumt. '
          'Später machte er vor dem Kongress Kommunisten dafür '
          'verantwortlich.',
      [
        BotschaftQuelle('Wikipedia (englisch): Disney animators’ strike',
            'https://en.wikipedia.org/wiki/Disney_animators%27_strike'),
        BotschaftQuelle('Wortlaut der Aussage 1947, encyclopedia.com',
            'https://encyclopedia.com/history/dictionaries-thesauruses-pictures-and-press-releases/testimony-walter-e-disney-house-committee-un-american-activities-24-october-1947'),
      ],
    ),
  ],
);
