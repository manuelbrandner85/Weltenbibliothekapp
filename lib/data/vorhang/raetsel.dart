// Riddles of the area "Übernatürliches": sightings, encounters, time,
// other worlds and signs. What is told and what is known stand side by side.

import '../akten/akten_modell.dart';

const raetselUfo = AktenBereich(
  id: 'raetsel_ufo',
  titel: 'Ufo-Sichtungen',
  kurz: 'Sechs Nächte, über die bis heute gesprochen wird',
  einleitung:
      'Hier stehen Sichtungen, die viele Menschen gesehen oder die Behörden untersucht haben. Du liest, was Zeugen erzählen und was in den Berichten steht.',
  foto: 'assets/ghosts/irrlicht.webp',
  themen: [
    AktenThema(
      id: 'raetsel_nuernberg',
      titel: 'Die Himmelsschlacht über Nürnberg',
      zeit: '14. April 1561',
      kurz: 'Ein Flugblatt zeigt Kugeln, Kreuze und Röhren am Morgenhimmel.',
      erzaehlt:
          'Im Morgengrauen sollen viele Männer und Frauen in Nürnberg hunderte Kugeln, Stangen und Kreuze am Himmel gesehen haben. Sie schienen miteinander zu kämpfen. Am Ende fielen sie mit Rauch zur Erde, und ein großer schwarzer Speer erschien. Manche lesen das heute als frühe Ufo-Sichtung.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Erhalten ist ein Flugblatt des Druckers Hans Glaser mit Holzschnitt und Text. Solche Blätter verkauften sich gut und deuteten Zeichen am Himmel als Warnung Gottes. Viele Forscher denken an Nebensonnen und Lichtbögen, die morgens bei Eiskristallen in der Luft entstehen. Nebensonnen siehst du auch im Bilderquiz unter „Originale“.',
      frage: 'Wie würdest du ein Licht beschreiben, für das du kein Wort hast?',
      titelbild: AktenBild(
        datei: 'vorhang/ufo_nuernberg_1561.webp',
        breite: 800,
        hoehe: 900,
        text: 'Das Flugblatt von Hans Glaser aus dem Jahr 1561.',
        herkunft: 'Hans Glaser, 1561, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Himmelserscheinung_%C3%BCber_N%C3%BCrnberg_vom_14._April_1561.jpg',
      ),
      quellen: [
        AktenQuelle(
            'Wikipedia, 1561 celestial phenomenon over Nuremberg (englisch)',
            'https://en.wikipedia.org/wiki/1561_celestial_phenomenon_over_Nuremberg'),
      ],
    ),
    AktenThema(
      id: 'raetsel_arnold',
      titel: 'Kenneth Arnold und die fliegenden Untertassen',
      zeit: '24. Juni 1947',
      kurz:
          'Ein Pilot sieht neun glänzende Dinger, und ein neues Wort entsteht.',
      erzaehlt:
          'Der Privatpilot Kenneth Arnold flog am Mount Rainier vorbei. Er sah neun glänzende Objekte in einer langen Kette. Er schätzte, dass sie schneller flogen als jedes Flugzeug dieser Zeit.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Arnold sagte später, er habe die Bewegung mit Untertassen verglichen, die über Wasser springen. Die Zeitungen machten daraus „fliegende Untertassen“. In den Wochen danach meldeten sehr viele Menschen Ähnliches. Arnold zeichnete für die Luftwaffe auf, was er gesehen hatte. Was es war, ist nie geklärt worden.',
      frage:
          'Was hättest du gesehen, wenn du das Wort Untertasse nie gehört hättest?',
      quellen: [
        AktenQuelle('Wikipedia, Kenneth Arnold UFO sighting (englisch)',
            'https://en.wikipedia.org/wiki/Kenneth_Arnold_UFO_sighting'),
      ],
    ),
    AktenThema(
      id: 'raetsel_bluebook',
      titel: 'Projekt Blue Book',
      zeit: '1952 bis 1969',
      kurz: 'Die US-Luftwaffe sammelt über 12.000 Meldungen.',
      erzaehlt:
          'Viele Menschen glauben, die Luftwaffe habe in diesem Projekt nur beruhigen wollen und die besten Fälle zurückgehalten. Auch der Astronom Allen Hynek, der jahrelang mitarbeitete, übte später Kritik daran.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Das Projekt sammelte 12.618 Meldungen. Bei den meisten nannte die Luftwaffe Wolken, Sterne oder Flugzeuge als Ursache. Ein Teil ging auf geheime Aufklärungsflugzeuge zurück, über die damals niemand sprechen durfte. 701 Meldungen blieben ungeklärt. 1969 wurde das Projekt beendet.',
      frage: 'Was bedeutet „ungeklärt“ für dich?',
      quellen: [
        AktenQuelle('Wikipedia, Project Blue Book (englisch)',
            'https://en.wikipedia.org/wiki/Project_Blue_Book'),
      ],
    ),
    AktenThema(
      id: 'raetsel_rendlesham',
      titel: 'Die Lichter im Wald von Rendlesham',
      zeit: 'Dezember 1980',
      kurz: 'Soldaten gehen in den Wald und finden ein Licht.',
      erzaehlt:
          'In zwei Nächten sahen amerikanische Soldaten Lichter im Wald neben ihrem Stützpunkt in England. Einer beschrieb ein glühendes, metallisches Objekt. Oberstleutnant Charles Halt ging selbst hinaus, maß Strahlung und sprach seine Eindrücke auf ein Tonband.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Das britische Verteidigungsministerium sah keine Gefahr und untersuchte den Fall nicht weiter. Die Polizei sah in jener Nacht nur das Licht eines Leuchtturms. Förster hielten die Abdrücke im Boden für Grabespuren von Kaninchen. Zur selben Zeit war am Himmel eine helle Feuerkugel zu sehen. Einige der Soldaten bleiben bei ihrer Darstellung.',
      frage: 'Kann ein Zeuge ehrlich sein und sich trotzdem irren?',
      titelbild: AktenBild(
        datei: 'vorhang/ufo_rendlesham.webp',
        breite: 1216,
        hoehe: 809,
        text:
            'Der Wald von Rendlesham an der Stelle, von der die Soldaten erzählten.',
        herkunft: 'Simon Leatherdale, geograph.org.uk, CC BY-SA 2.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Supposed_UFO_landing_site_-_Rendlesham_Forest_-_geograph.org.uk_-_263104.jpg',
      ),
      quellen: [
        AktenQuelle('Wikipedia, Rendlesham Forest incident (englisch)',
            'https://en.wikipedia.org/wiki/Rendlesham_Forest_incident'),
      ],
    ),
    AktenThema(
      id: 'raetsel_belgien',
      titel: 'Die dreieckigen Lichter über Belgien',
      zeit: 'November 1989 bis April 1990',
      kurz: 'Viele Menschen melden Dreiecke, zwei Kampfjets steigen auf.',
      erzaehlt:
          'Monatelang sahen Menschen in Belgien große, leise Dreiecke mit Lichtern, darunter auch Polizisten. In der Nacht zum 31. März 1990 zeigte das Radar etwas Unbekanntes. Zwei F-16 stiegen auf und versuchten neunmal, es abzufangen.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Die Piloten sahen nichts. Ein Teil der Radarzeichen gilt als Störung durch die Luft. Das berühmteste Foto dieser Zeit war eine Fälschung. Der Mann, der es gemacht hatte, gab das 2011 im Fernsehen zu. Der Physiker Auguste Meessen hält die Welle trotzdem für ungeklärt.',
      frage:
          'Ändert ein gefälschtes Foto, was du über die anderen Zeugen denkst?',
      quellen: [
        AktenQuelle('Wikipedia, Belgian UFO wave (englisch)',
            'https://en.wikipedia.org/wiki/Belgian_UFO_wave'),
      ],
    ),
    AktenThema(
      id: 'raetsel_marine',
      titel: 'Die Filme der US-Marine',
      zeit: '2004 bis 2020',
      kurz: 'Das Verteidigungsministerium gibt drei Aufnahmen frei.',
      erzaehlt:
          'Kampfpiloten filmten mit Wärmekameras Objekte, die sie nicht kannten. Die Filme kamen 2017 an die Öffentlichkeit. Piloten erzählten von Bewegungen, die kein bekanntes Flugzeug schafft.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Am 27. April 2020 gab das Ministerium drei Filme offiziell frei und nannte die Objekte darin „nicht erkannt“. Als mögliche Ursachen gelten Drohnen, andere Flugzeuge, Fehler der Geräte und Täuschungen durch die schnelle Bewegung der Kamera. Das Ministerium sagt nicht, dass es Außerirdische sind.',
      frage: 'Was kann ein Film zeigen und was nicht?',
      quellen: [
        AktenQuelle('Wikipedia, Pentagon UFO videos (englisch)',
            'https://en.wikipedia.org/wiki/Pentagon_UFO_videos'),
      ],
    ),
    AktenThema(
      id: 'raetsel_hessdalen',
      titel: 'Die Lichter von Hessdalen',
      zeit: 'Seit den 1930er Jahren',
      kurz: 'Ein Tal in Norwegen leuchtet, und Forscher messen mit.',
      erzaehlt:
          'Über dem Tal schweben immer wieder Lichter, mal weiß, mal gelb. Zwischen Ende 1981 und Mitte 1984 sah man sie bis zu zwanzigmal in der Woche. Viele Besucher übernachteten dort, um sie zu sehen.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Seit 1998 steht im Tal eine Messstation. Sie hat Lichter aufgezeichnet. Forscher denken an leuchtende Gase oder an elektrische Vorgänge im Gestein. Keine Erklärung passt bisher auf alles. Heute werden 10 bis 20 Sichtungen im Jahr gemeldet.',
      frage: 'Warum ist dieser Fall für Forscher so wertvoll?',
      quellen: [
        AktenQuelle('Wikipedia, Hessdalen lights (englisch)',
            'https://en.wikipedia.org/wiki/Hessdalen_lights'),
      ],
    ),
  ],
);

