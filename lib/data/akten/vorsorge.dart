import 'akten_modell.dart';

const _qMuensterland = AktenQuelle(
  'Wikipedia, Münsterländer Schneechaos',
  'https://de.wikipedia.org/wiki/M%C3%BCnsterl%C3%A4nder_Schneechaos',
);

const _qIberien = AktenQuelle(
  'Wikipedia, 2025 Iberian Peninsula blackout',
  'https://en.wikipedia.org/wiki/2025_Iberian_Peninsula_blackout',
);

const _qEntsoe = AktenQuelle(
  'Verband der Netzbetreiber ENTSO-E zum Ausfall vom 28. April 2025',
  'https://www.entsoe.eu/publications/blackout/28-april-2025-iberian-blackout/',
);

const _qBbkStrom = AktenQuelle(
  'BBK, Vorsorge und Handeln bei Stromausfall',
  'https://www.bbk.bund.de/DE/Warnung-Vorsorge/Vorsorge/Stromausfall/strom'
      'ausfall_node.html',
);

const _qRatgeber = AktenQuelle(
  'BBK, Vorsorgen für Krisen und Katastrophen, Ratgeber, 2. Auflage, November '
      '2025',
  'https://www.bbk.bund.de/SharedDocs/Downloads/DE/Mediathek/Publikationen/Bu'
      'ergerinformationen/Ratgeber/BBK-Vorsorgen-fuer-Krisen-und-Katastrophen.pdf'
      '?__blob=publicationFile&v=44',
);

const _qTab = AktenQuelle(
  'Deutscher Bundestag, Drucksache 17/5672, Bericht zum Stromausfall, 27. '
      'April 2011',
  'https://dserver.bundestag.de/btd/17/056/1705672.pdf',
);

const _qNetzagentur = AktenQuelle(
  'Bundesnetzagentur, Versorgungsunterbrechungen Strom',
  'https://www.bundesnetzagentur.de/DE/Fachthemen/ElektrizitaetundGas/Versorg'
      'ungssicherheit/Versorgungsunterbrechungen/Auswertung_Strom/start.html',
);

const _qBleWasser = AktenQuelle(
  'BLE, So kann Mineralwasser gelagert werden',
  'https://www.ernaehrungsvorsorge.de/private-vorsorge/empfehlungen-tipps/so-k'
      'ann-mineralwasser-gelagert-werden',
);

const _qAbkochen = AktenQuelle(
  'Landkreis Pfaffenhofen, Fragen zum Abkochgebot',
  'https://www.landkreis-pfaffenhofen.de/media/18499/faq_abkochgebot-und-chlo'
      'rung.pdf',
);

const _qNuernberg = AktenQuelle(
  'Stadt Nürnberg, Trinkwasserversorgung im Notfall',
  'https://www.nuernberg.de/internet/notfallvorsorge_katastrophenschutz/trink'
      'wasserversorgung.html',
);

const _qBundesregierung = AktenQuelle(
  'Bundesregierung über das BBK',
  'https://www.bundesregierung.de/breg-de/service/archiv-bundesregierung/fakt'
      'en-zum-bbk-1783458',
);

const _qUba = AktenQuelle(
  'Umweltbundesamt, Trinkwasser',
  'https://www.umweltbundesamt.de/themen/wasser/trinkwasser',
);

const _qBlePflege = AktenQuelle(
  'BLE, So pflegen Sie Ihren Lebensmittelvorrat',
  'https://www.ernaehrungsvorsorge.de/private-vorsorge/empfehlungen-tipps/so-p'
      'flegen-sie-ihren-lebensmittelvorrat',
);

const _qBleVorrat = AktenQuelle(
  'BLE, Notvorrat',
  'https://www.ernaehrungsvorsorge.de/private-vorsorge/notvorrat/',
);

const _qBleTabelle = AktenQuelle(
  'BLE, Vorratstabelle',
  'https://www.ernaehrungsvorsorge.de/private-vorsorge/notvorrat/vorratstabel'
      'le',
);

const _qCoInitiative = AktenQuelle(
  'Initiative zur Prävention von Kohlenmonoxid-Vergiftungen',
  'https://www.co-macht-ko.de/',
);

