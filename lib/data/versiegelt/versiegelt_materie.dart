// Sealed files of the world Materie: forgeries in politics and war.

import '../../services/original_werk.dart';
import '../akten/akten_modell.dart';
import 'versiegelte_akte.dart';

const versiegeltMaterie = <VersiegelteAkte>[
  VersiegelteAkte(
    id: 'cornflakes',
    welt: 'materie',
    zeichen: 'M 1',
    andeutung:
        'Eine Briefmarke, die jeder im Land kannte. Nur ein Wort und ein '
        'Gesicht stimmen nicht.',
    raetsel: 'Auf echten Marken dieser Zeit steht unten „Deutsches Reich“. '
        'Welches Wort steht hier an der Stelle von „Deutsches“?',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/marke.webp',
        breite: 845,
        hoehe: 551,
        text: 'Drei Briefmarken aus den letzten Kriegsjahren',
        herkunft: 'Wikimedia Commons, gemeinfrei (US-Regierung)',
        url:
            'https://commons.wikimedia.org/wiki/File:Operation-Cornflakes-3values.jpg',
      ),
    ],
    loesungen: ['futsches', 'futsch', 'futsches reich'],
    tipps: [
      'Tippe auf das Bild und vergrößere die Marke mit dem Totenkopf.',
      'Das Wort ist Umgangssprache für „kaputt“ oder „verloren“ und beginnt '
          'mit F.',
    ],
    aufloesung: 'Auf der Marke mit dem Totenkopf steht „Futsches Reich“.',
    titel: 'Operation Cornflakes: Propaganda mit der Morgenpost',
    zeit: '1944 und 1945',
    kurz: 'Der US-Geheimdienst ließ die Reichspost seine eigenen Flugblätter '
        'austragen.',
    erzaehlt: 'In manchen Erzählungen klingt es, als hätten die gefälschten '
        'Briefe die Stimmung in Deutschland gekippt.',
    belegt:
        'Belegt sind die Marken, die Briefe und der Plan dahinter. Wie viele '
        'Menschen die Briefe lasen und was sie bewirkten, lässt sich kaum '
        'messen.',
    abschnitte: [
      AktenAbschnitt(
        'Der Trick mit den Postsäcken',
        'Flugzeuge griffen Postzüge an und warfen danach falsche Postsäcke '
            'daneben ab, zum ersten Mal am 5. Januar 1945 bei einem Zug nach '
            'Linz. Beim Aufräumen sollten die Postleute sie für echte '
            'halten und die Briefe zustellen. Damit alles passte, fragte der '
            'Geheimdienst OSS Kriegsgefangene aus, die früher bei der Post '
            'gearbeitet hatten. Über zwei Millionen Adressen kamen aus '
            'Telefonbüchern.',
      ),
      AktenAbschnitt(
        'Zwei Arten von Marken',
        'Auf den Umschlägen klebten nachgemachte Marken, die möglichst echt '
            'aussehen sollten. Die Marke mit dem Totenkopf lag dagegen im Brief. '
            'Sie war die Botschaft. Auch Großbritannien fälschte ab 1941 '
            'deutsche Marken, und zwar besser: Dort liefen sie durch eine echte '
            'Markendruckerei.',
      ),
      AktenAbschnitt(
        'Ein Handbuch für schmutzige Tricks',
        'Das OSS hatte für solche Aktionen eine eigene Abteilung und ein '
            'Handbuch. Es nennt Gerüchte, falsche Briefe, Bestechung und '
            'Erpressung als Mittel. Du kannst es unten Seite für Seite lesen. '
            'Vieles davon erkennst du heute in anderer Form wieder.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'OSS-Handbuch „Morale Operations“, 1943',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/MoraleOperations',
        manifest:
            'https://iiif.archive.org/iiif/3/MoraleOperations/manifest.json',
        start: 33,
        satz:
            'Auf dieser Seite geht es um gefälschte Briefe. Sie sollen klingen '
            'wie der angebliche Absender.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über Operation Cornflakes (englisch)',
          'https://en.wikipedia.org/wiki/Operation_Cornflakes'),
    ],
  ),
  VersiegelteAkte(
    id: 'lusitania_medaille',
    welt: 'materie',
    zeichen: 'M 2',
    andeutung:
        'Ein Stück Bronze, 55 Millimeter breit. Ein einziger Fehler darauf '
        'wurde zur Waffe des Gegners.',
    raetsel: 'Das Schiff auf dieser Medaille sank am 7. Mai 1915. Um wie viele '
        'Tage zu früh ist das Datum auf der Medaille?',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/medaille.webp',
        breite: 1100,
        hoehe: 1089,
        text: 'Eine Medaille von 1915, Seite mit dem Schiff',
        herkunft: 'Wikimedia Commons, US-Marinemuseum, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Goetz_medal_commemorating_the_German_sinking_of_the_Lusitania_(30689585541).jpg',
      ),
    ],
    loesungen: ['2', 'zwei', '2 tage', 'zwei tage'],
    tipps: [
      'Das Datum steht ganz unten, in der letzten Zeile unter den Wellen.',
      'Dort liest du „5 MAI 1915“. Rechne bis zum 7. Mai.',
    ],
    aufloesung:
        'Auf der Medaille steht der 5. Mai. Das sind zwei Tage zu früh.',
    titel: 'Die Lusitania-Medaille: ein Fehler geht um die Welt',
    zeit: '1915 bis 1917',
    kurz:
        'Ein deutscher Künstler irrte sich im Datum. London machte daraus einen '
        'Beweis für einen Plan.',
    erzaehlt: 'Das falsche Datum beweise, dass Deutschland den Untergang des '
        'Passagierschiffs schon vorher geplant und gefeiert habe. So stand es in '
        'der Werbung der Kriegsgegner.',
    belegt:
        'Karl Goetz gab die Medaille auf eigene Rechnung heraus, erst nach dem '
        'Untergang und in kleiner Zahl. Das Datum war ein Irrtum. Eine spätere '
        'Fassung trägt den 7. Mai. Die Versenkung selbst war echt: 1.198 Menschen '
        'starben.',
    abschnitte: [
      AktenAbschnitt(
        'Was Goetz sagen wollte',
        'Karl Goetz aus Augsburg machte satirische Medaillen. Auf der einen Seite '
            'sinkt das Schiff mit Kanone und Flugzeug an Deck, darüber steht '
            '„Keine Bannware“. Auf der anderen verkauft ein Skelett Fahrkarten, '
            'darüber steht „Geschäft über alles“. Sein Vorwurf: Die Reederei habe '
            'Fahrgäste trotz Waffen an Bord und trotz Warnung fahren lassen.',
      ),
      AktenAbschnitt(
        'Wie der Gegner sie nutzte',
        'In Großbritannien entstanden auf Anregung des Marine-Geheimdienstes '
            'rund 300.000 Nachgüsse, verkauft mit einem Faltblatt über deutsche '
            'Grausamkeit. Auch in den USA wurde sie nachgemacht. '
            'So wurde ein Stück, das in Deutschland kaum jemand kannte, im '
            'Ausland berühmt.',
      ),
      AktenAbschnitt(
        'Was daraus zu lernen ist',
        'Beide Seiten machten aus demselben Unglück ihre Geschichte. Ein falsches '
            'Datum wirkt wie ein Beweis, wenn man schon weiß, was man glauben '
            'will. Geholfen hat nur die langweilige Frage: Wann wurde das Stück '
            'wirklich gemacht?',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Ein Buch über die Lusitania, 1915',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/cu31924006692796',
        manifest:
            'https://iiif.archive.org/iiif/3/cu31924006692796/manifest.json',
        start: 0,
        satz:
            'Gedruckt noch im Jahr des Untergangs, auf Englisch. Achte darauf, '
            'welche Worte es für die Gegner findet.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über die Lusitania-Medaille',
          'https://de.wikipedia.org/wiki/Lusitania-Medaille'),
    ],
  ),
  VersiegelteAkte(
    id: 'babington',
    welt: 'materie',
    zeichen: 'M 3',
    andeutung:
        'Ein Brief in Geheimschrift. Der letzte Absatz stammt nicht von der '
        'Frau, die ihn geschrieben haben soll.',
    raetsel:
        'Entziffere die fünf Zeichen mit dem Schlüssel. Es ist ein englisches '
        'Wort: das, was der Fälscher unbedingt erfahren wollte.',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/babington_schluessel.webp',
        breite: 1341,
        hoehe: 422,
        text: 'Der Schlüssel: oben der Buchstabe, darunter das geheime Zeichen',
        herkunft: 'Wikimedia Commons, Nationalarchiv London, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Babington_postscript.jpg',
      ),
      AktenBild(
        datei: 'versiegelt/babington_wort.webp',
        breite: 1025,
        hoehe: 250,
        text: 'Die fünf Zeichen aus dem Brief, vergrößert',
        herkunft: 'Wikimedia Commons, Nationalarchiv London, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Babington_postscript.jpg',
      ),
    ],
    loesungen: ['names', 'name', 'namen', 'die namen'],
    tipps: [
      'Das erste Zeichen ist ein Kreis mit einem schrägen Strich. Du findest es '
          'in der unteren Reihe unter dem n.',
      'Das Zeichen, das wie ein a aussieht, bedeutet e. Das Wort beginnt mit NA '
          'und endet auf S.',
    ],
    aufloesung: 'Die fünf Zeichen ergeben NAMES, also „Namen“.',
    titel: 'Der gefälschte Nachsatz an Anthony Babington',
    zeit: '1586',
    kurz:
        'Ein Geheimschreiber hängte an einen Brief der schottischen Königin ein '
        'paar Zeilen an. Sie sollten Verschwörer verraten.',
    erzaehlt:
        'Oft heißt es, der ganze Brief Maria Stuarts sei gefälscht gewesen '
        'und sie sei unschuldig gestorben.',
    belegt: 'Der Entwurf des Nachsatzes ist erhalten, geschrieben von Thomas '
        'Phelippes, dem Entzifferer des Geheimdienstes. Dass der übrige Brief '
        'echt ist, bestätigten ihre eigenen Sekretäre. Sie sagten allerdings '
        'unter Druck aus.',
    abschnitte: [
      AktenAbschnitt(
        'Post im Bierfass',
        'Maria Stuart war in Chartley gefangen. Ihre geheimen Briefe reisten im '
            'Zapfen eines Bierfasses. Was sie nicht wusste: Den Weg hatte der '
            'Geheimdienstchef Francis Walsingham selbst einrichten lassen. Jeder '
            'Brief landete zuerst bei Phelippes.',
      ),
      AktenAbschnitt(
        'Die zusätzliche Frage',
        'Am 17. Juli 1586 antwortete Maria auf Babingtons Plan, Königin Elisabeth '
            'zu töten. Als Babington den Brief am 29. Juli bekam, stand am Ende '
            'eine neue Bitte: Er solle die sechs Männer nennen, die es tun '
            'wollten. Die Zeichen dafür hatte Phelippes ergänzt.',
        bilder: [
          AktenBild(
            datei: 'versiegelt/babington_nachsatz.webp',
            breite: 960,
            hoehe: 323,
            text: 'Der Nachsatz in Geheimschrift, wie er erhalten ist',
            herkunft: 'Wikimedia Commons, Nationalarchiv London, gemeinfrei',
            url:
                'https://commons.wikimedia.org/wiki/File:Babington_postscript.jpg',
          ),
        ],
      ),
      AktenAbschnitt(
        'Wie es ausging',
        'Babington und seine Freunde wurden gefasst. Im Oktober 1586 stand Maria '
            'in Fotheringhay vor Gericht, im Februar 1587 wurde sie hingerichtet. '
            'Der Fall gilt bis heute als Beispiel dafür, dass eine schwache '
            'Geheimschrift gefährlicher ist als gar keine.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Maria Stuart und die Babington-Verschwörung, Quellenband',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/maryqueenofscots00polluoft',
        manifest:
            'https://iiif.archive.org/iiif/3/maryqueenofscots00polluoft/manifest.json',
        start: 169,
        satz: 'Hier steht, wann der Nachsatz dazukam und dass der Entwurf von '
            'Phelippes erhalten ist.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über die Babington-Verschwörung (englisch)',
          'https://en.wikipedia.org/wiki/Babington_Plot'),
    ],
  ),
  VersiegelteAkte(
    id: 'pigott',
    welt: 'materie',
    zeichen: 'M 4',
    andeutung: 'Eine große Zeitung druckt einen Brief, der einen Politiker '
        'vernichten soll. Ein Schreibfehler bringt alles zu Fall.',
    raetsel: 'In diesem englischen Brief ist ein Wort falsch geschrieben. Es '
        'bedeutet „Zögern“. Wie steht es im Brief?',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/pigott_brief.webp',
        breite: 1300,
        hoehe: 383,
        text: 'Der Brief vom 9. Januar 1882, so wie er abgedruckt wurde',
        herkunft: 'archive.org, Druck von 1889, gemeinfrei',
        url: 'https://archive.org/details/diaryofparnellco00macdrich',
      ),
    ],
    loesungen: ['hesitency'],
    tipps: [
      'Im Englischen gibt es hesitation oder hesitancy. Suche das Wort, das mit '
          'h beginnt.',
      'Richtig wäre hesitancy mit a. Im Brief steht an dieser Stelle ein e.',
    ],
    aufloesung: 'Im Brief steht HESITENCY mit e. Richtig ist hesitancy mit a.',
    titel: 'Die Pigott-Briefe: überführt durch einen Buchstaben',
    zeit: '1887 bis 1889',
    kurz: 'Die Times kaufte Briefe, die den irischen Politiker Parnell zum '
        'Mitwisser eines Mordes machten. Sie waren gefälscht.',
    erzaehlt: 'Charles Stewart Parnell habe die Morde im Phoenix Park von 1882 '
        'gebilligt. Das stand 1887 in der Times, mit Abbildung eines Briefes.',
    belegt: 'Richard Pigott hatte die Briefe selbst geschrieben und für 1.780 '
        'Pfund verkauft. Eine Untersuchungskommission stellte das fest, und '
        'Pigott gab es zu.',
    abschnitte: [
      AktenAbschnitt(
        'Ein Diktat vor Gericht',
        'Im Februar 1889 saß Pigott als Zeuge vor der Kommission. Der Anwalt '
            'Charles Russell gab ihm Papier und diktierte ihm Wörter, darunter '
            '„hesitancy“. Pigott schrieb es genau so falsch wie der angebliche '
            'Parnell. Das Publikum verstand sofort.',
        bilder: [
          AktenBild(
            datei: 'versiegelt/pigott.webp',
            breite: 700,
            hoehe: 1123,
            text: 'Richard Pigott, gezeichnet für die Zeitschrift Vanity Fair, '
                'März 1889',
            herkunft: 'Wikimedia Commons, Leslie Ward, gemeinfrei',
            url:
                'https://commons.wikimedia.org/wiki/File:Richard_Pigott_Vanity_Fair_9_March_1889.jpg',
          ),
        ],
      ),
      AktenAbschnitt(
        'Das Ende',
        'Pigott gestand und floh nach Spanien. Am 1. März 1889 nahm er sich in '
            'einem Hotel in Madrid das Leben. Die Times zahlte Parnell 5.000 '
            'Pfund.',
      ),
      AktenAbschnitt(
        'Was die Zeitung falsch machte',
        'Die Briefe passten zu dem, was die Redaktion über Parnell ohnehin '
            'dachte. Woher sie kamen, prüfte sie zu wenig. Diese Reihenfolge, '
            'erst das Urteil und dann der Beleg, ist noch heute der häufigste '
            'Weg in eine Falle.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Tagebuch der Parnell-Kommission, 1890',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/diaryofparnellco00macdrich',
        manifest:
            'https://iiif.archive.org/iiif/3/diaryofparnellco00macdrich/manifest.json',
        start: 198,
        satz:
            'Der 22. Februar 1889: Der Anwalt fragt Pigott, wie er einen Brief '
            'fälschen würde.',
      ),
      OriginalWerk(
        titel: 'Charles Russells Rede vor der Kommission, 1889',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/parnellcommissio1889russ',
        manifest:
            'https://iiif.archive.org/iiif/3/parnellcommissio1889russ/manifest.json',
        start: 573,
        satz: 'Hier liest Parnells Anwalt den Brief mit dem Schreibfehler vor.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über Richard Pigott (englisch)',
          'https://en.wikipedia.org/wiki/Richard_Pigott'),
      AktenQuelle('Wikipedia über die Parnell-Kommission (englisch)',
          'https://en.wikipedia.org/wiki/Parnell_Commission'),
    ],
  ),
];