const raetselBegegnung = AktenBereich(
  id: 'raetsel_begegnung',
  titel: 'Begegnungen',
  kurz: 'Menschen, die von fremden Wesen erzählen',
  einleitung:
      'Hier erzählen Menschen von Begegnungen mit fremden Wesen. Ob man ihnen glaubt, ist eine persönliche Frage. Ihre Angst danach war oft echt.',
  foto: 'assets/ghosts/wendigo.webp',
  themen: [
    AktenThema(
      id: 'raetsel_kelly',
      titel: 'Die kleinen Wesen von Kelly',
      zeit: '21. August 1955',
      kurz: 'Eine Familie verteidigt ihr Haus eine Nacht lang.',
      erzaehlt:
          'Eine Familie in Kentucky kam nachts zur Polizei. Kleine Wesen mit großen Augen und langen Armen hätten ihr Haus belagert. Man habe auf sie geschossen, aber sie seien wiedergekommen.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Die Polizei fand Einschusslöcher, aber keine Wesen. Die Luftwaffe führte den Fall als Schwindel. Ein anderer Vorschlag: Es waren große Uhus. Sie sind etwa 60 Zentimeter hoch, fliegen lautlos, haben gelbe Augen und verteidigen ihr Nest.',
      frage: 'Was sieht man im Dunkeln, wenn man Angst hat?',
      quellen: [
        AktenQuelle('Wikipedia, Kelly–Hopkinsville encounter (englisch)',
            'https://en.wikipedia.org/wiki/Kelly%E2%80%93Hopkinsville_encounter'),
      ],
    ),
    AktenThema(
      id: 'raetsel_pascagoula',
      titel: 'Zwei Angler in Pascagoula',
      zeit: '11. Oktober 1973',
      kurz: 'Die Polizei lässt heimlich ein Tonband laufen.',
      erzaehlt:
          'Charles Hickson und der junge Calvin Parker sagten, sie seien beim Angeln in ein Flugobjekt geholt und untersucht worden. Noch in der Nacht meldeten sie sich bei der Polizei.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Die Polizisten ließen die beiden allein und nahmen sie heimlich auf. Auch unter sich blieben sie bei ihrer Geschichte und klangen verängstigt. Ein Kritiker vermutet einen Wachtraum von Hickson, den der Jüngere übernahm. Parker hatte zuerst gesagt, er sei die meiste Zeit bewusstlos gewesen.',
      frage: 'Was beweist das Tonband, und was beweist es nicht?',
      quellen: [
        AktenQuelle('Wikipedia, Pascagoula Abduction (englisch)',
            'https://en.wikipedia.org/wiki/Pascagoula_Abduction'),
      ],
    ),
    AktenThema(
      id: 'raetsel_walton',
      titel: 'Fünf Tage verschwunden: Travis Walton',
      zeit: '5. November 1975',
      kurz: 'Ein Waldarbeiter geht auf ein Licht zu.',
      erzaehlt:
          'Sechs Kollegen sagten, ein Strahl habe Travis Walton getroffen. Sie fuhren aus Angst davon. Fünf Tage suchte man ihn, dann rief er selbst an. Er erzählte von einem Raum mit fremden Wesen.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Die Kollegen machten einen Lügentest. Fünf bestanden, einer war nicht auswertbar. Ein früherer Test von Walton selbst fiel schlecht aus. Eine Zeitung zahlte der Gruppe 5.000 Dollar Preisgeld. Lügentests gelten heute nicht als sicher, in keine Richtung.',
      frage: 'Welche Frage hättest du den Kollegen gestellt?',
      quellen: [
        AktenQuelle('Wikipedia, Travis Walton incident (englisch)',
            'https://en.wikipedia.org/wiki/Travis_Walton_UFO_incident'),
      ],
    ),
    AktenThema(
      id: 'raetsel_ariel',
      titel: 'Die Kinder der Ariel-Schule',
      zeit: '16. September 1994',
      kurz: '62 Kinder in Simbabwe erzählen dasselbe Erlebnis.',
      erzaehlt:
          'In der Pause sahen 62 Kinder zwischen sechs und zwölf Jahren silberne Objekte hinter dem Schulhof landen. Einige erzählten von Gestalten in Schwarz mit großen Augen. Manche verstanden eine Warnung: Wir sollen besser auf die Erde achten.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Nicht alle Kinder auf dem Hof sahen etwas. Der Psychiater John Mack sprach zwei Monate später mit ihnen und hielt sie für ehrlich. Kritiker sagen, die Kinder wurden in Gruppen befragt und konnten sich gegenseitig beeinflussen. Die Warnung steht erst in Macks Gesprächen. Viele der heute Erwachsenen bleiben bei dem, was sie sahen.',
      frage: 'Wie fragt man ein Kind, ohne ihm etwas in den Mund zu legen?',
      quellen: [
        AktenQuelle('Wikipedia, Ariel School UFO incident (englisch)',
            'https://en.wikipedia.org/wiki/Ariel_School_UFO_incident'),
      ],
    ),
  ],
);

