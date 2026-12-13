-- v172: Zeitleiste der Menschheit mit allen Stationen der App.
-- Die neun alten Eintraege bekommen berichtigte Texte, neue kommen dazu.
-- sort_order ist ab jetzt das Jahr (negativ vor unserer Zeitrechnung) und
-- braucht deshalb bigint. Mehrfach ausfuehrbar, loescht nichts.

ALTER TABLE public.ursprung_timeline ALTER COLUMN sort_order TYPE bigint;

GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.ursprung_timeline TO service_role;

INSERT INTO public.ursprung_timeline
  (slug, sort_order, era, year_label, title, category, summary, details, cross_world_refs)
VALUES
  ('urknall', -13800000000, 'Weltall und Erde', 'vor rund 13,8 Milliarden Jahren', 'Der Urknall', 'urkultur',
   'Alles, was es gibt, war einmal unvorstellbar dicht und heiß.',
   'Das Weltall dehnt sich aus. Rechnet man zurück, kommt man zu einem Anfang, an dem alles dicht beisammen und sehr heiß war. Rund 380.000 Jahre danach wurde das Licht frei. Es ist bis heute unterwegs und lässt sich messen. Das Bild zeigt es als Karte des ganzen Himmels.

Was davor war und warum es überhaupt etwas gibt, kann die Physik nicht sagen. Genau dort beginnen auch die Schöpfungsgeschichten der Völker.', '{}'::jsonb),
  ('erste-sterne', -13500000000, 'Weltall und Erde', 'vor rund 13,5 Milliarden Jahren', 'Die ersten Sterne', 'urkultur',
   'Nach langer Dunkelheit ging im Weltall das Licht an.',
   'Am Anfang gab es fast nur Wasserstoff und Helium. Die Schwerkraft zog die Gase zusammen, bis die ersten Sterne zündeten. In ihrem Inneren entstanden Kohlenstoff, Sauerstoff und Eisen. Als die Sterne vergingen, verteilten sie diese Stoffe im All.

Das Eisen in deinem Blut und der Sauerstoff, den du atmest, stammen aus solchen Sternen. Jeder kleine rote Punkt auf dem Bild des Webb-Teleskops ist eine ganze Galaxie aus früher Zeit.', '{}'::jsonb),
  ('sonne-erde', -4570000000, 'Weltall und Erde', 'vor rund 4,6 Milliarden Jahren', 'Sonne und Erde entstehen', 'urkultur',
   'Aus einer Scheibe aus Staub wurden Sonne und Planeten.',
   'Eine Wolke aus Gas und Staub fiel in sich zusammen und drehte sich zu einer Scheibe. In der Mitte zündete die Sonne. Aus den Klumpen ringsum wurden die Planeten. Die ältesten Körnchen in Meteoriten sind 4,567 Milliarden Jahre alt.

So eine Scheibe kann man heute bei anderen Sternen sehen. Das Bild zeigt den jungen Stern HL Tauri. In den dunklen Ringen entstehen wahrscheinlich gerade Planeten.', '{}'::jsonb),
  ('mond', -4500000000, 'Weltall und Erde', 'vor rund 4,5 Milliarden Jahren', 'Der Mond entsteht', 'urkultur',
   'Ein Zusammenstoß gab der Erde ihren Begleiter.',
   'Die Steine, die Astronauten vom Mond mitbrachten, ähneln den Gesteinen der Erde sehr. Die meisten Fachleute gehen deshalb davon aus, dass ein Himmelskörper von der Größe des Mars mit der jungen Erde zusammenstieß. Aus den Trümmern wurde der Mond.

Er hält die Erdachse ruhig. Ohne ihn würden die Jahreszeiten stark schwanken.', '{}'::jsonb),
  ('erstes-leben', -3500000000, 'Weltall und Erde', 'vor mindestens 3,5 Milliarden Jahren', 'Das erste Leben', 'urkultur',
   'Winzige Lebewesen bauten Schichten aus Stein.',
   'Die ältesten sicheren Spuren des Lebens sind Stromatolithen. So heißen Steine aus vielen dünnen Lagen, die von Matten aus Kleinstlebewesen gebaut wurden. Einige in Westaustralien sind rund 3,5 Milliarden Jahre alt.

An der Küste bei Shark Bay wachsen solche Matten noch heute. Wie aus Stoffen ohne Leben das erste Lebewesen wurde, ist offen.', '{}'::jsonb),
  ('sauerstoff', -2400000000, 'Weltall und Erde', 'vor rund 2,4 Milliarden Jahren', 'Die Luft bekommt Sauerstoff', 'urkultur',
   'Kleine grüne Lebewesen veränderten den ganzen Planeten.',
   'Lange gab es in der Luft keinen Sauerstoff. Dann lernten winzige Lebewesen im Meer, aus Sonnenlicht Kraft zu gewinnen. Dabei gaben sie Sauerstoff ab. Zuerst rostete damit das Eisen im Meerwasser. Daraus wurden die rot gestreiften Gesteine auf dem Bild. Später sammelte sich der Sauerstoff in der Luft.

Für viele damalige Lebewesen war das Gas giftig. Für uns ist es der Grund, dass wir atmen.', '{}'::jsonb),
  ('kambrium', -520000000, 'Weltall und Erde', 'vor rund 520 Millionen Jahren', 'Die große Vielfalt der Tiere', 'urkultur',
   'In kurzer Zeit tauchen Augen, Beine und Panzer auf.',
   'In Gesteinen aus der Zeit des Kambriums finden sich plötzlich viele verschiedene Tiere. Manche sahen aus wie nichts, was heute lebt. Anomalocaris war mit seinen Greifarmen und großen Augen einer der ersten großen Jäger im Meer.

Plötzlich heißt hier: im Lauf von etwa 20 Millionen Jahren. Warum es gerade da geschah, wird noch erforscht. Mehr Sauerstoff im Wasser spielte wohl mit.', '{}'::jsonb),
  ('dinosaurier-ende', -66000000, 'Weltall und Erde', 'vor 66 Millionen Jahren', 'Das Ende der Dinosaurier', 'urkultur',
   'Ein Brocken aus dem All traf die Erde bei Mexiko.',
   'In vielen Ländern liegt im Gestein dieselbe dünne Schicht Ton. Darin steckt viel Iridium, das auf der Erde selten ist und in Meteoriten häufig. 1980 schlossen Luis und Walter Alvarez daraus auf einen Einschlag. Später fand man den Krater bei Chicxulub in Mexiko, rund 180 Kilometer groß.

Rauch und Staub nahmen das Licht. Drei Viertel aller Arten starben aus. Kleine Säugetiere überlebten und hatten nun Platz. Auch die Vögel sind Nachkommen der Dinosaurier.', '{}'::jsonb),
  ('laetoli', -3660000, 'Frühe Menschen', 'vor 3,66 Millionen Jahren', 'Fußspuren in der Asche', 'urkultur',
   'Unsere Vorfahren gingen schon aufrecht.',
   'In Laetoli im heutigen Tansania fiel Vulkanasche, und Regen machte sie weich. Mehrere Wesen liefen darüber. Dann wurde alles zugedeckt. 1978 fand das Team von Mary Leakey die Spuren: Ferse, Fußgewölbe und ein großer Zeh, der nach vorn zeigt.

Die Wesen hatten ein kleines Gehirn und gingen trotzdem auf zwei Beinen wie wir. Das aufrechte Gehen kam also lange vor dem großen Kopf.', '{}'::jsonb),
  ('steinwerkzeuge', -3300000, 'Frühe Menschen', 'vor rund 3,3 Millionen Jahren', 'Die ersten Werkzeuge', 'urkultur',
   'Jemand schlug Stein gegen Stein und bekam eine Klinge.',
   'Am Turkana-See in Kenia lagen bearbeitete Steine, die 3,3 Millionen Jahre alt sind. Damals gab es die Gattung Mensch noch gar nicht, jedenfalls kennt man keine Knochen aus dieser Zeit. Später, vor rund 2,6 Millionen Jahren, werden solche einfachen Geröllwerkzeuge häufig.

Mit einer scharfen Kante konnte man Fleisch schneiden und Knochen öffnen. Die Form blieb eine Million Jahre fast gleich.', '{}'::jsonb),
  ('lucy', -3200000, 'Frühe Menschen', 'vor rund 3,2 Millionen Jahren', 'Lucy', 'urkultur',
   'Ein Skelett aus Äthiopien, benannt nach einem Lied der Beatles.',
   '1974 fand das Team von Donald Johanson in Äthiopien Teile eines Skeletts. Am Abend lief im Lager das Lied „Lucy in the Sky with Diamonds“. So bekam der Fund seinen Namen. In Äthiopien heißt sie Dinkinesh, das bedeutet „du bist wunderbar“.

Lucy war etwa einen Meter groß. Sie ging aufrecht und konnte wahrscheinlich noch gut klettern. Ihr Original liegt in Addis Abeba.', '{}'::jsonb),
  ('turkana-junge', -1500000, 'Frühe Menschen', 'vor rund 1,5 Millionen Jahren', 'Der Junge vom Turkana-See', 'urkultur',
   'Fast ein ganzes Skelett, gebaut wie wir.',
   'In Kenia fand Kamoya Kimeu 1984 das Skelett eines Jungen, der mit etwa neun Jahren starb. Er gehörte zu einer Menschenart, die man Homo erectus nennt. Vom Hals abwärts sieht er uns sehr ähnlich: lange Beine, schmale Hüfte, gut zum weiten Laufen.

Menschen seiner Art waren die ersten, die Afrika verließen. Ihre Spuren findet man bis nach Java.', '{}'::jsonb),
  ('feuer', -1000000, 'Frühe Menschen', 'vor rund einer Million Jahren', 'Das Feuer', 'urkultur',
   'Licht, Wärme und gekochtes Essen.',
   'Tief in der Wonderwerk-Höhle in Südafrika fanden Forscher Asche von Pflanzen und angebrannte Knochen in einer Schicht, die rund eine Million Jahre alt ist. So weit drinnen kann kein Blitz ein Feuer entfacht haben.

Feuer hielt Raubtiere fern und machte Nahrung weich. Vor allem schenkte es den Abend: Man saß zusammen. Viele vermuten, dass dort das Erzählen begann.', '{}'::jsonb),
  ('neandertaler', -430000, 'Frühe Menschen', 'vor rund 430.000 bis 40.000 Jahren', 'Die Neandertaler', 'urkultur',
   'Keine plumpen Keulenträger, sondern unsere nächsten Verwandten.',
   '1856 fanden Arbeiter im Neandertal bei Düsseldorf Knochen, die niemand einordnen konnte. Heute weiß man viel: Neandertaler jagten gemeinsam, pflegten Verletzte, machten Kleber aus Birkenrinde und trugen Schmuck.

Sie trafen auf unsere Vorfahren und bekamen mit ihnen Kinder. Menschen, deren Familien nicht allein aus Afrika stammen, tragen bis heute etwa zwei Prozent ihres Erbguts in sich.', '{}'::jsonb),
  ('homo-sapiens', -300000, 'Frühe Menschen', 'vor rund 300.000 Jahren', 'Unsere eigene Art', 'urkultur',
   'Die bisher ältesten Knochen von Menschen wie uns.',
   'In Jebel Irhoud in Marokko fand man Schädel, deren Gesicht fast aussieht wie das heutiger Menschen. Nur der Hinterkopf ist länglicher. Mehrere Messungen ergaben ein Alter von rund 300.000 Jahren.

Davor hielt man Ostafrika für die alleinige Wiege. Heute denken viele, dass unsere Art in mehreren Gegenden Afrikas zugleich entstand und sich immer wieder mischte.', '{}'::jsonb),
  ('schoeninger-speere', -200000, 'Frühe Menschen', 'vor rund 200.000 Jahren', 'Die Speere von Schöningen', 'urkultur',
   'Die ältesten vollständigen Jagdwaffen der Welt kommen aus Niedersachsen.',
   'In einem Tagebau bei Helmstedt lagen Speere aus Fichte und Kiefer zwischen den Knochen vieler Wildpferde. Sie sind so gut geschnitzt, dass man mit Nachbauten weit und genau werfen kann.

Lange galten sie als 300.000 bis 400.000 Jahre alt. Eine neue Messung von 2025 kommt auf rund 200.000 Jahre. Wer so etwas baut, plant voraus und jagt gemeinsam.', '{}'::jsonb),
  ('blombos', -75000, 'Frühe Menschen', 'vor rund 75.000 Jahren', 'Das erste Muster', 'urkultur',
   'Ein Stück Ocker mit eingeritzten Kreuzen.',
   'In der Blombos-Höhle an der Küste Südafrikas lag ein roter Stein mit einem sauber eingeritzten Muster. Dazu kamen durchbohrte Schneckenhäuser, die jemand als Kette trug, und eine Muschel mit angerührter Farbe.

Für das Überleben braucht man das nicht. Jemand wollte etwas zeigen. Was das Muster hieß, werden wir nie erfahren.', '{}'::jsonb),
  ('toba', -74000, 'Weltall und Erde', 'vor rund 74.000 Jahren', 'Der Ausbruch des Toba', 'urkultur',
   'Der stärkste Vulkanausbruch, seit es uns gibt.',
   'Auf Sumatra brach ein Vulkan mit unvorstellbarer Kraft aus. Zurück blieb ein Loch von 100 Kilometern Länge. Heute liegt darin der Tobasee.

Lange hieß es, dabei sei die Menschheit fast ausgestorben. Ausgrabungen in Indien und Südafrika zeigen aber, dass Menschen dort vor und nach dem Ascheregen weiterlebten.', '{}'::jsonb),
  ('sulawesi', -51200, 'Frühe Menschen', 'vor mindestens 51.200 Jahren', 'Die ältesten bekannten Bilder', 'urkultur',
   'Ein Wildschwein und drei Gestalten in einer Höhle in Indonesien.',
   'Auf der Insel Sulawesi malten Menschen Hände und Tiere an Höhlenwände. In der Höhle Leang Karampuang steht ein Schwein neben drei Figuren, die halb Mensch und halb etwas anderes sind. Es wirkt wie eine Szene aus einer Geschichte.

Gemessen wurde der Kalk, der sich über das Bild gelegt hat. Er ist mindestens 51.200 Jahre alt. Das Foto zeigt Hände aus einer anderen Höhle der Gegend.', '{}'::jsonb),
  ('australien', -50000, 'Frühe Menschen', 'vor mindestens 50.000 Jahren', 'Menschen erreichen Australien', 'urkultur',
   'Sie mussten mit Booten über das offene Meer.',
   'Auch in der Eiszeit, als das Meer viel tiefer lag, war Australien nie mit Asien verbunden. Die ersten Menschen dort waren also Seefahrer. Im Felsdach Madjedbebe fanden sich Werkzeuge und Farbe, deren Alter auf bis zu 65.000 Jahre bestimmt wurde. Über diese Zahl wird gestritten, 50.000 Jahre gelten als sicher.

Die Nachkommen dieser Menschen leben bis heute dort. Sie sagen von sich selbst, dass sie schon immer da waren.', '{}'::jsonb),
  ('venus', -39500, 'Frühe Menschen', 'vor rund 40.000 Jahren', 'Die Frau vom Hohle Fels', 'urkultur',
   'Die älteste bekannte Figur eines Menschen.',
   'Sie ist nur sechs Zentimeter groß und aus Mammutzahn. Brüste und Becken sind stark betont, statt eines Kopfes hat sie eine Öse. Jemand trug sie wohl als Anhänger.

Ist sie eine Göttin, ein Glücksbringer, ein Selbstbild? Aus vielen späteren Jahrtausenden kennt man ähnliche Figuren in ganz Europa. Erklärt hat sie uns niemand.', '{}'::jsonb),
  ('floeten', -39000, 'Frühe Menschen', 'vor rund 40.000 Jahren', 'Die ersten Flöten', 'urkultur',
   'In den Höhlen der Schwäbischen Alb wurde Musik gemacht.',
   'Aus dem Flügelknochen eines Geiers schnitzte jemand eine Flöte mit fünf Löchern. Sie lag in der Höhle Hohle Fels bei Schelklingen, nicht weit von der ältesten bekannten Frauenfigur. Auch Flöten aus Schwan und Mammutzahn wurden gefunden.

Auf Nachbauten lassen sich richtige Melodien spielen. Musik gehört also von Anfang an zu uns.', '{}'::jsonb),
  ('loewenmensch', -38000, 'Frühe Menschen', 'vor rund 40.000 Jahren', 'Der Löwenmensch', 'urkultur',
   'Halb Tier, halb Mensch, geschnitzt aus Mammutzahn.',
   'In einer Höhle bei Ulm lagen Hunderte Splitter aus Elfenbein. Es dauerte Jahrzehnte, sie zusammenzusetzen. Heraus kam eine Gestalt mit dem Kopf eines Löwen und dem Körper eines Menschen, 31 Zentimeter groß.

So ein Wesen gibt es in der Natur nicht. Jemand hat es sich vorgestellt und dann geschnitzt, wohl über 300 Stunden lang. Viele sehen darin ein frühes Zeichen für Glauben oder für die Reise eines Schamanen.', '{}'::jsonb),
  ('hoehlenmalerei', -36000, 'Frühe Menschen', 'vor rund 36.000 bis 17.000 Jahren', 'Chauvet und Lascaux', 'urkultur',
   'Pferde, Löwen und Stiere im Schein von Fackeln.',
   'In der Höhle von Chauvet in Südfrankreich laufen Löwen und Nashörner über die Wände, gemalt mit Kohle und Schatten. Viel später entstand Lascaux mit seinen großen Stieren. Dazwischen liegt mehr Zeit als zwischen Lascaux und uns.

Gewohnt hat in diesen tiefen Gängen niemand. Man ging hinein, um zu malen. Beide Höhlen sind heute geschlossen, weil der Atem der Besucher den Bildern schadet. Du kannst aber genaue Nachbauten besuchen.', '{}'::jsonb),
  ('white-sands', -22000, 'Frühe Menschen', 'vor rund 22.000 Jahren', 'Fußspuren in Amerika', 'urkultur',
   'Kinder liefen hier am Ufer eines Sees.',
   'Im Nationalpark White Sands in New Mexico sind Fußspuren im Boden erhalten, viele von Kindern und Jugendlichen. In derselben Schicht lagen Samen, die 21.000 bis 23.000 Jahre alt sind.

Früher hieß es, Menschen seien erst vor rund 13.000 Jahren nach Amerika gekommen. Nach einem Streit über die Samen wurde mit anderen Verfahren nachgemessen, und das Alter blieb.', '{}'::jsonb),
  ('traumzeit', -12000, 'Erzählte Vergangenheit', 'seit Anbeginn, sagen die Völker Australiens', 'Felsbilder und Traumzeit', 'schoepfungsmythos',
   'Wie die Völker Australiens ihre Bilder verstehen und was andere darin sehen.',
   'In Australien sind Felsbilder kein altes Museum. Viele Völker erzählen, dass Ahnenwesen am Anfang durch das Land zogen und Flüsse, Berge und Gesetze schufen. Das deutsche Wort Traumzeit trifft es schlecht, denn diese Zeit ist nicht vorbei. Im Norden der Kimberley sagen die Worrorra, Wunambal und Ngarinyin, dass die Wandjina Wolken und Regen bringen und sich selbst auf den Fels gelegt haben. Die Bilder werden von dafür Berechtigten immer wieder aufgefrischt.

Die Wandjina haben große Augen und keinen Mund. Im Kanal der Weltenbibliothek und in vielen Büchern gelten sie deshalb als Beleg für Besucher aus dem All. Die Menschen, denen die Bilder gehören, sagen das nicht. Weil ihnen die Wandjina heilig sind, zeigen wir hier kein Bild davon, sondern die älteren Gwion-Figuren. Wespennester über solchen Bildern haben ein Alter von rund 12.000 Jahren ergeben.', '{}'::jsonb),
  ('eiszeitende', -9700, 'Weltall und Erde', 'um 9.700 v. Chr.', 'Das Ende der Eiszeit', 'urkultur',
   'Das Meer stieg um mehr als hundert Meter.',
   'Als die großen Gletscher schmolzen, verschwanden ganze Landschaften im Wasser. Zwischen England und Dänemark lag das Doggerland, ein Land mit Flüssen, Wäldern und Menschen. Fischer holen dort bis heute Knochen und Werkzeuge aus der Nordsee. Um 6.200 v. Chr. traf eine Flutwelle aus Norwegen das letzte Stück Land.

Vielleicht leben Erinnerungen an solche Zeiten in den vielen Geschichten von der großen Flut weiter. Nachweisen lässt sich das nicht.', '{}'::jsonb),
  ('goebekli-tepe', -9500, 'Erste Siedlungen', 'um 9.500 v. Chr.', 'Göbekli Tepe', 'urkultur',
   'Riesige Pfeiler, gebaut von Jägern und Sammlern.',
   'Auf einem Hügel im Südosten der Türkei stehen Kreise aus Steinpfeilern, bis zu fünfeinhalb Meter hoch. Füchse, Schlangen, Kraniche und Skorpione sind hineingemeißelt. Die Erbauer kannten weder Ackerbau noch Töpfe noch Metall.

Früher dachte man, erst kamen die Dörfer und dann die Tempel. Der Ausgräber Klaus Schmidt drehte das um: Vielleicht kamen Menschen für ein Fest oder einen Kult zusammen und wurden deshalb sesshaft. Inzwischen fand man dort auch Wohnhäuser. Erst ein kleiner Teil ist ausgegraben.', '{}'::jsonb),
  ('ackerbau', -9000, 'Erste Siedlungen', 'ab etwa 9.500 v. Chr.', 'Der Ackerbau', 'urkultur',
   'Aus wildem Gras wurde Brot.',
   'Im Bogen zwischen Jordan, Südosttürkei und Euphrat wuchs wildes Getreide wie Einkorn und Emmer. Menschen sammelten es lange, bevor sie es aussäten. Nach und nach wählten sie Ähren, deren Körner nicht von selbst abfallen. Das gelang unabhängig davon auch in China mit Reis und Hirse und in Mexiko mit Mais.

Das neue Leben ernährte mehr Menschen. Es brachte aber auch mehr Arbeit, einseitiges Essen und neue Krankheiten.', '{}'::jsonb),
  ('jericho', -8000, 'Erste Siedlungen', 'um 8.000 v. Chr.', 'Der Turm von Jericho', 'urkultur',
   'Neun Meter hoch und rund 10.000 Jahre alt.',
   'An einer Quelle in der Nähe des Toten Meeres bauten Menschen eine Mauer und einen Turm aus Stein. Innen führt eine Treppe mit 22 Stufen nach oben. Es ist eines der ältesten hohen Bauwerke der Welt.

War er ein Schutz gegen Feinde oder gegen Überschwemmung, oder ein Ort, um die Sonne zu beobachten? Darüber gibt es verschiedene Meinungen.', '{}'::jsonb),
  ('ain-ghazal', -7200, 'Erste Siedlungen', 'um 7.200 v. Chr.', 'Die Gesichter von Ain Ghazal', 'urkultur',
   'Große Figuren aus Gips mit Augen aus Teer.',
   'Bei Bauarbeiten in Amman kamen 1983 mehr als dreißig Figuren aus Gips zum Vorschein. Sie waren sorgfältig in Gruben gelegt worden. Ihre Augen aus schwarzem Bitumen schauen dich noch heute an.

Manche haben zwei Köpfe auf einem Körper. Ob sie Ahnen zeigen oder Götter, weiß niemand.', '{}'::jsonb),
  ('catalhoeyuek', -7100, 'Erste Siedlungen', 'um 7.100 bis 5.700 v. Chr.', 'Çatalhöyük', 'urkultur',
   'Eine Stadt ohne Straßen, in die man durch das Dach stieg.',
   'In Anatolien standen die Häuser Wand an Wand. Man lief über die Dächer und kletterte über Leitern hinein. Bis zu 8.000 Menschen lebten dort. Die Toten lagen unter dem Boden des Hauses, in dem die Familie weiterschlief.

Die Häuser waren fast alle gleich groß. Einen Palast hat man nicht gefunden. Es sieht so aus, als hätte niemand über die anderen geherrscht.', '{}'::jsonb),
  ('nabta-playa', -5000, 'Erste Siedlungen', 'um 5.000 v. Chr.', 'Nabta Playa', 'urkultur',
   'Ein Steinkreis in der Sahara, als sie noch grün war.',
   'Im Süden Ägyptens stellten Hirten an einem See einen kleinen Kreis aus Steinen auf. Zwei Paare zeigen zum Sonnenaufgang im Sommer, wenn der Regen kam. Heute ist dort Wüste. Der Kreis steht nachgebaut in Assuan im Museum.

Als die Sahara austrocknete, zogen viele an den Nil. Einige ihrer Bräuche könnten in das alte Ägypten eingegangen sein.', '{}'::jsonb),
  ('goseck', -4900, 'Erste Siedlungen', 'um 4.900 v. Chr.', 'Der Kreis von Goseck', 'urkultur',
   'Ein Sonnenkalender in Sachsen-Anhalt, 2.000 Jahre älter als Stonehenge.',
   'Aus dem Flugzeug entdeckte man in einem Feld einen Ring aus Gräben. Zwei Tore liegen so, dass am kürzesten Tag des Jahres die Sonne darin auf- und untergeht. Wer Getreide anbaut, muss wissen, wann das Jahr sich wendet.

Der Kreis ist mit Holzpfählen wieder aufgebaut. Zur Wintersonnenwende kannst du dort stehen und es selbst sehen.', '{}'::jsonb),
  ('carnac', -4500, 'Erste Siedlungen', 'ab etwa 4.600 v. Chr.', 'Die Steinreihen von Carnac', 'urkultur',
   'Rund 3.000 Steine in langen Reihen.',
   'In der Bretagne stehen Steine in Reihen von mehr als einem Kilometer Länge. Neue Messungen von 2025 sagen, dass die ersten schon um 4.600 v. Chr. aufgestellt wurden. Damit gehören sie zu den ältesten großen Steinanlagen Europas.

Die Sage erzählt von einer römischen Legion, die zu Stein wurde. Wozu sie wirklich dienten, ist offen.', '{}'::jsonb),
  ('varna', -4500, 'Erste Siedlungen', 'um 4.500 v. Chr.', 'Das erste Gold', 'urkultur',
   'In Bulgarien lag ein Toter unter anderthalb Kilo Gold.',
   '1972 stieß ein Baggerfahrer bei Varna am Schwarzen Meer auf ein Gräberfeld. Es enthielt das älteste verarbeitete Gold der Welt. Ein einziges Grab war reicher als alle anderen zusammen.

Hier sieht man vielleicht zum ersten Mal, dass ein Mensch viel mehr besaß als die anderen. Um 4.200 v. Chr. endete diese Kultur. Warum, ist nicht geklärt.', '{}'::jsonb),
  ('malta', -3600, 'Erste Siedlungen', 'ab 3.600 v. Chr.', 'Die Tempel von Malta', 'urkultur',
   'Älter als die Pyramiden und ohne Metall gebaut.',
   'Auf den kleinen Inseln Malta und Gozo stehen Tempel aus Steinblöcken, von denen einige über 20 Tonnen wiegen. In Mnajdra fällt an den Tagen der Tagundnachtgleiche das erste Sonnenlicht genau durch das Tor.

Eine alte Sage erzählt, eine Riesin habe die Steine auf dem Kopf getragen. Um 2.500 v. Chr. endet die Kultur der Tempelbauer, und der Grund ist nicht sicher bekannt.', '{}'::jsonb),
  ('sumer', -3500, 'Hochkulturen', 'ab etwa 3.500 v. Chr.', 'Sumer', 'urkultur',
   'Die ersten großen Städte zwischen Euphrat und Tigris.',
   'Uruk hatte um 3.200 v. Chr. vielleicht 40.000 Einwohner. Es gab Tempel, Werkstätten, Schreiber und Beamte. Die Sumerer teilten die Stunde in 60 Minuten, und das tun wir noch immer.

Die Standarte von Ur ist ein mit Muscheln belegter Kasten. Eine Seite zeigt den Krieg, die andere ein Fest mit Musik. Ihre Götter hießen Anunna oder Anunnaki.', '{}'::jsonb),
  ('schrift', -3300, 'Schrift und Texte', 'um 3.300 v. Chr.', 'Die Schrift', 'urkultur',
   'Am Anfang standen keine Gedichte, sondern Rechnungen.',
   'In Uruk drückte man Zeichen in feuchten Ton. Eine Schale neben einem Kopf bedeutet: eine Ration Essen. So wurde festgehalten, wer wie viel Getreide oder Bier bekam. Erst Jahrhunderte später schrieb man Geschichten auf.

In Ägypten entstanden fast gleichzeitig eigene Zeichen, in China und bei den Maya später noch einmal ganz unabhängig.', '{}'::jsonb),
  ('oetzi', -3250, 'Erste Siedlungen', 'um 3.250 v. Chr.', 'Der Mann aus dem Eis', 'urkultur',
   'Ötzi trug ein Kupferbeil und eine Reiseapotheke.',
   '1991 fanden zwei Wanderer in den Ötztaler Alpen einen Toten im Eis. Er war rund 5.300 Jahre alt. Bei sich hatte er ein Beil aus Kupfer, einen Bogen, Feuerzeug und zwei Stücke Birkenporling, einen Pilz, der als Heilmittel diente. Seine Haut trug 61 Tätowierungen, viele an schmerzenden Gelenken.

Eine Pfeilspitze steckte in seiner Schulter. Er wurde ermordet. Von wem, bleibt sein Geheimnis.', '{}'::jsonb),
  ('newgrange', -3200, 'Erste Siedlungen', 'um 3.200 v. Chr.', 'Newgrange', 'urkultur',
   'Einmal im Jahr scheint die Sonne bis in die Kammer.',
   'In Irland liegt ein Hügel mit einem 19 Meter langen Gang. Am Morgen der Wintersonnenwende fällt das Licht durch eine Öffnung über dem Tor und wandert bis in die Mitte. Nach 17 Minuten ist es wieder dunkel.

Das Dach hält seit über 5.000 Jahren dicht. Auf dem Stein vor dem Eingang sind große Spiralen eingemeißelt.', '{}'::jsonb),
  ('rad', -3150, 'Erste Siedlungen', 'um 3.200 v. Chr.', 'Das Rad', 'urkultur',
   'Das älteste erhaltene Holzrad lag in einem Moor in Slowenien.',
   'Das Rad aus den Mooren bei Laibach ist aus Esche und Eiche. Die Achse aus Holz drehte sich mit. Etwa zur gleichen Zeit tauchen Wagen auch in Mesopotamien, am Schwarzen Meer und auf einem Becher aus Polen auf.

Wer das Rad erfand, weiß niemand. Es verbreitete sich so schnell, dass man den Ort nicht mehr erkennen kann.', '{}'::jsonb),
  ('maya-zeitalter', -3114, 'Erzählte Vergangenheit', '11. August 3114 v. Chr. bis 21. Dezember 2012', 'Die Weltzeitalter der Maya', 'schoepfungsmythos',
   'Warum 2012 nicht die Welt unterging.',
   'Auf der Stele C in Quiriguá steht, dass an einem bestimmten Tag drei Steine gesetzt wurden und das jetzige Zeitalter begann. Umgerechnet ist das der 11. August 3114 v. Chr. Vor dieser Welt soll es andere gegeben haben. Das Buch Popol Vuh erzählt, wie Menschen aus Lehm und aus Holz misslangen, bevor die Menschen aus Mais gelangen.

Ein solches Zeitalter dauert 13 Baktun, das sind rund 5.125 Jahre. Es lief am 21. Dezember 2012 ab. Von einem Weltuntergang steht in den alten Inschriften nichts. In Palenque wird sogar ein Fest im Jahr 4772 angekündigt. Zeit war für die Maya ein Kreis, der neu beginnt.', '{}'::jsonb),
  ('aegypten', -3100, 'Hochkulturen', 'um 3.100 v. Chr.', 'Das alte Ägypten', 'urkultur',
   'Ein König vereint das Land am Nil.',
   'Die Palette des Narmer zeigt einen König mit der weißen Krone des Südens und auf der anderen Seite mit der roten Krone des Nordens. Sie gilt als Bild der Vereinigung des Landes. Danach hielt das Reich fast 3.000 Jahre.

Über den Anfang der Welt erzählten die Priester je nach Stadt verschieden: In Heliopolis stieg Atum aus dem Urwasser, in Memphis schuf Ptah die Welt durch Gedanken und Wort.', '{}'::jsonb),
  ('indus', -2600, 'Hochkulturen', 'um 2.600 bis 1.900 v. Chr.', 'Die Indus-Kultur', 'urkultur',
   'Saubere Städte, deren Schrift niemand lesen kann.',
   'In Mohenjo-Daro im heutigen Pakistan verliefen die Straßen gerade. Fast jedes Haus hatte ein Bad und einen Anschluss an die Kanäle. Große Paläste oder Königsgräber fehlen.

Tausende kleine Siegel tragen kurze Zeichenreihen. Entziffert sind sie nicht. Auf einem sitzt eine Gestalt mit gekreuzten Beinen, in der manche einen frühen Yogi oder den Gott Shiva sehen. Sicher ist das nicht.', '{}'::jsonb),
  ('caral', -2600, 'Hochkulturen', 'um 2.600 v. Chr.', 'Caral', 'urkultur',
   'Pyramiden in Peru, zur gleichen Zeit wie in Ägypten.',
   'Im trockenen Tal von Supe standen sechs große Stufenpyramiden und runde Plätze. Die Menschen dort kannten keine Töpfe und kein Metall. Sie bauten Baumwolle an und tauschten sie gegen Fisch von der Küste.

Waffen oder Mauern fand man kaum, dafür 32 Flöten aus Knochen von Pelikan und Kondor.', '{}'::jsonb),
  ('pyramiden', -2560, 'Hochkulturen', 'um 2.560 v. Chr.', 'Die große Pyramide', 'urkultur',
   'Rund 2,3 Millionen Steine, gebaut in etwa 27 Jahren.',
   'Die Pyramide des Cheops war fast 4.000 Jahre lang das höchste Bauwerk der Welt. 2013 fand man am Roten Meer das Tagebuch eines Mannes namens Merer. Er beschreibt, wie seine Mannschaft Kalksteine mit dem Schiff nach Gizeh brachte. Es sind die ältesten beschriebenen Papyri, die man kennt.

Neben den Pyramiden liegt die Siedlung der Arbeiter mit Bäckereien und Gräbern. Wie genau die Blöcke nach oben kamen, ist noch nicht in allen Schritten geklärt.', '{}'::jsonb),
  ('stonehenge', -2500, 'Erste Siedlungen', 'um 3.000 bis 2.000 v. Chr.', 'Stonehenge', 'urkultur',
   'Der Altarstein kam aus Schottland, über 700 Kilometer weit.',
   'Zuerst gab es nur einen Graben und einen Wall. Um 2.500 v. Chr. wurden die großen Blöcke aufgestellt. Die kleineren blauen Steine kommen aus Wales. 2024 fand man heraus, dass der Altarstein aus dem Norden Schottlands stammt.

Die Achse zeigt zum Sonnenaufgang im Sommer und zum Sonnenuntergang im Winter. Druiden haben Stonehenge nicht gebaut, sie lebten mehr als tausend Jahre später.', '{}'::jsonb),
  ('pyramidentexte', -2350, 'Schrift und Texte', 'um 2.350 v. Chr.', 'Die Pyramidentexte', 'urkultur',
   'Die ältesten religiösen Texte, die man kennt.',
   'In der Kammer des Königs Unas in Sakkara sind die Wände über und über mit Zeichen bedeckt. Es sind Sprüche, die dem König helfen sollten, zum Himmel aufzusteigen und bei den Sternen weiterzuleben.

Aus ihnen entstand über viele Jahrhunderte das, was wir heute Totenbuch nennen. Später durften auch gewöhnliche Menschen solche Sprüche mit ins Grab nehmen.', '{}'::jsonb),
  ('enheduanna', -2300, 'Schrift und Texte', 'um 2.300 v. Chr.', 'Enheduanna', 'urkultur',
   'Der erste Mensch, der seinen Namen unter ein Gedicht setzte, war eine Frau.',
   'Enheduanna war die Tochter des Königs Sargon und Hohepriesterin des Mondgottes in Ur. Ihr werden Lieder an die Göttin Inanna zugeschrieben. In einem erzählt sie, wie sie aus dem Tempel vertrieben wurde und wieder zurückkehrte.

Die Scheibe aus Alabaster zeigt sie mit ihrem Namen auf der Rückseite. Die Abschriften der Lieder sind jünger, deshalb wird darüber gestritten, wie viel davon sie selbst schrieb.', '{}'::jsonb),
  ('sintflut', -2000, 'Erzählte Vergangenheit', 'erzählt seit etwa 4.000 Jahren', 'Die große Flut', 'schoepfungsmythos',
   'Fast dieselbe Geschichte, erzählt von vielen Völkern.',
   'Mesopotamien: Der Gott Ea warnt Utnapischtim. Er baut ein Schiff, nimmt Tiere mit und schickt am Ende eine Taube, eine Schwalbe und einen Raben aus. 1872 las George Smith das im British Museum als Erster wieder. Er soll vor Aufregung durch den Raum gelaufen sein und angefangen haben, sich auszuziehen.

Bibel: Noah baut die Arche, weil die Menschen böse geworden sind. Er schickt einen Raben und eine Taube. Am Ende steht der Regenbogen.

Indien: Ein kleiner Fisch bittet Manu um Schutz. Er wächst, warnt ihn vor der Flut und zieht sein Schiff zu einem Berg.

Griechenland: Deukalion und Pyrrha überleben in einem Kasten. Aus Steinen, die sie hinter sich werfen, werden neue Menschen.

Mittelamerika: Im Popol Vuh vernichtet eine Flut die Menschen aus Holz, weil sie kein Herz hatten.

Die babylonische und die biblische Geschichte sind eng verwandt. Bei den anderen ist das nicht so. Überschwemmungen hat fast jedes Volk erlebt, das am Wasser wohnte. In Schuruppak und Ur fand man dicke Schichten aus Schlamm, aber sie stammen nicht alle aus derselben Zeit. Spuren einer Flut, die die ganze Erde bedeckte, hat man nicht gefunden.', '{}'::jsonb),
  ('minoer', -1900, 'Hochkulturen', 'ab etwa 1.900 v. Chr.', 'Die Minoer auf Kreta', 'urkultur',
   'Paläste ohne Mauern und ein Sprung über den Stier.',
   'In Knossos standen Paläste mit bunten Wänden, Bädern und Vorratsräumen. Auf einem Bild springt jemand über einen Stier. Wahrscheinlich war das ein gefährliches Fest. Aus solchen Bildern könnte die Sage vom Minotaurus im Labyrinth entstanden sein.

Ihre Schrift Linear A ist nicht entziffert. Auch der Diskos von Phaistos mit seinen eingestempelten Zeichen hat sein Geheimnis behalten.', '{}'::jsonb),
  ('nebra', -1800, 'Hochkulturen', 'um 1.800 v. Chr.', 'Die Himmelsscheibe von Nebra', 'urkultur',
   'Das älteste bekannte Bild des Himmels mit echten Sternen.',
   'Bei Nebra in Sachsen-Anhalt gruben Raubgräber 1999 eine Scheibe aus Bronze mit Gold aus. Sie zeigt Mond, Sonne oder Vollmond und sieben Punkte, die das Siebengestirn darstellen. Zwei Bögen am Rand zeigen, wo die Sonne über das Jahr auf- und untergeht.

Man konnte damit wohl erkennen, wann ein Schaltmonat nötig war. Um 1.600 v. Chr. wurde sie mit Schwertern vergraben.', '{}'::jsonb),
  ('alphabet', -1800, 'Schrift und Texte', 'um 1.800 v. Chr.', 'Das Alphabet', 'urkultur',
   'Arbeiter in einem Bergwerk erfanden unsere Buchstaben.',
   'Auf dem Sinai gruben Ägypter nach Türkis. Mit ihnen arbeiteten Menschen aus Kanaan. Sie kannten die Bilder der Ägypter, machten sich aber etwas Einfacheres daraus: ein Zeichen für jeden Laut. Der Kopf eines Stiers stand für A, ein Haus für B.

Dreh unser A auf den Kopf, dann siehst du den Stier noch. Fast alle Alphabete der Welt gehen auf diese Zeichen zurück.', '{}'::jsonb),
  ('anunnaki', -1800, 'Erzählte Vergangenheit', 'aufgeschrieben um 1.800 v. Chr.', 'Könige vom Himmel', 'schoepfungsmythos',
   'Eine Liste mit Herrschern, die Zehntausende Jahre regierten.',
   'Auf einem Tonprisma aus der Gegend von Larsa steht eine Liste aller Könige. Sie beginnt so: Nachdem das Königtum vom Himmel herabgekommen war, war es in Eridu. Der erste König soll 28.800 Jahre geherrscht haben. Dann kommt die Flut, und danach werden die Zahlen langsam menschlich.

Der Schriftsteller Zecharia Sitchin las daraus Besucher von einem Planeten Nibiru. Keilschriftforscher verstehen die Liste als Werk der Politik: Sie sollte zeigen, dass immer nur eine Stadt zu Recht herrscht. Was es mit den Anunnaki auf sich hat, steht ausführlich in der Akte.', '{}'::jsonb),
  ('hammurabi', -1750, 'Schrift und Texte', 'um 1.750 v. Chr.', 'Das Gesetz des Hammurabi', 'urkultur',
   'Auge um Auge stand schon auf diesem Stein.',
   'Auf einer Säule aus schwarzem Stein stehen rund 280 Rechtssätze. Oben steht der König von Babylon vor dem Sonnengott Schamasch. Wer einem freien Mann ein Auge ausschlägt, verliert sein eigenes. Bei einem Sklaven genügte Geld. Vor dem Gesetz waren also nicht alle gleich.

Es gibt noch ältere Sammlungen, zum Beispiel die des Königs Ur-Nammu aus Ur.', '{}'::jsonb),
  ('orakelknochen', -1250, 'Schrift und Texte', 'um 1.250 v. Chr.', 'Die Orakelknochen', 'urkultur',
   'Chinas älteste Schrift sind Fragen an die Ahnen.',
   'Am Hof der Könige von Shang ritzte man Fragen in Knochen und Schildkrötenpanzer: Wird es regnen? Wird die Geburt gut gehen? Dann hielt man ein heißes Metall daran und las die Antwort aus den Rissen.

1899 wurden solche Knochen in Apotheken als Drachenknochen verkauft, bis jemand die Zeichen darauf bemerkte. Viele davon kann man noch heute lesen, weil die chinesische Schrift aus ihnen gewachsen ist.', '{}'::jsonb),
  ('olmeken', -1200, 'Hochkulturen', 'um 1.400 bis 400 v. Chr.', 'Die Olmeken', 'urkultur',
   'Köpfe aus Stein, groß wie ein Auto.',
   'An der Golfküste Mexikos stehen 17 Köpfe aus Basalt, bis zu drei Meter hoch. Jeder hat ein eigenes Gesicht. Vermutlich sind es Herrscher. Den Stein holte man aus bis zu 80 Kilometern Entfernung, ohne Rad und ohne Zugtiere.

Viele Dinge, die man später bei Maya und Azteken findet, tauchen hier früh auf, zum Beispiel das Ballspiel und der Jaguar als heiliges Tier.', '{}'::jsonb),
  ('rigveda', -1200, 'Schrift und Texte', 'um 1.500 bis 1.000 v. Chr.', 'Der Rigveda', 'urkultur',
   'Über tausend Lieder, jahrhundertelang nur im Gedächtnis bewahrt.',
   'Die Lieder wurden von Lehrer zu Schüler weitergegeben, Silbe für Silbe, mit eigenen Merkhilfen gegen Fehler. Erst sehr viel später schrieb man sie auf. In einem davon wird gefragt, woher die Welt kommt, und am Ende heißt es, vielleicht wisse es nicht einmal der, der von oben zuschaut.

Die UNESCO zählt die alten Handschriften zum Gedächtnis der Menschheit.', '{}'::jsonb),
  ('enuma-elish', -1100, 'Schrift und Texte', 'um 1.100 v. Chr.', 'Enuma Elisch', 'schoepfungsmythos',
   'In Babylon entstand die Welt aus einem Kampf.',
   'Als oben der Himmel noch keinen Namen hatte, gab es nur das süße Wasser Apsu und das salzige Wasser Tiamat. So beginnt das Lied. Der Gott Marduk besiegt Tiamat und macht aus ihrem Körper Himmel und Erde. Aus dem Blut eines anderen Gottes entsteht der Mensch.

Beim Neujahrsfest in Babylon wurde es vorgetragen. Damit war auch gesagt, warum gerade Marduk und seine Stadt über allen stehen. Das Bild zeigt ein Relief aus Nimrud, das oft dazugestellt wird.', '{}'::jsonb),
  ('himmelskarte', -650, 'Schrift und Texte', 'um 650 v. Chr.', 'Die Himmelskarte aus Ninive', 'urkultur',
   'Eine runde Tontafel mit Sternbildern und Linien.',
   'Im British Museum liegt eine runde Tafel mit der Nummer K 8538. Sie ist in acht Felder geteilt, in denen Sternbilder mit Linien und Namen stehen. Gefunden wurde sie in der Bibliothek des Königs Assurbanipal in Ninive. Das Museum datiert sie in die Zeit um 650 v. Chr.

Im Kanal der Weltenbibliothek heißt sie 5.500 Jahre alte Sternenkarte. Das geht auf zwei Raketeningenieure zurück. Sie rechneten 2008 vor, die Tafel sei die Abschrift einer Beobachtung vom 29. Juni 3.123 v. Chr. und zeige den Einschlag eines Brockens bei Köfels in Tirol. Der Bergsturz von Köfels ist nach den Messungen aber mehrere tausend Jahre älter, und Fachleute für Keilschrift lesen auf der Tafel Sternbilder für Rituale und keinen Einschlag.', '{}'::jsonb),
  ('genesis', -550, 'Schrift und Texte', 'um 600 bis 400 v. Chr.', 'Die Schöpfung in der Bibel', 'schoepfungsmythos',
   'Sieben Tage und ein Mensch, der nach dem Bild Gottes gemacht ist.',
   'Das erste Buch der Bibel erzählt gleich zwei Geschichten vom Anfang. In der ersten spricht Gott, und es wird. In der zweiten formt er den Menschen aus Erde. Viele Forscher nehmen an, dass die erste Fassung in der Zeit der Gefangenschaft in Babylon entstand.

Manches erinnert an das Enuma Elisch, aber hier gibt es keinen Kampf. Sonne und Mond sind keine Götter, sondern Lampen. Das Bild zeigt ein Stück der Schriftrollen vom Toten Meer, die zu den ältesten erhaltenen Bibeltexten gehören.', '{}'::jsonb),
  ('maya', 250, 'Hochkulturen', 'um 250 bis 900 n. Chr.', 'Die Städte der Maya', 'urkultur',
   'Pyramiden, Sternwarten und ein Zeichen für die Null.',
   'In Tikal ragen Tempel über das Blätterdach des Regenwaldes. Mit Laser aus dem Flugzeug hat man in Guatemala Zehntausende Gebäude entdeckt, die unter Bäumen verborgen liegen. Die Maya hatten eine echte Schrift, rechneten mit der Null und kannten den Lauf der Venus auf den Tag genau.

Im 9. Jahrhundert wurden viele Städte im Süden verlassen. Lange Dürren und Kriege trugen dazu bei. Die Maya selbst sind nicht verschwunden, heute sprechen rund sechs Millionen Menschen eine ihrer Sprachen.', '{}'::jsonb),
  ('osterinsel', 1250, 'Hochkulturen', 'um 1250 bis 1500 n. Chr.', 'Die Osterinsel', 'urkultur',
   'Fast tausend Figuren auf einer einsamen Insel.',
   'Die Menschen von Rapa Nui meißelten aus Vulkangestein ihre Ahnen. Mit dem Rücken zum Meer schauen die Moai auf das Dorf und beschützen es. Die Überlieferung sagt, sie seien gelaufen. Ein Versuch zeigte, dass man sie mit Seilen aufrecht schaukelnd vorwärtsbewegen kann.

Lange hieß es, die Bewohner hätten sich durch Raubbau selbst zugrunde gerichtet. Neue Untersuchungen des Erbguts finden keinen solchen Zusammenbruch. Der kam erst im 19. Jahrhundert, als Sklavenhändler und Krankheiten die Insel trafen.', '{}'::jsonb),
  ('ursprung-sprache', 9001, 'Offene Fragen', 'unbekannt', 'Woher kommt die Sprache?', 'offene_frage',
   'Wörter hinterlassen keine Knochen.',
   'Niemand weiß, wann Menschen zu sprechen begannen. Manche denken, es ging langsam über Hunderttausende Jahre, vielleicht über Gesten oder Gesang. Andere vermuten einen Sprung. Neandertaler hatten ein Zungenbein wie wir und dieselbe Form des Gens FOXP2, das beim Sprechen mitwirkt.

Auch heute gibt es noch Überraschungen. In Nicaragua erfanden gehörlose Kinder in den 1980er Jahren eine eigene Gebärdensprache mit fester Grammatik, ohne dass es ihnen jemand beibrachte.', '{}'::jsonb),
  ('ursprung-bewusstsein', 9002, 'Offene Fragen', 'unbekannt', 'Woher kommt das Bewusstsein?', 'offene_frage',
   'Warum fühlt es sich überhaupt nach etwas an, du zu sein?',
   'Man kann heute sehen, welche Teile des Gehirns arbeiten, wenn du Rot siehst. Warum es sich dabei auf eine bestimmte Weise anfühlt, erklärt das nicht. Der Philosoph David Chalmers nannte das 1995 das schwierige Problem.

Es gibt sehr verschiedene Antworten. Für viele Forscher bringt das Gehirn das Erleben hervor. Andere halten Bewusstsein für etwas Grundlegendes wie Raum und Zeit. Viele alte Lehren sagen, dass am Anfang nicht der Stoff war, sondern der Geist. Entscheiden lässt sich das bisher nicht.', '{}'::jsonb)
ON CONFLICT (slug) DO UPDATE SET
  sort_order = EXCLUDED.sort_order,
  era = EXCLUDED.era,
  year_label = EXCLUDED.year_label,
  title = EXCLUDED.title,
  category = EXCLUDED.category,
  summary = EXCLUDED.summary,
  details = EXCLUDED.details,
  cross_world_refs = EXCLUDED.cross_world_refs,
  updated_at = NOW();
