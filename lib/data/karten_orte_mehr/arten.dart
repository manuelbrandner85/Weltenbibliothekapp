// What kind of place it is, explained once per kind. Shown below the first
// sentence of every place from karten_orte_mehr/*.dart.

const ortArten = <String, String>{
  // Energie
  'steinkreis':
      'Steinkreise entstanden vor allem in der Jungsteinzeit und der '
          'Bronzezeit, viele davon auf den Britischen Inseln. Die Menschen '
          'stellten unbehauene Steine in einen Ring, manchmal mit Wall und '
          'Graben. Einige Kreise sind auf den Sonnenstand zur Sommer- oder '
          'Wintersonnenwende ausgerichtet. Wofür sie dienten, hat niemand '
          'aufgeschrieben. Grabungen fanden Gräber, Feuerstellen und Reste '
          'von Festen.',
  'menhir':
      'Ein Menhir ist ein einzelner, aufrecht gesetzter Stein. Das Wort '
          'kommt aus dem Bretonischen und heißt langer Stein. Die meisten '
          'stehen seit der Jungsteinzeit. Um viele ranken sich Sagen von '
          'Riesen, Feen oder versteinerten Menschen. In der Radiästhesie '
          'gelten sie als Punkte starker Erdkraft.',
  'dolmen':
      'Ein Dolmen besteht aus großen Tragsteinen und einer Deckplatte. '
          'Früher lag meist ein Hügel aus Erde oder Steinen darüber. Die '
          'Menschen der Jungsteinzeit bestatteten darin ihre Toten, oft '
          'viele Generationen lang in derselben Kammer.',
  'ganggrab':
      'Bei einem Ganggrab führt ein niedriger Gang aus Steinen in eine '
          'Grabkammer unter einem Hügel. Manche Gänge sind so gebaut, dass '
          'die Sonne an einem bestimmten Tag des Jahres bis in die Kammer '
          'scheint. Die Anlagen sind oft über 4.000 Jahre alt.',
  'berg':
      'Heilige Berge gelten in vielen Religionen als Sitz der Götter oder '
          'als Ort, an dem Himmel und Erde sich berühren. Pilger umrunden '
          'sie, steigen zu einem Schrein hinauf oder lassen den Gipfel aus '
          'Achtung unbetreten.',
  'quelle':
      'An heiligen Quellen baten Menschen um Heilung und legten Gaben ab. '
          'Auf Sardinien bauten die Menschen der Bronzezeit dafür fein '
          'gefügte Brunnentempel mit Treppen hinunter zum Wasser. Viele '
          'alte Quellen bekamen später einen christlichen Namen und werden '
          'bis heute besucht.',
  'hain':
      'Heilige Haine sind Waldstücke, in denen niemand Bäume fällt oder '
          'jagt, weil dort Ahnen oder Gottheiten wohnen. Dadurch haben sich '
          'in ihnen oft Pflanzen erhalten, die ringsum verschwunden sind.',
  'stupa':
      'Ein Stupa ist ein buddhistischer Bau, der Reliquien oder heilige '
          'Schriften birgt. In Tibet heißt er Chörten. Die Form steht für den '
          'Weg zur Erleuchtung. Gläubige gehen im Uhrzeigersinn um ihn herum '
          'und beten dabei.',
  'buddha':
      'Buddhistische Tempel sind Orte der Andacht, der Lehre und der '
          'Meditation. In der Haupthalle steht meist eine Statue des Buddha. '
          'Viele Tempel gehören zu einem Kloster, in dem Mönche oder Nonnen '
          'leben, und öffnen morgens für stilles Sitzen oder Rezitation.',
  'tempelBuddhaDao':
      'In chinesischen Tempeln liegen Buddhismus, Daoismus und die '
          'Verehrung der Ahnen oft nah beieinander. Die Hallen stehen '
          'hintereinander auf einer Achse, mit Höfen dazwischen. Besucher '
          'zünden Räucherstäbchen an und verneigen sich vor den Figuren.',
  'hindu':
      'Ein Hindu-Tempel ist das Haus einer Gottheit. Ihr Bild steht im '
          'innersten Raum, der Garbhagriha heißt. Der Turm darüber erinnert '
          'an den Weltenberg Meru. Gläubige kommen zum Darshan, dem Moment, '
          'in dem sie die Gottheit sehen und von ihr gesehen werden.',
  'jain':
      'Jain-Tempel sind den Tirthankaras gewidmet, den Lehrern, die nach '
          'dem Glauben der Jains den Kreislauf der Wiedergeburten verlassen '
          'haben. Oberstes Gebot ist Ahimsa: keinem Lebewesen zu schaden. '
          'Viele Tempel sind für ihre feinen Arbeiten aus Marmor berühmt.',
  'schrein':
      'Ein Schrein ist im japanischen Shintō der Wohnort von Kami, den '
          'göttlichen Kräften in Natur, Ahnen und besonderen Dingen. Man '
          'geht durch ein Torii, wäscht Hände und Mund, verneigt sich und '
          'klatscht zweimal in die Hände.',
  'griechisch':
      'Griechische Tempel waren Häuser für das Bild einer Gottheit, keine '
          'Räume für eine Gemeinde. Opfer und Gebete fanden draußen am Altar '
          'statt. Die Säulen folgen festen Ordnungen: dorisch, ionisch oder '
          'korinthisch. Ursprünglich waren die Tempel bunt bemalt.',
  'roemisch':
      'Römische Tempel stehen meist erhöht auf einem Podium mit einer '
          'Freitreppe an der Vorderseite. Geopfert wurde am Altar davor. Viele '
          'überlebten, weil sie später als Kirche, Lager oder Wohnhaus '
          'weiter genutzt wurden.',
  'aegypten':
      'Altägyptische Tempel und Gräberfelder gehörten zusammen: Im Tempel '
          'versorgten Priester die Götter und die verstorbenen Könige mit '
          'Opfern. Reliefs und Hieroglyphen an den Wänden zeigen diese '
          'Rituale. Der Zugang führte vom hellen Hof in immer dunklere und '
          'engere Räume.',
  'hoehle':
      'Die meisten Schauhöhlen entstanden, weil saures Regenwasser über '
          'Jahrtausende Kalkstein auflöste. Tropft das Wasser in der Höhle, '
          'bleibt Kalk zurück und bildet Stalaktiten von oben und Stalagmiten '
          'von unten. Oft wachsen sie nur wenige Zentimeter in tausend Jahren.',
  'geysir':
      'Ein Geysir ist eine heiße Quelle, die Wasser und Dampf in die Höhe '
          'schleudert. Tief im Gestein heizt Magma das Grundwasser auf. Ein '
          'enger Schlot hält es fest, bis der Druck zu groß wird. Auf der '
          'ganzen Erde gibt es nur etwa tausend aktive Geysire.',
  'felsentor':
      'Felsentore entstehen, wenn Wind, Regen, Frost oder Brandung '
          'weicheres Gestein abtragen und härteres stehen bleibt. Sie sind '
          'nicht für die Ewigkeit: Immer wieder stürzt ein bekannter Bogen '
          'ein. In vielen Gegenden gelten sie als Tore in eine andere Welt.',
  // Materie
  'sternwarte':
      'Große Sternwarten stehen auf hohen, trockenen Bergen, fern von den '
          'Lichtern der Städte. Dort ist die Luft ruhig und klar. Ihre Spiegel '
          'sammeln Licht, das Milliarden Jahre unterwegs war.',
  'radioteleskop':
      'Radioteleskope empfangen Radiowellen aus dem All statt Licht. Damit '
          'lassen sich Pulsare, Gaswolken und die Umgebung schwarzer Löcher '
          'untersuchen. Einige Anlagen suchten auch nach Signalen fremder '
          'Zivilisationen. Ein gesichertes Signal gab es bisher nicht.',
  'beschleuniger':
      'Teilchenbeschleuniger bringen winzige Teilchen fast auf '
          'Lichtgeschwindigkeit und lassen sie zusammenstoßen oder starke '
          'Röntgenstrahlung abgeben. Aus den Spuren lesen Physiker, woraus '
          'Materie besteht. Auch Medizin und Materialforschung nutzen solche '
          'Anlagen.',
  'kernkraft':
      'In einem Kernkraftwerk spalten sich Atomkerne von Uran. Die Wärme '
          'macht aus Wasser Dampf, der Turbinen antreibt. Im Betrieb entsteht '
          'wenig Kohlendioxid. Dafür bleibt Abfall zurück, der sehr lange '
          'strahlt, und ein schwerer Unfall trifft ganze Regionen.',
  'raumbahnhof':
      'Startplätze für Raketen liegen gern nah am Äquator, weil die Drehung '
          'der Erde dort am meisten Schwung mitgibt, und an Küsten oder in '
          'dünn besiedelten Gebieten, falls etwas abstürzt. Viele dienten '
          'zuerst dem Militär.',
  'militaer':
      'Militärstützpunkte sind Orte, über die oft nur wenig öffentlich ist. '
          'Was bekannt ist, stammt aus Regierungsangaben, freigegebenen Akten, '
          'Luftbildern und Berichten von Journalisten.',
  'bunker':
      'Bunker wurden gegen Luftangriffe gebaut, im Kalten Krieg auch gegen '
          'Atomwaffen. Regierungen wollten darin weiterarbeiten können. Viele '
          'Anlagen blieben jahrzehntelang geheim und sind heute Museen.',
  'lager':
      'In den Konzentrationslagern hielten die Nationalsozialisten und ihre '
          'Verbündeten Juden, Sinti und Roma, politische Gegner, '
          'Kriegsgefangene, Homosexuelle und viele andere fest. Millionen '
          'Menschen wurden ermordet oder starben an Hunger, Krankheit und '
          'Zwangsarbeit. Viele Orte sind heute Gedenkstätten.',
  'lagerAnders':
      'In Lagern wie diesem wurden Menschen ohne Gerichtsurteil '
          'festgehalten, allein wegen ihrer Herkunft oder Überzeugung. Wer '
          'den Ort besucht, findet heute meist eine Gedenkstätte.',
  'schlacht':
      'Zahlen zu Truppen und Toten aus älteren Schlachten stammen meist von '
          'einer Seite und sind oft übertrieben. Historiker vergleichen deshalb '
          'mehrere Berichte und das, was Archäologen am Ort finden.',
  'massaker':
      'Bei einem Massaker werden viele Menschen getötet, die sich nicht '
          'wehren können. Orte wie dieser sind wichtig, damit Namen und '
          'Verantwortliche nicht vergessen werden. Oft dauerte es Jahrzehnte, '
          'bis eine Regierung die Tat eingestand.',
  'anschlag':
      'Ein Attentat kann die Geschichte eines Landes in wenigen Sekunden '
          'ändern. Gesichertes steht in Gerichtsurteilen und '
          'Untersuchungsberichten. Offene Fragen bleiben oft trotzdem.',
  'flugunfall':
      'Nach einem Flugunfall suchen unabhängige Ermittler nach der Ursache. '
          'Sie werten Flugschreiber, Funk und Trümmer aus. Ihre Berichte sind '
          'öffentlich und haben das Fliegen Schritt für Schritt sicherer '
          'gemacht.',
  'wrack':
      'Ein Schiff erzählt im Wrack von seiner letzten Fahrt. Viele Wracks '
          'sind Gräber und stehen unter Schutz. Tauchroboter machen heute '
          'Aufnahmen aus Tiefen, die kein Mensch lange aushält.',
  'oelpest':
      'Läuft Öl ins Meer, verklebt es das Gefieder von Vögeln und legt sich '
          'über Strände und Wattflächen. Einen Teil bauen Bakterien ab, anderes '
          'bleibt Jahrzehnte im Boden. Nach großen Unfällen wurden die Regeln '
          'für Tanker und Bohrinseln strenger.',
  'industrieunfall':
      'Hinter großen Industrieunfällen steht selten ein einzelner Fehler. '
          'Meist kommen gesparte Wartung, fehlende Warnungen und '
          'Fehlentscheidungen zusammen. Untersuchungsberichte zeigen, was '
          'danach geändert wurde.',
  'atomunfall':
      'Bei einem Atomunfall tritt Strahlung aus, die man weder sieht noch '
          'riecht. Wie schwer ein Unfall ist, gibt die INES-Skala von 1 bis 7 '
          'an. Betroffene Gebiete bleiben oft lange gesperrt.',
  'vulkan':
      'Bei großen Ausbrüchen steigt Asche viele Kilometer hoch, und '
          'glühende Wolken aus Gas und Gestein rasen die Hänge hinunter. Feine '
          'Schwefelteilchen können das Klima auf der ganzen Erde für ein paar '
          'Jahre abkühlen.',
  // Vorhang
  'zentralbank':
      'Eine Zentralbank gibt das Geld eines Landes aus, legt den Leitzins '
          'fest und hält Reserven aus Devisen und Gold. Von ihrer Entscheidung '
          'hängt ab, wie teuer Kredite sind. Die meisten arbeiten unabhängig '
          'von der Regierung. Wie weit das gehen soll, ist eine politische '
          'Streitfrage.',
  'boerse':
      'An einer Börse werden Aktien, Anleihen und andere Papiere gehandelt. '
          'Firmen holen sich dort Geld, Anleger kaufen Anteile. Heute laufen '
          'die meisten Geschäfte in Bruchteilen von Sekunden über Computer. '
          'Viele Börsen sind selbst Aktiengesellschaften.',
  'investmentbank':
      'Investmentbanken begleiten Firmen an die Börse, vermitteln '
          'Übernahmen und handeln mit Wertpapieren. Ihr Einfluss wächst mit '
          'der Größe der Geschäfte. Seit der Finanzkrise ab 2007 gelten für '
          'sie strengere Regeln.',
  'denkfabrik':
      'Denkfabriken schreiben Studien und beraten Politik und Medien. '
          'Entscheidend ist, wer sie bezahlt: Staat, Stiftungen, Firmen oder '
          'Spender. Viele veröffentlichen ihre Geldgeber, manche nur '
          'teilweise. Es lohnt sich, beim Lesen einer Studie danach zu schauen.',
  'international':
      'Internationale Organisationen werden von Staaten oder Verbänden '
          'gegründet, um Regeln und Aufgaben zu teilen, die kein Land allein '
          'lösen kann. Ihre Macht reicht so weit, wie die Mitglieder es '
          'zulassen. Haushalt, Abstimmungen und Beschlüsse sind meist '
          'öffentlich.',
  'dienst':
      'Nachrichtendienste sammeln Informationen, die andere geheim halten '
          'wollen. In Demokratien sollen Parlamente und Gerichte sie '
          'kontrollieren. Was sie früher taten, zeigen freigegebene Akten und '
          'Untersuchungsausschüsse. Geheimpolizeien in Diktaturen richteten '
          'sich vor allem gegen das eigene Volk.',
  'agentur':
      'Nachrichtenagenturen liefern Meldungen und Bilder an Zeitungen, '
          'Sender und Webseiten. Deshalb steht derselbe Text oft wortgleich in '
          'vielen Medien. Wer wissen will, woher eine Nachricht kommt, schaut '
          'auf das Kürzel der Agentur.',
  'sender':
      'Fernsehsender erreichen viele Menschen zugleich. Wichtig ist, wem ein '
          'Sender gehört: dem Staat, der Allgemeinheit über Gebühren oder '
          'einem Konzern. Das sagt noch nichts über einen einzelnen Bericht, '
          'hilft aber beim Einordnen.',
  'zeitung':
      'Zeitungen prägen, worüber ein Land spricht. Hinter einem Titel stehen '
          'ein Verlag und seine Eigentümer. Nachricht und Meinung sollten '
          'getrennt sein. Wer mehrere Zeitungen nebeneinander liest, sieht '
          'schnell, was jede weglässt.',
  'konzern':
      'Medienkonzerne bündeln Sender, Studios und Plattformen unter einem '
          'Dach. Je weniger Eigentümer es gibt, desto wichtiger sind '
          'unabhängige Redaktionen und Kartellbehörden.',
  'uni':
      'Universitäten bilden viele von denen aus, die später Politik, '
          'Wirtschaft und Forschung leiten. Aus gemeinsamen Studienjahren '
          'entstehen Netzwerke, die lange halten. Geld kommt vom Staat, aus '
          'Gebühren, von Stiftungen und von Firmen.',
  'raumfahrt':
      'Raumfahrtbehörden planen Satelliten, Forschung und bemannte Flüge. '
          'Viele ihrer Techniken dienen zugleich dem Militär. Haushalte und '
          'die meisten Missionsdaten sind öffentlich einsehbar.',
  'kathedrale':
      'Eine Kathedrale ist die Kirche eines Bischofs. Das Wort kommt von '
          'cathedra, seinem Stuhl. Der Bau dauerte oft über hundert Jahre und '
          'zeigte auch, wie reich und mächtig Stadt und Kirche waren. Viele '
          'Könige wurden in solchen Kirchen gekrönt oder begraben.',
  'ordensburg':
      'Der Deutsche Orden war ein Ritterorden der Kreuzzugszeit. Im 13. und '
          '14. Jahrhundert eroberte er Gebiete an der Ostsee und regierte sie '
          'von Burgen aus Backstein. In ihnen lebten die Ritterbrüder wie in '
          'einem Kloster. Nach der Niederlage bei Tannenberg 1410 verlor der '
          'Orden an Macht.',
  // Ursprung
  'pyramide':
      'Pyramiden bauten viele Kulturen, in Ägypten als Grab für Könige, in '
          'Mittelamerika als Unterbau für Tempel. Spuren von Steinbrüchen, '
          'Rampen, Werkzeugen und Arbeitersiedlungen zeigen, wie gebaut wurde. '
          'Wie genau die schwersten Blöcke an ihren Platz kamen, wird weiter '
          'erforscht.',
  'nekropole':
      'Eine Nekropole ist eine Stadt der Toten: ein großes Gräberfeld, oft '
          'über viele Jahrhunderte genutzt. Beigaben und Wandbilder verraten, '
          'wie Menschen lebten und was sie nach dem Tod erwarteten.',
  'huegelgrab':
      'Für ein Hügelgrab schütteten viele Hände Erde oder Steine über eine '
          'Grabkammer. So ehrten Menschen von der Jungsteinzeit bis ins frühe '
          'Mittelalter ihre Fürsten und Familien. Ungestörte Gräber mit '
          'Schmuck, Wagen oder Schiffen sind selten und sehr aufschlussreich.',
  'tell':
      'Ein Tell ist ein Hügel aus den Resten vieler Städte. Häuser aus '
          'Lehmziegeln zerfielen, und die Menschen bauten auf dem Schutt neu. '
          'So liegen Jahrtausende übereinander wie Seiten in einem Buch, die '
          'ältesten ganz unten.',
  'nuraghe':
      'Nuraghen sind runde Türme aus großen Steinen, die es nur auf Sardinien '
          'gibt. Rund 7.000 stehen noch. Die Menschen der Bronzezeit bauten '
          'sie ohne Mörtel, manche mit mehreren Türmen, Mauern und einem Dorf '
          'ringsum.',
  'oppidum':
      'Ein Oppidum war eine befestigte Stadt der Kelten in den letzten '
          'beiden Jahrhunderten vor Christus. Innerhalb der Mauern gab es '
          'Werkstätten, Märkte und Münzprägung. Viele wurden nach der '
          'römischen Eroberung verlassen oder umgebaut.',
  'burgwall':
      'Befestigte Höhen boten Schutz und zeigten Macht. Viele wurden von der '
          'Eisenzeit bis ins Mittelalter immer wieder ausgebaut. Aus manchen '
          'entstand später eine Burg oder der Kern einer ganzen Stadt.',
  'altestadt':
      'In den Ruinen alter Städte lassen sich Straßen, Wasserleitungen, '
          'Tempel und Wohnhäuser noch ablesen. Aufgegeben wurden sie wegen '
          'Krieg, Erdbeben, versandeten Häfen oder neuer Handelswege. '
          'Ausgegraben ist meist nur ein kleiner Teil.',
  'untergrund':
      'In Kappadokien ist der Tuffstein so weich, dass Menschen ganze Städte '
          'in den Boden schlagen konnten. Lüftungsschächte, Brunnen, Ställe und '
          'runde Verschlusssteine erlaubten es, sich dort länger zu verstecken.',
  'felsbild':
      'Felsbilder wurden in den Stein geritzt, geklopft oder gemalt. Sie '
          'zeigen Tiere, Boote, Jäger und Zeichen, die niemand mehr sicher '
          'lesen kann. Das Alter lässt sich oft nur schätzen. Bitte nie '
          'berühren: Schon Hautfett schadet ihnen.',
  'scharrbild':
      'Scharrbilder entstehen, wenn man dunkle Steine oder Grasboden entfernt '
          'und der helle Untergrund sichtbar wird. Ganz zu sehen sind die '
          'größten nur von oben. Ohne Pflege wachsen viele in wenigen '
          'Jahrzehnten zu.',
  'krater':
      'Einschlagkrater entstehen, wenn ein Asteroid die Erde trifft. Der '
          'Aufprall schmilzt Gestein und presst Quarz so stark, dass Spuren '
          'bleiben, die kein Vulkan erzeugt. Auf der Erde sind rund 200 solche '
          'Krater bekannt, viele längst abgetragen oder überwachsen.',
};