const raetselZeit = AktenBereich(
  id: 'raetsel_zeit',
  titel: 'Zeitanomalien und Zeitreisen',
  kurz: 'Verlorene Minuten, Reisende und echte Versuche',
  einleitung:
      'Einige Menschen erzählen, sie seien in einer anderen Zeit gewesen. Und die Physik kennt wirklich Uhren, die verschieden schnell gehen. Beides findest du hier.',
  foto: 'assets/ghosts/yurei.webp',
  themen: [
    AktenThema(
      id: 'raetsel_trianon',
      titel: 'Zwei Lehrerinnen im alten Versailles',
      zeit: '10. August 1901',
      kurz: 'Ein Spaziergang, der in die Vergangenheit zu führen schien.',
      erzaehlt:
          'Charlotte Anne Moberly und Eleanor Jourdain besuchten den Park von Versailles. Alles wirkte plötzlich still und flach wie ein Bild. Sie sahen Menschen in alter Kleidung und eine Dame beim Zeichnen. Später waren sie überzeugt: Das war Marie Antoinette.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          '1911 schrieben sie unter falschen Namen ein Buch darüber. Ein Forscher verglich ihre Texte. In der frühesten Fassung steht wenig Übernatürliches, vieles kam erst später dazu. Ein anderer Vorschlag: Der Dichter Robert de Montesquiou feierte dort Feste, bei denen sich die Gäste wie früher kleideten.',
      frage: 'Wie verändert sich eine Erinnerung, wenn man sie oft erzählt?',
      titelbild: AktenBild(
        datei: 'vorhang/zeit_trianon.webp',
        breite: 1216,
        hoehe: 912,
        text: 'Das Petit Trianon in Versailles aus der Luft.',
        herkunft: 'ToucanWings, CC BY-SA 3.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Vue_a%C3%A9rienne_du_domaine_de_Versailles_par_ToucanWings_-_Creative_Commons_By_Sa_3.0_-_052.jpg',
      ),
      quellen: [
        AktenQuelle('Wikipedia, Moberly–Jourdain incident (englisch)',
            'https://en.wikipedia.org/wiki/Moberly%E2%80%93Jourdain_incident'),
      ],
    ),
    AktenThema(
      id: 'raetsel_titor',
      titel: 'John Titor, der Soldat aus dem Jahr 2036',
      zeit: '1998 bis 2001',
      kurz: 'Ein Unbekannter schreibt in Foren, er komme aus der Zukunft.',
      erzaehlt:
          'Er sei nach 1975 geschickt worden, um einen Computer IBM 5100 zu holen. Dieser könne etwas, das in keiner Anleitung stand. Er sagte auch einen Bürgerkrieg in den USA und einen Atomkrieg voraus.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Den Computer gab es wirklich, und er konnte tatsächlich Programme großer Rechner ausführen. Die vorhergesagten Kriege kamen nicht. 2009 führten Nachforschungen zu einem Anwalt in Florida und seinen Brüdern, von denen zwei mit Computern arbeiten. Zugegeben hat es niemand.',
      frage: 'Warum überzeugt ein einziges richtiges Detail so stark?',
      titelbild: AktenBild(
        datei: 'vorhang/zeit_ibm5100.webp',
        breite: 1216,
        hoehe: 890,
        text:
            'Ein IBM 5100 im Museum für Kommunikation in Bern. Nach diesem Computer suchte John Titor angeblich.',
        herkunft: 'Sandstein, CC BY-SA 3.0',
        url: 'https://commons.wikimedia.org/wiki/File:IBM_5100_-_MfK_Bern.jpg',
      ),
      quellen: [
        AktenQuelle('Wikipedia, John Titor (englisch)',
            'https://en.wikipedia.org/wiki/John_Titor'),
      ],
    ),
    AktenThema(
      id: 'raetsel_uhren',
      titel: 'Uhren, die verschieden schnell gehen',
      zeit: 'Oktober 1971',
      kurz: 'Vier Atomuhren fliegen zweimal um die Welt.',
      erzaehlt:
          'Oft hört man, Zeitreisen seien reine Fantasie. Bei Reisen in die Zukunft stimmt das nicht ganz: Wer sich bewegt, für den vergeht die Zeit ein wenig anders.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Joseph Hafele und Richard Keating nahmen vier Atomuhren mit in Linienflugzeuge. Sie flogen einmal nach Osten und einmal nach Westen um die Erde. Danach zeigten die Uhren andere Zeiten als die Uhren am Boden, so wie Einstein es vorhergesagt hatte. Der Unterschied betrug nur Milliardstel Sekunden. Auch dein Navi muss solche Unterschiede ausgleichen.',
      frage: 'Würdest du in die Zukunft reisen, wenn es kein Zurück gäbe?',
      quellen: [
        AktenQuelle('Wikipedia, Hafele–Keating experiment (englisch)',
            'https://en.wikipedia.org/wiki/Hafele%E2%80%93Keating_experiment'),
      ],
    ),
    AktenThema(
      id: 'raetsel_party',
      titel: 'Stephen Hawkings Fest für Zeitreisende',
      zeit: '28. Juni 2009',
      kurz: 'Die Einladung kam erst nach dem Fest.',
      erzaehlt:
          'Viele Filme erzählen von Reisen in die Vergangenheit. Dabei taucht immer dieselbe Frage auf: Was passiert, wenn du etwas änderst, das dich selbst verhindert?',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Stephen Hawking stellte Essen und Getränke bereit und lud erst danach ein. Nur Zeitreisende hätten kommen können. Niemand kam. Er vermutete, dass die Gesetze der Natur Reisen in die Vergangenheit verhindern. Bewiesen ist das nicht. Forscher haben 2014 auch mit Lichtteilchen nachgestellt, wie sich ein Teilchen in einer Zeitschleife verhalten könnte. Wirklich durch die Zeit reiste dabei nichts.',
      frage: 'Was hättest du auf die Einladung geschrieben?',
      quellen: [
        AktenQuelle('Wikipedia, Stephen Hawking (englisch)',
            'https://en.wikipedia.org/wiki/Stephen_Hawking'),
        AktenQuelle('Wikipedia, Time travel (englisch)',
            'https://en.wikipedia.org/wiki/Time_travel'),
        AktenQuelle(
            'Spektrum der Wissenschaft, Quantenphysik erlaubt die Zeitreise',
            'https://www.spektrum.de/news/quantenphysik-erlaubt-die-zeitreise/1313448'),
      ],
    ),
  ],
);