const _qDrkReanimation = AktenQuelle(
  'DRK, Herz-Lungen-Wiederbelebung',
  'https://www.drk.de/hilfe-in-deutschland/erste-hilfe/herz-lungen-wiederbele'
      'bung/',
);

const _qDrkBewusstlos = AktenQuelle(
  'DRK, Bewusstlosigkeit',
  'https://www.drk.de/hilfe-in-deutschland/erste-hilfe/bewusstlosigkeit/',
);

const _qDrkErsteHilfe = AktenQuelle(
  'DRK, Erste Hilfe',
  'https://www.drk.de/hilfe-in-deutschland/erste-hilfe/',
);

const _qBbkAngst = AktenQuelle(
  'BBK, Mit Ängsten und Sorgen umgehen',
  'https://www.bbk.bund.de/DE/Warnung-Vorsorge/Vorsorge/Mit-Aengsten-Sorgen-u'
      'mgehen/mit-aengsten-sorgen-umgehen_node.html',
);

const _bVorsorge1 = AktenBild(
  datei: 'akten/vorsorge_1.webp',
  breite: 1200,
  hoehe: 900,
  text:
      'Umgeknickte Strommasten bei Vreden im Münsterland, Ende November 2005.',
  herkunft: 'Phr33k, gemeinfrei, Wikimedia Commons',
  url: 'https://commons.wikimedia.org/wiki/File:Strommasten_vreden.jpg',
);

const _bVorsorge2 = AktenBild(
  datei: 'akten/vorsorge_2.webp',
  breite: 1400,
  hoehe: 1050,
  text: 'Ein Straßenbrunnen mit Handpumpe in Berlin-Siemensstadt. Solche '
      'Brunnen brauchen weder Strom noch Leitungsnetz.',
  herkunft: 'Günter Haase (Boonekamp), CC BY-SA 4.0, Wikimedia Commons',
  url: 'https://commons.wikimedia.org/wiki/File:Stra%C3%9Fenbrunnen87_Siemenss'
      'tadt_Harriesstra%C3%9Fe_(9).jpg',
);

const _bVorsorge3 = AktenBild(
  datei: 'akten/vorsorge_3.webp',
  breite: 1400,
  hoehe: 1047,
  text: 'Kellerregal mit eingekochtem Obst und Marmelade.',
  herkunft: 'ChristianSW, CC BY-SA 3.0, Wikimedia Commons',
  url: 'https://commons.wikimedia.org/wiki/File:Vorratskammer.jpg',
);

const _bVorsorge4 = AktenBild(
  datei: 'akten/vorsorge_4.webp',
  breite: 1280,
  hoehe: 960,
  text: 'Ein Kohlenmonoxid-Melder mit Prüftaste.',
  herkunft: 'Santeri Viinamäki, CC BY-SA 4.0, Wikimedia Commons',
  url: 'https://commons.wikimedia.org/wiki/File:Carbon_monoxide_alarm.jpg',
);

const _bVorsorge5 = AktenBild(
  datei: 'akten/vorsorge_5.webp',
  breite: 1137,
  hoehe: 1400,
  text: 'Ein Verbandkasten fürs Auto aus den 1950er Jahren.',
  herkunft: 'Berthold Werner, CC BY-SA 4.0, Wikimedia Commons',
  url: 'https://commons.wikimedia.org/wiki/File:Verbandkasten_BW_2024-01-15_18'
      '-31-06.jpg',
);

const _bVorsorge6 = AktenBild(
  datei: 'akten/vorsorge_6.webp',
  breite: 1280,
  hoehe: 857,
  text: 'Studierende und Beschäftigte der Hochschule Magdeburg-Stendal füllen '
      'Sandsäcke gegen das Hochwasser.',
  herkunft: 'Tibor Martini, CC BY-SA 3.0, Wikimedia Commons',
  url: 'https://commons.wikimedia.org/wiki/File:Hochwasser-Vorbereitungen_an_d'
      'er_Hochschule_Magdeburg-Stendal.jpg',
);

const _bVorsorge7 = AktenBild(
  datei: 'akten/vorsorge_7.webp',
  breite: 1084,
  hoehe: 1400,
  text: 'Eine elektronische Sirene.',
  herkunft: 'MdE, CC BY-SA 3.0 de, Wikimedia Commons',
  url: 'https://commons.wikimedia.org/wiki/File:Elektronische_Sirene_ECN_2400.'
      'jpg',
);