const raetselWelten = AktenBereich(
  id: 'raetsel_welten',
  titel: 'Andere Welten',
  kurz: 'Kinder aus dem Nirgendwo und Welten nebenan',
  einleitung:
      'Gibt es Orte neben unserer Welt? Hier stehen eine alte Sage, ein Mann mit einem erfundenen Pass und eine Idee aus der Physik.',
  foto: 'assets/ghosts/zashiki.webp',
  themen: [
    AktenThema(
      id: 'raetsel_woolpit',
      titel: 'Die grünen Kinder von Woolpit',
      zeit: '12. Jahrhundert',
      kurz: 'Zwei Kinder mit grüner Haut kommen aus einer Grube.',
      erzaehlt:
          'In dem englischen Dorf Woolpit fand man einen Jungen und ein Mädchen mit grünlicher Haut. Niemand verstand ihre Sprache. Sie aßen nur rohe Bohnen. Der Junge starb bald. Das Mädchen lernte die Sprache und erzählte von einem Land ohne helle Sonne, dem Land des heiligen Martin.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Zwei Geistliche schrieben das um 1189 und um 1220 auf. Beide kannten es nur aus Erzählungen. Einige Forscher denken an Kinder flämischer Weber aus dem nahen Ort Fornham St Martin, die sich verlaufen hatten. Eine Mangelkrankheit kann die Haut blass und grünlich machen. Andere halten alles für ein Märchen.',
      frage: 'Wie klingt deine Heimat für jemanden, der sie nicht kennt?',
      titelbild: AktenBild(
        datei: 'vorhang/welt_woolpit.webp',
        breite: 1043,
        hoehe: 1216,
        text: 'Das Ortsschild von Woolpit zeigt die beiden grünen Kinder.',
        herkunft: 'Rod Bacon, CC BY-SA 2.0',
        url: 'https://commons.wikimedia.org/wiki/File:WoolpitSign.jpg',
      ),
      quellen: [
        AktenQuelle('Wikipedia, Green children of Woolpit (englisch)',
            'https://en.wikipedia.org/wiki/Green_children_of_Woolpit'),
      ],
    ),
    AktenThema(
      id: 'raetsel_taured',
      titel: 'Der Mann aus Taured',
      zeit: '1959 und 1960',
      kurz: 'Ein Reisender zeigt den Pass eines Landes, das es nicht gibt.',
      erzaehlt:
          'Im Netz erzählt man: In Tokio landete ein Mann mit einem Pass aus „Taured“. Auf der Karte zeigte er auf Andorra und war verwirrt. In der Nacht verschwand er aus einem bewachten Zimmer. Er kam wohl aus einer anderen Welt.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Den Mann gab es. Er nannte sich John Zegrus und reiste 1959 mit einem selbst gemachten Pass nach Japan ein. Er wurde aber nicht unsichtbar: Am 10. August 1960 verurteilte ihn ein Gericht in Tokio zu einem Jahr Haft. Danach wurde er nach Hongkong gebracht. Die Geschichte vom Verschwinden kam erst später dazu.',
      frage:
          'Welcher Teil der Geschichte gefällt dir besser, der wahre oder der erfundene?',
      quellen: [
        AktenQuelle('Wikipedia, John Zegrus (englisch)',
            'https://en.wikipedia.org/wiki/Man_from_Taured'),
      ],
    ),
    AktenThema(
      id: 'raetsel_viele',
      titel: 'Die Idee der vielen Welten',
      zeit: 'Seit 1957',
      kurz: 'Jede Möglichkeit könnte irgendwo wahr werden.',
      erzaehlt:
          'Oft heißt es, die Physik habe Paralleluniversen bewiesen. Dort lebe jeder von uns noch einmal, mit anderen Entscheidungen.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Der Physiker Hugh Everett schlug 1957 vor, dass bei einer Messung an kleinsten Teilchen alle Ergebnisse wahr werden, jedes in einer eigenen Welt. Die Rechnungen passen genauso gut zu anderen Deutungen. Man kann in diese Welten nicht hineinsehen, und bisher kennt niemand einen Versuch, der die Frage entscheidet. Es bleibt eine ernsthafte Idee.',
      frage: 'Würde es dich trösten, dass es dich anderswo anders gibt?',
      quellen: [
        AktenQuelle('Wikipedia, Many-worlds interpretation (englisch)',
            'https://en.wikipedia.org/wiki/Many-worlds_interpretation'),
      ],
    ),
  ],
);

const raetselWunder = AktenBereich(
  id: 'raetsel_wunder',
  titel: 'Wunder und Zeichen',
  kurz: 'Sonne, Wasser, Blut und ein Tuch',
  einleitung:
      'Für viele Menschen sind diese Ereignisse heilig. Wir beschreiben sie mit Achtung und sagen dazu, was Kirche und Forschung herausgefunden haben.',
  foto: 'assets/ghosts/weissefrau.webp',
  themen: [
    AktenThema(
      id: 'raetsel_fatima',
      titel: 'Das Sonnenwunder von Fátima',
      zeit: '13. Oktober 1917',
      kurz: 'Zehntausende schauen zum Himmel.',
      erzaehlt:
          'Drei Hirtenkinder hatten ein Zeichen angekündigt. Tausende standen im Regen auf einem Feld. Dann rissen die Wolken auf. Viele sahen, wie die Sonne sich drehte, Farben warf und auf die Erde zu stürzen schien.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Zeitungen druckten Berichte von Augenzeugen. Schätzungen nennen bis zu 70.000 Menschen. 1930 erklärte die Kirche die Erscheinungen für glaubwürdig. Forscher sagen: Wer lange in die Sonne sieht, sieht Farben und Bewegung, weil die Netzhaut gereizt ist. Mach das bitte nie nach, es kann dich blind machen.',
      frage: 'Was macht es mit einem Erlebnis, wenn viele es teilen?',
      titelbild: AktenBild(
        datei: 'vorhang/wunder_fatima.webp',
        breite: 1216,
        hoehe: 861,
        text: 'Menschen blicken am 13. Oktober 1917 in Fátima zur Sonne.',
        herkunft: 'Aufnahme von 1917, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:People_looking_miracle_sun.jpg',
      ),
      quellen: [
        AktenQuelle('Wikipedia, Miracle of the Sun (englisch)',
            'https://en.wikipedia.org/wiki/Miracle_of_the_Sun'),
      ],
    ),
    AktenThema(
      id: 'raetsel_lourdes',
      titel: 'Die Quelle von Lourdes',
      zeit: 'Seit 1858',
      kurz: 'Ein Mädchen sieht eine Dame, und Kranke kommen bis heute.',
      erzaehlt:
          'Die 14-jährige Bernadette Soubirous sah in einer Grotte achtzehnmal eine Dame in Weiß. Dort fließt eine Quelle. Seither kommen Kranke aus aller Welt, und manche berichten von Heilung.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'In Lourdes prüft ein Büro mit Ärzten jeden gemeldeten Fall. Die Krankheit muss sicher festgestellt sein, und die Heilung muss ohne Erklärung bleiben. Nur sehr wenige Fälle hat die Kirche als Wunder anerkannt. Auch schwere Krankheiten verschwinden in seltenen Fällen von selbst. Eine Reise dorthin kann Kraft geben, sie ersetzt keine Behandlung.',
      frage: 'Was kann Hoffnung, und was kann sie nicht?',
      titelbild: AktenBild(
        datei: 'vorhang/wunder_lourdes.webp',
        breite: 942,
        hoehe: 1216,
        text: 'Bernadette Soubirous, um 1861 oder 1862.',
        herkunft: 'Abbé P. Bernadou, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Bernadette_Soubirous.jpg',
      ),
      quellen: [
        AktenQuelle('Wikipedia, Lourdes apparitions (englisch)',
            'https://en.wikipedia.org/wiki/Lourdes_apparitions'),
        AktenQuelle('Wikipedia, Lourdes Medical Bureau (englisch)',
            'https://en.wikipedia.org/wiki/Lourdes_Medical_Bureau'),
      ],
    ),
    AktenThema(
      id: 'raetsel_januarius',
      titel: 'Das Blut des heiligen Januarius',
      zeit: 'Seit 1389',
      kurz: 'Dreimal im Jahr schaut Neapel auf ein Glas.',
      erzaehlt:
          'In einem verschlossenen Glas wird eine dunkle Masse aufbewahrt. Sie gilt als Blut des Heiligen. An drei Tagen im Jahr wird sie vor den Augen der Gläubigen flüssig. Bleibt das aus, fürchten viele ein Unglück.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Zum ersten Mal aufgeschrieben wurde das 1389. Das Glas darf nicht geöffnet werden, deshalb kennt niemand den Inhalt sicher. Der Chemiker Luigi Garlaschelli mischte mit Mitteln des 14. Jahrhunderts ein Gel, das beim Bewegen flüssig wird. Ob im Glas dasselbe ist, weiß man nicht.',
      frage: 'Müsste man das Glas öffnen?',
      quellen: [
        AktenQuelle('Wikipedia, Saint Januarius (englisch)',
            'https://en.wikipedia.org/wiki/Januarius'),
      ],
    ),
    AktenThema(
      id: 'raetsel_turin',
      titel: 'Das Grabtuch von Turin',
      zeit: 'Seit dem 14. Jahrhundert bekannt',
      kurz: 'Ein Leinentuch mit dem Abbild eines Mannes.',
      erzaehlt:
          'Auf dem Tuch sieht man schwach Vorderseite und Rücken eines gekreuzigten Mannes. Auf dem Negativ eines Fotos von 1898 wirkt das Gesicht viel deutlicher. Viele Gläubige halten es für das Tuch Jesu.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          '1988 bestimmten drei Labore in Oxford, Zürich und Arizona das Alter. Das Ergebnis: zwischen 1260 und 1390. Einige Forscher meinten, die Probe stamme von einer geflickten Stelle. Nachprüfungen stützten diesen Einwand nicht. Wie das Bild genau entstand, ist weiter unklar.',
      frage:
          'Verliert das Tuch für Gläubige seinen Wert, wenn es aus dem Mittelalter stammt?',
      quellen: [
        AktenQuelle('Wikipedia, Shroud of Turin (englisch)',
            'https://en.wikipedia.org/wiki/Shroud_of_Turin'),
      ],
    ),
    AktenThema(
      id: 'raetsel_zeitoun',
      titel: 'Das Licht über Zeitoun',
      zeit: '1968 bis 1971',
      kurz: 'Muslime und Christen sehen eine helle Gestalt.',
      erzaehlt:
          'Auf dem Dach einer Kirche in Kairo sahen Menschen eine leuchtende Frau. Jahrelang kamen nachts große Mengen. Viele hielten sie für Maria. Unter den Zeugen waren Christen und Muslime.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Die koptische Kirche erkannte die Erscheinung am 4. Mai 1968 an. Es gibt nur wenige, unscharfe Fotos. Auch Zeugen, die nebeneinander standen, sahen Verschiedenes: der eine die ganze Gestalt, sein Zwillingsbruder nur einen schwachen Strahl. Im Mai 1968 starben fünfzehn Menschen im Gedränge vor einer anderen Kirche.',
      frage: 'Warum sehen zwei Menschen am selben Ort nicht dasselbe?',
      quellen: [
        AktenQuelle('Wikipedia, Our Lady of Zeitoun (englisch)',
            'https://en.wikipedia.org/wiki/Our_Lady_of_Zeitoun'),
      ],
    ),
  ],
);