const vorsorgeBereich = AktenBereich(
  id: 'vorsorge',
  titel: 'Vorsorge',
  kurz: 'Blackout, Wasser, Vorrat, Licht und Hilfe. Was die Ämter wirklich '
      'empfehlen.',
  einleitung:
      'Über den großen Stromausfall wird viel erzählt, manches macht Angst. '
      'Dieser Bereich hält sich an das, was Bundesämter und '
      'Hilfsorganisationen empfehlen, und an Ausfälle, die es schon gab. '
      'Schon wenige Dinge im Schrank machen einen Unterschied.',
  foto: 'assets/images/tools/materie_ausfaelle.webp',
  hinweis: 'Im Notfall gilt: Feuerwehr und Rettungsdienst 112, Polizei 110, '
      'ärztlicher Bereitschaftsdienst 116117. Amtliche Warnungen gehen jeder '
      'Empfehlung hier vor.',
  themen: [
    AktenThema(
      id: 'vorsorge_blackout',
      titel: 'Wenn der Strom länger ausbleibt',
      zeit: '2005 bis heute',
      kurz: 'Was der Bundestag 2011 nachrechnen ließ und was im Münsterland '
          'wirklich geschah.',
      titelbild: _bVorsorge1,
      erzaehlt:
          'Der große Blackout komme bestimmt, sagen viele, und manche nennen '
          'sogar ein Datum. In Videos heißt es, er werde absichtlich '
          'herbeigeführt, um Geld, Reisen oder Versammlungen leichter zu '
          'steuern. Romane und Filme malen aus, wie schnell Ordnung zerfällt. '
          'Andere sehen die Gefahr im Umbau der Stromnetze oder in Angriffen '
          'auf Computer. Wieder andere erwarten einen Sonnensturm. Gemeinsam '
          'ist ihnen der Rat, sich nicht allein auf den Staat zu verlassen.',
      unterlagen:
          'Der Bundestag ließ untersuchen, was ein großräumiger und lange '
          'andauernder Ausfall bedeuten würde. Der Bericht erschien 2011 als '
          'Drucksache 17/5672. Danach fallen Telefon und Internet sofort oder '
          'nach wenigen Tagen aus, Tankstellen können nicht pumpen. Das '
          'Gesundheitswesen ist schon nach 24 Stunden erheblich '
          'beeinträchtigt. Der Bericht hält einen Zusammenbruch der '
          'Versorgung für kaum vermeidbar und rät deshalb zu Vorbereitung, '
          'auch in den Haushalten. Das BBK schreibt, dass Ausfälle in der '
          'Regel in wenigen Stunden behoben sind, bei großen Schäden aber '
          'Tage dauern können. Die Bundesnetzagentur erfasst jede '
          'Unterbrechung über drei Minuten und veröffentlicht die Zahlen '
          'jedes Jahr. Einen Plan, den Strom absichtlich abzuschalten, '
          'enthalten die hier gelesenen Unterlagen nicht.',
      stationen: [
        AktenStation(
          '25. November 2005',
          'Nasser Schnee lässt im Münsterland Strommasten umknicken.',
        ),
        AktenStation(
          '27. April 2011',
          'Der Bericht zum großen Stromausfall liegt dem Bundestag vor.',
        ),
        AktenStation(
          '28. April 2025, 12:33 Uhr',
          'In Spanien und Portugal fällt fast überall der Strom aus.',
        ),
        AktenStation(
          'November 2025',
          'Das BBK gibt die zweite Auflage seines neuen Ratgebers heraus.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Vier Tage im Schnee',
          'Am letzten Novemberwochenende 2005 legte sich schwerer, nasser '
              'Schnee um die Leitungen. Viele Masten trugen die Last nicht. Rund '
              '250.000 Menschen in 25 Gemeinden waren ohne Strom, für die Kreise '
              'Steinfurt und Borken wurde Katastrophenalarm ausgerufen. Auch vier '
              'Tage nach dem Schneefall waren noch nicht alle Orte wieder am '
              'Netz. Bundeswehr und Technisches Hilfswerk bauten in manchen Orten '
              'eine behelfsmäßige Stromversorgung auf. Später wurde diskutiert, '
              'ob alter, spröder Stahl in den Masten mitverantwortlich war.',
          quellen: [_qMuensterland],
        ),
        AktenAbschnitt(
          'Zehn Stunden in Spanien und Portugal',
          'Am 28. April 2025 brach das Netz um 12:33 Uhr zusammen. Als '
              'Ursache nennen die Untersuchungen eine Überspannung. Züge blieben '
              'stehen, Ampeln und Mobilfunk fielen aus, in den meisten Gegenden '
              'dauerte es etwa zehn Stunden. Mindestens sieben Menschen in '
              'Spanien und ein Mensch in Portugal starben vermutlich durch '
              'Umstände des Ausfalls. Genannt werden Brände durch Kerzen und die '
              'Abgase von Generatoren.',
          quellen: [_qEntsoe, _qIberien],
        ),
        AktenAbschnitt(
          'Was das Bundesamt rät',
          'Das BBK nennt einfache Dinge: geladene Akkus und eine Powerbank, '
              'Taschenlampe mit Ersatzbatterien, ein Radio mit Batterie oder '
              'Kurbel, etwas Bargeld. Geldautomaten funktionieren ohne Strom '
              'nicht. Warme Kleidung und Decken ersetzen eine Zeit lang die '
              'Heizung. Wichtig ist auch eine Liste mit Telefonnummern auf Papier.',
          quellen: [_qBbkStrom, _qRatgeber],
        ),
      ],
      frage: 'Was würde dir in den ersten zwölf Stunden ohne Strom am meisten '
          'fehlen?',
      quellen: [_qTab, _qNetzagentur],
    ),
    AktenThema(
      id: 'vorsorge_wasser',
      titel: 'Trinkwasser lagern und aufbereiten',
      zeit: 'heute',
      kurz: 'Zwei Liter am Tag, ein dunkler Platz und Brunnen, die ohne '
          'Leitungsnetz laufen.',
      titelbild: _bVorsorge2,
      erzaehlt: 'Wasser sei das Erste, was fehlt, sagen Menschen, die sich auf '
          'Krisen vorbereiten. Manche füllen Fässer im Keller, andere setzen '
          'auf Filter, Tabletten oder Silber. Es kursieren Listen mit dreißig '
          'oder mehr Litern pro Person. Einige raten, bei Gefahr sofort die '
          'Badewanne volllaufen zu lassen. Auch der eigene Brunnen gilt '
          'vielen als beste Lösung.',
      unterlagen:
          'Das BBK empfiehlt zwei Liter pro Person und Tag, davon einen '
          'halben Liter zum Kochen. Für zehn Tage sind das zwanzig Liter je '
          'Person, also etwa vierzehn Flaschen mit anderthalb Litern. Im '
          'Alltag verbraucht jeder Mensch in Deutschland im Mittel 120 Liter '
          'Trinkwasser am Tag, auch zum Waschen, Kochen und Spülen. '
          'Wasserwerke und Druckpumpen brauchen Strom, deshalb kann der Hahn '
          'bei einem langen Ausfall trocken bleiben. Für diesen Fall gibt es '
          'rund 5.200 Notbrunnen, die vom Netz unabhängig sind. Zum Waschen '
          'und Spülen nennt der Ratgeber zusätzlich Behälter mit '
          'Brauchwasser. Wasser aus Bächen, Regentonnen oder unbekannten '
          'Brunnen ist kein Trinkwasser.',
      abschnitte: [
        AktenAbschnitt(
          'Wie Wasser gut bleibt',
          'Mineralwasser in der original verschlossenen Flasche ist nach '
              'Auskunft der Bundesanstalt für Landwirtschaft und Ernährung fast '
              'unbegrenzt haltbar. Am besten steht es dunkel, kühl und trocken. '
              'Glasflaschen halten Geschmack und Kohlensäure länger als solche '
              'aus PET. Wer ältere Flaschen zuerst trinkt, erneuert den Vorrat '
              'ganz nebenbei.',
          quellen: [_qBleWasser],
        ),
        AktenAbschnitt(
          'Wenn abgekocht werden soll',
          'Das Gesundheitsamt ordnet ein Abkochgebot an, wenn Keime im '
              'Leitungswasser gefunden wurden. Dann reicht es laut dem Merkblatt '
              'des Landkreises Pfaffenhofen, das Wasser einmal sprudelnd '
              'aufzukochen und mindestens zehn Minuten abkühlen zu lassen. In '
              'einem sauberen, geschlossenen Behälter hält es sich kühl etwa '
              'einen Tag. Abkochen hilft gegen Keime, gegen Chemikalien hilft es '
              'nicht. Bei einer Warnung vor Schadstoffen gilt deshalb immer genau '
              'das, was die Behörde durchgibt.',
          quellen: [_qAbkochen],
        ),
        AktenAbschnitt(
          'Der Brunnen an der Ecke',
          'Nürnberg beschreibt auf seiner Seite, wie ein Notbrunnen arbeitet. '
              'Er hängt nicht am Leitungsnetz, und im Ernstfall gibt es dort '
              'mindestens 15 Liter pro Person und Tag. Das Wasser wird bei Bedarf '
              'desinfiziert. Saubere Kanister oder Flaschen bringt jeder selbst '
              'mit. Wo die Brunnen stehen, gibt die Stadt erst bekannt, wenn sie '
              'gebraucht werden.',
          quellen: [_qNuernberg, _qBundesregierung],
        ),
      ],
      frage: 'Wie viele Tage würde das Wasser reichen, das gerade bei dir zu '
          'Hause steht?',
      quellen: [_qRatgeber, _qUba, _qTab],
    ),
    AktenThema(
      id: 'vorsorge_vorrat',
      titel: 'Vorrat für zehn Tage',
      zeit: 'heute',
      kurz: 'Kein Bunker, sondern ein gut gefüllter Schrank mit Dingen, die du '
          'ohnehin isst.',
      titelbild: _bVorsorge3,
      erzaehlt:
          'Wer Vorräte anlegt, gilt manchen als Schwarzseher, anderen als '
          'vernünftig. Großeltern erzählen von Einmachgläsern und '
          'Kartoffelkellern, die ganz normal waren. Im Netz werden '
          'Notrationen mit 25 Jahren Haltbarkeit angeboten, oft für viel '
          'Geld. Manche Ratgeber empfehlen, für drei Monate oder länger zu '
          'planen. In Gesprächen hört man auch, Vorsorge sei Hamstern und '
          'nehme anderen etwas weg.',
      unterlagen:
          'Das BBK nennt zehn Tage als gutes Ziel und schreibt dazu, dass '
          'schon drei Tage helfen. Die Bundesanstalt für Landwirtschaft und '
          'Ernährung rechnet mit 2.200 Kilokalorien am Tag. Für eine Person '
          'und zehn Tage kommt sie auf 3,3 Kilogramm Getreideprodukte, Brot '
          'und Kartoffeln, 4 Kilogramm Gemüse und Pilze sowie 2,5 Kilogramm '
          'Obst. Dazu kommen Milchprodukte, Eiweißreiches wie Fisch, Fleisch '
          'oder Eier und etwas Fett. Am besten passen Lebensmittel, die du '
          'magst, die ohne Kühlung halten und wenig Kochzeit brauchen. Wer '
          'nach und nach ein paar Packungen mehr kauft, nimmt niemandem etwas '
          'weg. Babynahrung, Tierfutter und besondere Kost gehören mit auf '
          'die Liste.',
      abschnitte: [
        AktenAbschnitt(
          'Der lebende Vorrat',
          'Neues kommt nach hinten, Älteres nach vorn. Was verbraucht wird, '
              'kommt beim nächsten Einkauf wieder dazu. Die Fachleute raten, das '
              'Mindesthaltbarkeitsdatum regelmäßig anzuschauen und auf Packungen '
              'ohne Datum den Tag des Einkaufs zu schreiben. Dosen, deren Boden '
              'oder Deckel sich nach außen wölbt, gehören in den Müll. Ihr Inhalt '
              'darf nicht mehr gegessen werden.',
          quellen: [_qBlePflege, _qRatgeber],
        ),
        AktenAbschnitt(
          'Wenn der Kühlschrank warm wird',
          'Zuerst kommt auf den Tisch, was im Kühlschrank steht, dann das '
              'Aufgetaute, zuletzt der Vorrat. Gut sind deshalb Dinge, die man '
              'kalt essen kann: Brot in Dosen, Nüsse, Obstkonserven, Aufstriche. '
              'Ein Dosenöffner ohne Strom gehört dazu. Gekocht wird auf dem '
              'Campingkocher oder Grill nur im Freien.',
          quellen: [_qBbkStrom, _qRatgeber],
        ),
        AktenAbschnitt(
          'Für wen mehr dazugehört',
          'Wer Kinder, Tiere oder Menschen mit Allergien im Haushalt hat, '
              'plant für sie mit. Die Bundesanstalt stellt im Netz einen '
              'Vorratskalkulator bereit, der für einen bis 28 Tage rechnet. '
              'Medikamente, die jemand ständig braucht, sollten für mindestens '
              'zehn Tage da sein. Wie das mit Rezepten geht, klärst du am besten '
              'mit der ärztlichen Praxis oder der Apotheke.',
          quellen: [_qBleVorrat, _qRatgeber],
        ),
      ],
      frage:
          'Welche drei Lebensmittel würdest du auf jeden Fall einpacken, weil '
          'sie dich trösten?',
      quellen: [_qBleTabelle, _qRatgeber],
    ),
    AktenThema(
      id: 'vorsorge_licht_waerme',
      titel: 'Licht und Wärme, aber sicher',
      zeit: 'heute',
      kurz: 'Kerze, Ofen, Grill: was hilft und was in geschlossenen Räumen '
          'lebensgefährlich ist.',
      titelbild: _bVorsorge4,
      erzaehlt:
          'Ein Teelicht unter einem Blumentopf wärme das ganze Zimmer, heißt '
          'es in vielen Videos. Andere zeigen Grillschalen auf dem '
          'Wohnzimmerboden oder Gasstrahler im Schlafzimmer. Ältere erzählen '
          'vom Kohleofen, der immer an war. In Werbung für Krisenausrüstung '
          'sieht alles einfach aus. Viele glauben, man würde giftige Abgase '
          'schon riechen.',
      unterlagen:
          'Kohlenmonoxid ist farblos, ohne Geruch und entsteht, wenn Holz, '
          'Kohle, Gas oder Öl mit zu wenig Luft verbrennen. Im Blut verdrängt '
          'es den Sauerstoff, man wird müde, verwirrt und bewusstlos. Das BBK '
          'warnt deshalb klar: Niemals in der Wohnung oder im Haus grillen. '
          'Auch Heizpilze, Campingkocher mit Gaskartusche und Stromaggregate '
          'gehören nach draußen. Geräte für innen müssen ausdrücklich dafür '
          'zugelassen sein, und es muss regelmäßig gelüftet werden. Ein '
          'geprüfter Kohlenmonoxid-Melder löst Alarm aus, bevor es gefährlich '
          'wird. Bei Verdacht auf eine Vergiftung gilt: raus ins Freie und '
          '112 wählen.',
      abschnitte: [
        AktenAbschnitt(
          'Wenn der Melder anschlägt',
          'Alle verlassen sofort die Wohnung. Wenn es ohne Zeitverlust geht, '
              'Fenster und Türen öffnen. Das Telefon mitnehmen, draußen 112 rufen '
              'und auf die Feuerwehr warten. Nachbarn über die Klingel oder am '
              'Telefon warnen, denn das Gas dringt auch durch Wände und Decken. '
              'Niemand geht zurück, bevor die Feuerwehr es erlaubt. Anzeichen '
              'einer Vergiftung sind Kopfschmerzen, Schwindel, Übelkeit und '
              'Verwirrtheit.',
          quellen: [_qCoInitiative],
        ),
        AktenAbschnitt(
          'Warm bleiben ohne Heizung',
          'Am meisten bringt es, wenn sich alle in einem Raum aufhalten und '
              'die Türen geschlossen bleiben. Mehrere Schichten Kleidung, Mütze, '
              'Decken und Schlafsäcke halten die eigene Wärme. Gelüftet wird kurz '
              'und mit weit offenem Fenster. Wer einen Kamin oder Ofen hat, hält '
              'Holz oder Briketts bereit und lässt ihn regelmäßig vom '
              'Schornsteinfeger prüfen.',
          quellen: [_qBbkStrom],
        ),
        AktenAbschnitt(
          'Licht, das niemanden gefährdet',
          'Taschenlampen und Stirnlampen mit Ersatzbatterien sind sicherer '
              'als offenes Feuer. Wenn doch Kerzen brennen, stehen sie auf einer '
              'festen Unterlage, weit weg von Vorhängen, und nie ohne Aufsicht. '
              'Rauchwarnmelder machen auf giftigen Rauch aufmerksam. Brennt es, '
              'gilt: Tür zum Brandraum schließen, alle hinaus, 112 rufen, '
              'Nachbarn warnen. Brennendes Fett nie mit Wasser löschen.',
          quellen: [_qRatgeber],
        ),
      ],
      frage: 'Wo in deiner Wohnung würdest du dein warmes Zimmer einrichten?',
      quellen: [_qBbkStrom, _qCoInitiative],
    ),
    AktenThema(
      id: 'vorsorge_erste_hilfe',
      titel: 'Erste Hilfe und Papiere',
      zeit: 'heute',
      kurz: 'Was du tun kannst, bis Hilfe kommt, und welche Dokumente in eine '
          'Mappe gehören.',
      titelbild: _bVorsorge5,
      erzaehlt:
          'Viele haben Angst, etwas falsch zu machen, und warten lieber auf '
          'den Rettungsdienst. Andere schwören auf große Notfallrucksäcke mit '
          'Dingen, die sie noch nie benutzt haben. In Krisenforen heißt es, '
          'nach einem Blackout komme ohnehin niemand mehr. Oft wird auch '
          'erzählt, man dürfe ohne Kurs nicht helfen. Und wer an Papiere '
          'denkt, denkt meist erst daran, wenn sie weg sind.',
      unterlagen:
          'Das Deutsche Rote Kreuz beschreibt die Schritte frei zugänglich. '
          'Reagiert jemand nicht, aber atmet normal, kommt er in die stabile '
          'Seitenlage, dann folgt der Ruf 112. Fehlt die normale Atmung, '
          'beginnt nach dem Notruf die Wiederbelebung. Für Hausapotheken '
          'nennt das BBK unter anderem Verbandmaterial, Fieberthermometer, '
          'Desinfektionsmittel, Einmalhandschuhe und die persönlichen '
          'Medikamente. Wichtige Papiere gehören in einen feuer- oder '
          'wasserfesten Behälter, dazu eine digitale Kopie. Fällt das '
          'Telefonnetz aus, kannst du im Notfall zu einer Polizeidienststelle '
          'oder in ein Krankenhaus gehen. Dieser Text ersetzt keinen Kurs, '
          'Kurse gibt es bei allen großen Hilfsorganisationen.',
      abschnitte: [
        AktenAbschnitt(
          'Wenn jemand nicht mehr atmet',
          'Das Rote Kreuz beschreibt den Ablauf so: Drücke die Mitte des '
              'Brustkorbs senkrecht nach unten, fünf bis sechs Zentimeter tief, '
              '100 bis 120 Mal in der Minute. Nach dreißig Druckbewegungen folgen '
              'zwei Atemspenden, dann geht es im Wechsel weiter. Ist ein '
              'Defibrillator in der Nähe, holt ihn eine zweite Person. Wer allein '
              'ist, unterbricht die Wiederbelebung dafür nicht. Für Säuglinge und '
              'Kinder gelten eigene Regeln. Weitergemacht wird, bis der '
              'Rettungsdienst übernimmt.',
          quellen: [_qDrkReanimation],
        ),
        AktenAbschnitt(
          'Die Mappe',
          'In die Mappe gehören Papiere, die zeigen, wer du bist, was dir '
              'gehört und was dir zusteht. Dazu zählen Ausweise, Geburtsurkunde, '
              'Kaufverträge, Versicherungen, Zeugnisse, Vollmachten, Impfausweis '
              'und medizinische Befunde. Auch ein paar Fotos, die du nicht '
              'verlieren willst, haben Platz. Von manchen Papieren braucht man '
              'das Original oder eine beglaubigte Kopie, das sagt die '
              'ausstellende Stelle.',
          quellen: [_qRatgeber],
        ),
        AktenAbschnitt(
          'Das Notgepäck',
          'Für den Fall, dass du die Wohnung schnell verlassen musst, '
              'empfiehlt das BBK einen gepackten Rucksack. Hinein gehören '
              'Wechselkleidung, feste Schuhe, Regenschutz, Wasser, haltbares '
              'Essen, Taschenlampe, Radio, Hygieneartikel, Medikamente, Bargeld '
              'und die Mappe. Ersatz für Brille oder Hörgerät wird leicht '
              'vergessen. Pro Person genügt ein Gepäckstück, das sich auch tragen '
              'lässt.',
          quellen: [_qRatgeber],
        ),
      ],
      frage: 'Wann war dein letzter Kurs in Erster Hilfe?',
      quellen: [_qDrkBewusstlos, _qDrkErsteHilfe, _qRatgeber],
    ),
    AktenThema(
      id: 'vorsorge_nachbarschaft',
      titel: 'Nachbarschaft und Warnungen',
      zeit: 'heute',
      kurz: 'Wer wen kennt, kommt besser durch. Und was die Sirene dir sagt.',
      titelbild: _bVorsorge6,
      erzaehlt:
          'Im Ernstfall sei sich jeder selbst der Nächste, so zeigen es viele '
          'Filme. Erzählt wird von Plünderungen, Verteidigung und geheimen '
          'Lagern. Menschen, die Hochwasser oder Schneechaos erlebt haben, '
          'berichten oft das Gegenteil. Da wurde gemeinsam gekocht, '
          'geschaufelt und nach den Alten gesehen. Manche sagen, das sei die '
          'schönste Erinnerung an eine schwere Zeit.',
      unterlagen: 'Das BBK rät, vorher mit Nachbarn, Familie und Freunden zu '
          'besprechen, wer wem helfen kann. Geräte wie einen Kocher oder ein '
          'Radio kann man gemeinsam anschaffen und teilen. Amtliche Warnungen '
          'soll man weitergeben, weil nicht alle sie bekommen. Sie kommen '
          'über die Warn-App NINA, über Radio und Fernsehen, direkt auf das '
          'Handy und über Sirenen. Ein an- und abschwellender Ton von einer '
          'Minute bedeutet Gefahr, ein gleichbleibender Ton von einer Minute '
          'Entwarnung. Menschen mit Behinderung oder Pflegebedarf sollen sich '
          'früh ein Netz von Helfenden aufbauen. Wenn die Angst zu groß wird, '
          'hilft die Telefonseelsorge kostenfrei unter 0800 1110111.',
      abschnitte: [
        AktenAbschnitt(
          'Einmal durchs Haus fragen',
          'Ein Gespräch im Treppenhaus klärt viel. Wer hat einen '
              'Campingkocher, wer ein Kurbelradio, wer kann Erste Hilfe? Wer '
              'braucht ein Gerät mit Strom oder kommt ohne Aufzug nicht nach '
              'unten? Diese Antworten passen auf ein Blatt Papier. Eine feste '
              'Uhrzeit und ein Treffpunkt für den Fall ohne Telefon machen den '
              'Plan fertig.',
          quellen: [_qRatgeber],
        ),
        AktenAbschnitt(
          'Warnungen richtig lesen',
          'Bei einer Warnung zuerst nachsehen, von wem sie stammt. Amtlich '
              'sind Meldungen von Bund, Ländern, Gemeinden, Polizei und '
              'Feuerwehr. Nachrichten ohne Absender nicht weiterleiten. Nach dem '
              'Sirenenton Radio oder App einschalten und dort hören, was zu tun '
              'ist. Notrufnummern nur im Notfall wählen, damit die Leitungen frei '
              'bleiben.',
          quellen: [_qRatgeber],
          bilder: [_bVorsorge7],
        ),
        AktenAbschnitt(
          'Ruhig bleiben können',
          'Das Bundesamt schreibt auch über Gefühle. Angst ist in einer Krise '
              'normal. Es hilft, den Tag zu gliedern, Nachrichten nur zu festen '
              'Zeiten zu hören und in Verbindung mit anderen zu bleiben. Wer '
              'anderen hilft, fühlt sich selbst weniger hilflos. Sorgen von '
              'Kindern soll man ernst nehmen und offen mit ihnen sprechen.',
          quellen: [_qBbkAngst],
        ),
      ],
      frage: 'Bei wem im Haus würdest du zuerst klingeln?',
      quellen: [_qRatgeber, _qBbkAngst],
    ),
  ],
);