const raetselStjoseph = AktenBereich(
  id: 'raetsel_stjoseph',
  titel: 'Waisenhaus St. Joseph',
  kurz: 'Was ehemalige Heimkinder erzählten',
  einleitung:
      'Hier geht es um Gewalt gegen Kinder. Lies es nur, wenn es dir damit gut geht. Wir zeigen keine Bilder und nennen keine Namen von Beschuldigten.',
  foto: 'assets/ghosts/greyfriar.webp',
  hinweis:
      'Hast du selbst Gewalt erlebt oder machst du dir Sorgen um ein Kind? Das Hilfe-Telefon Sexueller Missbrauch ist kostenlos und anonym: 0800 22 55 530. Kinder und Jugendliche erreichen die Nummer gegen Kummer unter 116 111. In Gefahr wähle 110.',
  themen: [
    AktenThema(
      id: 'raetsel_burlington',
      titel: 'Das Waisenhaus von Burlington',
      zeit: 'Bis 1974 in Betrieb, Bericht 2020',
      kurz: 'Jahrzehnte später werden frühere Heimkinder gehört.',
      erzaehlt:
          'In den 1990er Jahren erzählten frühere Heimkinder aus Burlington in den USA von Schlägen, Demütigung und sexueller Gewalt. Einige sagten, sie hätten gesehen, wie Kinder starben. Dutzende von ihnen klagten vor Gericht. 2018 machte ein langer Zeitungsbericht den Fall weltweit bekannt. Im Netz nennt man das Haus heute oft einen Spukort.',
      unterlagenTitel: 'Was man weiß',
      unterlagen:
          'Danach prüfte eine Arbeitsgruppe aus Polizei, Stadt und Staatsanwaltschaft alles neu. Am 14. Dezember 2020 erschien ihr Bericht. Sie hielt fest, dass Kinder in dem Heim misshandelt wurden und dass Behörden damals zu wenig taten. Für einen Mord fand sie keine ausreichenden Beweise, auch nicht in hunderten Sterbeurkunden. Die anderen Taten waren verjährt. Später konnten die Betroffenen in einem eigenen Verfahren gemeinsam sagen, was sie brauchen.',
      quellen: [
        AktenQuelle(
            'Generalstaatsanwalt von Vermont, Bericht der Arbeitsgruppe 2020, Teil 1',
            'https://ago.vermont.gov/sites/ago/files/wp-content/uploads/2020/12/Task-Force-Report-Part-1.pdf'),
        AktenQuelle(
            'Seven Days, Bericht über die Untersuchung, Dezember 2020 (englisch)',
            'https://www.sevendaysvt.com/news/orphanage-task-force-finds-credible-evidence-of-abuse-but-not-murder-31886588/'),
      ],
    ),
  ],
);

const raetselBereiche = <AktenBereich>[
  raetselUfo,
  raetselBegegnung,
  raetselZeit,
  raetselWelten,
  raetselWunder,
  raetselStjoseph,
];

/// Where a riddle happened, for the shared map.
class RaetselOrt {
  const RaetselOrt(this.id, this.lat, this.lon);
  final String id;
  final double lat;
  final double lon;
}

const raetselOrte = <RaetselOrt>[
  RaetselOrt('raetsel_nuernberg', 49.45, 11.08),
  RaetselOrt('raetsel_arnold', 46.85, -121.76),
  RaetselOrt('raetsel_bluebook', 39.82, -84.05),
  RaetselOrt('raetsel_rendlesham', 52.09, 1.44),
  RaetselOrt('raetsel_belgien', 50.63, 5.05),
  RaetselOrt('raetsel_marine', 31.5, -117.5),
  RaetselOrt('raetsel_hessdalen', 62.79, 11.19),
  RaetselOrt('raetsel_kelly', 36.97, -87.47),
  RaetselOrt('raetsel_pascagoula', 30.37, -88.56),
  RaetselOrt('raetsel_walton', 34.5, -110.6),
  RaetselOrt('raetsel_ariel', -17.87, 31.28),
  RaetselOrt('raetsel_trianon', 48.82, 2.11),
  RaetselOrt('raetsel_titor', 27.95, -82.46),
  RaetselOrt('raetsel_uhren', 38.92, -77.07),
  RaetselOrt('raetsel_party', 52.2, 0.12),
  RaetselOrt('raetsel_woolpit', 52.22, 0.89),
  RaetselOrt('raetsel_taured', 35.68, 139.76),
  RaetselOrt('raetsel_viele', 40.35, -74.66),
  RaetselOrt('raetsel_fatima', 39.63, -8.67),
  RaetselOrt('raetsel_lourdes', 43.1, -0.06),
  RaetselOrt('raetsel_januarius', 40.85, 14.26),
  RaetselOrt('raetsel_turin', 45.07, 7.69),
  RaetselOrt('raetsel_zeitoun', 30.13, 31.31),
  RaetselOrt('raetsel_burlington', 44.49, -73.22),
];
