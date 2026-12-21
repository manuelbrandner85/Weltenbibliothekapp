// What the Wikipedia article about a haunted place says, in our own words.
//
// Key: article of the HauntedPin.

const hauntedTexts = <String, String>{
  'en:Nittedal Station':
      'Ein Bahnhof an der Gjøvik-Linie in Rotnes, eröffnet im Jahr 1900. Hier soll es spuken. Eine norwegische Fernsehreihe über Übersinnliches hat darüber berichtet.',
  'en:Changi Hospital':
      'Ein verlassenes Krankenhaus im Stadtteil Changi. Es schloss im Dezember 1997. Um das leere Haus ranken sich viele Spukgeschichten.',
  'UFO-Häuser von Sanzhi':
      'Ein geplantes Feriendorf aus Häusern, die wie gelandete Scheiben aussahen. Es wurde nie fertig. Erzählt wird, beim Bau und beim Abriss seien Arbeiter gestorben, deshalb ließ man die Siedlung lange stehen.',
  'en:Bachorza Manor':
      'Ein Gutshaus im Dorf Bachorza, zuerst im späten 17. Jahrhundert gebaut. Eine Sage nennt es ein Spukhaus.',
  'Schloss Dragsholm':
      'Ein Schloss auf Seeland, früher Sitz der Bischöfe von Roskilde und später im Besitz der dänischen Könige. Es gilt als eines der bekanntesten Spukschlösser des Landes.',
  'Burg Ogrodzieniec':
      'Die Ruine einer Burg aus dem 14. Jahrhundert, gebaut zwischen hellen Kalkfelsen. Auch sie steht auf der Liste der Orte, an denen es spuken soll.',
  'en:Omenainen':
      'Eine unbewohnte Insel im Schärenmeer. In alten Erzählungen gilt sie als verflucht. Darüber schrieb Maila Heikkilä 1986 ein Jugendbuch.',
  'Sprengisandur':
      'Ein karges Hochland zwischen zwei Gletschern. Früher glaubte man, hier trieben Trolle, böse Geister und Geächtete ihr Unwesen.',
  'Burg Zvíkov':
      'Eine Burg über dem Zusammenfluss von Moldau und Otava, auf Deutsch Klingenberg. Sie steht auf der Liste der Spukorte.',
  'Bermudadreieck':
      'Ein Seegebiet im westlichen Atlantik, in dem Schiffe und Flugzeuge rätselhaft verschwunden sein sollen. Erzählt wird auch von Schiffen, die ohne Mannschaft treibend gefunden wurden.',
  'en:Lopinot':
      'Ein Dorf in den Hügeln von Trinidad. Hier soll eine Soucouyant umgehen, eine Frau, die nachts als Feuerkugel fliegt. Auch der Geist des Gründers Loppinot wird gesehen.',
  'Rose Hall Great House':
      'Ein großes Herrenhaus bei Montego Bay, gebaut 1770. Der Sage nach spukt hier Annie Palmer, die weiße Hexe von Rose Hall.',
  'en:Cinco Saltos':
      'Eine Stadt in der Provinz Río Negro. In der Gegend um den Pellegrini-See wird von Lichtern am Himmel und anderen seltsamen Ereignissen berichtet.',
  'en:Firmat':
      'Eine Stadt in der Provinz Santa Fe. Auf einem Spielplatz bewegte sich eine Schaukel ohne Kind. Eltern und Kinder dachten an einen Geist, später prüfte ein Fernsehteam den Platz.',
  'en:Adelaide Arcade':
      'Eine alte Einkaufspassage im Zentrum von Adelaide. Man sagt ihr mehrere Geister nach. 2013 untersuchte ein Fernsehteam das Haus.',
  'en:Grand Hotel, Childers':
      'Ein Hotel aus der Zeit um 1900 in der Kleinstadt Childers. Es steht unter Denkmalschutz und auf der Liste der Spukorte.',
  'en:North Kapunda Hotel':
      'Ein Gasthaus in der alten Bergbaustadt Kapunda. Viele halten es für ein Spukhaus. 2014 kam eine Fernsehsendung zu Besuch.',
  'Nahanni-Nationalpark':
      'Ein großes Schutzgebiet in den Nordwest-Territorien mit tiefen Schluchten. Um das Tal ranken sich Erzählungen von verschwundenen Goldsuchern.',
  'en:Chaonei No. 81':
      'Ein altes Haus im Zentrum von Peking, bekannt als berühmtestes Spukhaus der Stadt. Erzählt wird vom Geist einer Frau, die sich das Leben nahm, und von Menschen, die verschwanden.',
  'en:Wukang Mansion':
      'Ein Wohnhaus aus der Kolonialzeit in Shanghai, früher Normandie-Apartments genannt. Das denkmalgeschützte Haus hat unter Einheimischen einen unheimlichen Ruf.',
  'Schloss Châteaubriant':
      'Eine Burg aus dem 11. Jahrhundert, die später zum Schloss umgebaut wurde. Einmal im Jahr soll um Mitternacht ein Zug von Geistern durch die Räume gehen.',
  'en:Château de Trécesson':
      'Ein mittelalterliches Wasserschloss am Rand des Waldes von Paimpont in der Bretagne. Am bekanntesten ist die Sage von den weißen Damen.',
  'Spuk von Rosenheim':
      'Im Herbst 1967 spielten in einer Anwaltskanzlei Telefone und Lampen verrückt. Forscher nannten es Spuk, andere vermuteten Tricks. Mehr dazu steht unter „Berühmte Fälle“.',
  'en:Davelis Cave':
      'Eine Höhle im Berg Penteli bei Athen, benannt nach einem Räuber. Sie steht auf der Liste der Orte, an denen es spuken soll.',
  'Rotes Haus (Thessaloniki)':
      'Ein rotes Backsteinhaus mitten in Thessaloniki. Als es leer stand, kamen Gerüchte über Selbstmorde und Geister auf. 2009 war es in sehr schlechtem Zustand.',
  'en:Baytakhol':
      'Ein Straßenstück in Goa zwischen Dhavali und Borim. Einheimische erzählen vom Geist einer jungen Frau, der hier nachts erscheinen soll.',
  'en:Begunkodor railway station':
      'Ein kleiner Bahnhof in Westbengalen. 1967 berichtete ein Eisenbahner von einem Geist. Danach mieden die Reisenden den Bahnhof, und er blieb jahrzehntelang ohne Halt.',
  'en:Bhangarh':
      'Eine Ruinenstadt in Rajasthan. Zwischen Sonnenuntergang und Sonnenaufgang ist das Betreten verboten. Einheimische sagen, dann kämen die Geister.',
  'en:D\'Mello House':
      'Ein verlassenes Haus aus portugiesischer Zeit in Goa. Erzählt wird von zwei Menschen, die im Streit um das Haus starben und geblieben sein sollen.',
  'en:Igorchem Bandh':
      'Ein Weg im Dorf Raia in Goa. Das Besondere: Hier soll es mittags spuken. Menschen berichten von Schritten und schwerem Atem zwischen den Bäumen.',
  'en:Jakni Bandh bridge':
      'Eine kleine Brücke zwischen Dramapur und Navelim in Goa. Nach einem Unglück erzählte man, abends seien dort Schreie und Klagen zu hören.',
  'Jamali-Kamali-Moschee':
      'Eine Moschee in Delhi aus der Zeit der letzten Lodi-Sultane und der ersten Mogulkaiser. Sie steht auf der Liste der Orte, an denen es spuken soll.',
  'en:Kuldhara':
      'Ein verlassenes Dorf in der Wüste von Rajasthan. Der Sage nach verfluchten die Bewohner den Ort, als sie fortzogen. Niemand sollte dort je wieder wohnen können.',
  'en:Morgan House, Kalimpong':
      'Eine Villa in den Bergen von Westbengalen, in den 1930er Jahren für einen Jutehändler gebaut. Heute ist sie ein Gästehaus, von dem Spukgeschichten erzählt werden.',
  'Shaniwarwada':
      'Eine Festung in Pune, einst Sitz der Peshwa. 1828 zerstörte ein Feuer große Teile. Nachts soll man den Ruf eines ermordeten jungen Herrschers hören.',
  'en:Sina Hotel':
      'Ein nie vollendetes Hotel an der Küste von Goa, im Volksmund Geisterhotel. Man erzählt, einer der Besitzer sei gestorben und gehe noch im Haus um.',
  'en:Three Kings Chapel':
      'Eine Kapelle auf einem Hügel in Goa. Die Sage erzählt von drei Königen, die hier starben und deren Geister den Ort nicht verlassen haben.',
  'Benteng Pendem':
      'Ein unterirdisches Fort der Niederländer auf Java, gebaut von 1861 bis 1879. Seit 1987 ist es für Besucher offen. Um die dunklen Gänge ranken sich Geistergeschichten.',
  'en:Jeruk Purut Cemetery':
      'Ein Friedhof in Jakarta. Hier soll ein Pastor ohne Kopf umgehen. Er trägt den Kopf in der Hand, und ein großer schwarzer Hund folgt ihm.',
  'en:Lawang Sewu':
      'Ein früheres Bürohaus der Kolonialbahn in Semarang, der Name heißt „tausend Türen“. Als es leer stand, wuchsen die Gerüchte, bis es als bekanntestes Spukhaus Javas galt.',
  'en:Toko Merah':
      'Ein rotes Haus aus dem Jahr 1730 in der Altstadt von Jakarta, eines der ältesten der Stadt. Auch hier erzählt man von Geistern.',
  'Charleville Castle':
      'Eine neugotische Burg bei Tullamore. Der bekannteste Geist soll ein kleines Mädchen sein, das im Treppenhaus verunglückte.',
  'en:Duckett\'s Grove':
      'Die Ruine eines großen Landsitzes im County Carlow. Hier soll eine Banshee klagen. 2011 suchte ein Fernsehteam vier Stunden lang live nach ihr.',
  'en:Kilgobbin Castle (Dublin)':
      'Ein Wohnturm aus dem 15. Jahrhundert in Dublin. Man erzählte von einem Mann in Rüstung und einer Frau mit Wassereimer, in deren Schürze Münzen klimpern.',
  'Kilmainham Gaol':
      'Ein früheres Gefängnis in Dublin, heute Museum. Hier wurden die Anführer des Osteraufstands von 1916 hingerichtet. Besucher und Wärter berichten von Schritten und Schatten.',
  'Leap Castle':
      'Eine Burg im County Offaly mit einer blutigen Geschichte. Die Hausherrin schrieb um 1900 selbst Geistergeschichten darüber und machte die Burg damit berühmt.',
  'Loftus Hall':
      'Ein Herrenhaus auf der Hook-Halbinsel. Der Sage nach saß hier einst der Teufel mit am Kartentisch. Seither soll der Geist von Lady Anne durch das Haus gehen.',
  'en:Montpelier Hill':
      'Ein Hügel bei Dublin mit der Ruine eines Jagdhauses, bekannt als Hellfire Club. Viele Sagen erzählen von dunklen Treffen und einer schwarzen Katze.',
  'Portlick Castle':
      'Ein Landhaus am Lough Ree, das aus einem alten Wohnturm entstand. Eine „Blaue Dame“ soll hier und in einigen anderen irischen Häusern umgehen.',
  'en:Red House (Youghal)':
      'Ein Wohnhaus aus dem 18. Jahrhundert in der Hafenstadt Youghal. Es steht auf der Liste der irischen Spukhäuser.',
  'en:St. Kevin\'s Church, Camden Row, Dublin':
      'Die Reste einer alten Kirche in Dublin. Drei Jahrhunderte lang kamen Pilger zum Grab eines Erzbischofs, um das sich viele Legenden bildeten.',
  'Shelbourne Hotel':
      'Ein berühmtes Hotel am Park St. Stephen’s Green in Dublin. Gäste erzählen vom Geist eines kleinen Mädchens.',
  'en:Wicklow Gaol':
      'Ein altes Gefängnis, seit 1998 Museum. Es wirbt selbst damit, eines der Gebäude mit den meisten Spukberichten der Welt zu sein.',
  'Canneto (Caronia)':
      'Ein Dorf mit etwa 150 Bewohnern. Ab 2004 fingen dort Geräte und Leitungen immer wieder Feuer. 2015 nahm die Polizei einen Verdächtigen wegen Brandstiftung fest.',
  'Kapuzinergruft (Palermo)':
      'Unter einem Kloster in Palermo ruhen tausende Tote, viele als Mumien. Sie sollten an die eigene Vergänglichkeit erinnern. Manche Besucher sagen, die Augen der Toten würden sich bewegen.',
  'Poveglia':
      'Eine kleine Insel in der Lagune von Venedig, früher Station für Kranke in Quarantäne. Sie gilt als Geisterinsel. Mehr steht unter „Spukorte“.',
  'Aokigahara':
      'Ein dichter Wald am Fuß des Fuji, auch Baummeer genannt. In Erzählungen gilt er als verflucht. Hier starben viele Menschen durch Suizid. Wenn es dir selbst schlecht geht, ruf die 116 123 an.',
  'Burg Himeji':
      'Eine der schönsten Burgen Japans mit 83 Gebäuden. In einem Brunnen soll die Dienerin Okiku umgehen und jede Nacht Teller zählen.',
  'Kinarut Mansion':
      'Die Ruine eines Herrenhauses in Sabah, gebaut im Stil griechischer Tempel. Menschen erzählen von einer schnellen Gestalt und der Stimme einer Pontianak.',
  'en:Pudu Prison':
      'Ein Gefängnis aus der britischen Zeit in Kuala Lumpur, gebaut von 1891 bis 1895. Auch dieser Ort steht auf der Liste der Spukorte.',
  'Fort Manoel':
      'Eine Festung des Johanniterordens auf einer Insel bei Valletta. Ein schwarzer Ritter in voller Rüstung soll hier umgehen.',
  'Großmeisterpalast (Valletta)':
      'Der größte Palast in Valletta, gebaut im 16. Jahrhundert, lange Sitz der Herrscher Maltas. Hier sollen Geister in Gestalt von Katzen und Hunden erscheinen.',
  'en:RoseVille':
      'Eine Jugendstilvilla in Attard. Bevor man sie zum Pflegeheim umbaute, galt sie als verflucht.',
  'Isla de las Muñecas':
      'An den Bäumen dieser Insel hängen hunderte kaputte Puppen. Der Bewohner Julián Santana sammelte sie, um den Geist eines ertrunkenen Mädchens zu beruhigen.',
  'en:Panteón de Belén':
      'Ein Friedhof in Guadalajara, eröffnet 1848. Nachts gibt es Führungen mit Sagen, vor allem rund um Allerheiligen.',
  'en:Inverlochy House':
      'Ein Holzhaus in Wellington, in dem heute eine Kunstschule ist. Auch hier soll es spuken.',
  'en:Kingseat Hospital (New Zealand)':
      'Eine frühere Psychiatrie mit mehr als hundert Berichten über Erscheinungen. Seit 2005 ist dort ein Gruselpark.',
  'en:Napier Prison':
      'Das älteste Gefängnis Neuseelands, gebaut 1862. Besucher berichten von Schritten und Türen, die sich von selbst bewegen.',
  'en:Office of the Waikato District Hospital and Charitable Aid Board (Former)':
      'Ein altes Verwaltungshaus in der Innenstadt von Hamilton. Eine Zeitung nannte es 2011 unter den Orten der Stadt, an denen es spuken soll.',
  'en:St. James Theatre, Wellington':
      'Ein Theater in Wellington. Der bekannteste Geist soll Yuri sein, ein russischer Künstler, der hier abgestürzt sei.',
  'en:Seacliff Lunatic Asylum':
      'Eine frühere Psychiatrie und einst das größte Gebäude des Landes. Menschen, die dort lebten, sollen noch immer umgehen.',
  'en:Waitomo Caves Hotel':
      'Ein Hotel von 1908 bei den berühmten Glühwürmchenhöhlen. Personal und Gäste erzählen von einem Geist, der ihnen Streiche spielt.',
  'Whatipu':
      'Ein einsamer Strand westlich von Auckland mit starker Strömung und ohne Rettungsschwimmer. Auch er steht auf der Liste der Spukorte.',
  'en:Koh-i-Chiltan':
      'Ein Berggipfel bei Quetta. Die Sage der Belutschen erzählt von vierzig Kindern, deren Geister hier leben.',
  'en:Qasr-e-Fatima':
      'Ein Palast von 1927 am Meer in Karatschi, heute Museum. Wächter erzählten von Dingen, die nachts ihren Platz wechseln.',
  'en:Capitol Medical Center':
      'Ein Krankenhaus in Quezon City. Erzählt wird von einem Aufzug, in dem es spuken soll.',
  'en:Daang Hari':
      'Eine Verbindungsstraße südlich von Manila. Als die Gegend noch dunkel und leer war, geschahen hier Verbrechen. Seitdem erzählt man von Geistern der Opfer.',
  'Fuerte de Santiago':
      'Eine Festung im alten Manila, gebaut für die spanischen Eroberer. Im Zweiten Weltkrieg starben hier viele Gefangene.',
  'en:Laperal White House':
      'Ein weißes Haus in Baguio. Im Zweiten Weltkrieg nutzten es japanische Soldaten. Was dort geschah, soll bis heute nachwirken.',
  'Malacañan-Palast':
      'Der Amtssitz des Präsidenten am Pasig-Fluss. Auch der Palast steht auf der Liste der Orte, an denen es spuken soll.',
  'en:Manila Central Post Office':
      'Das große Postamt von Manila. 2021 untersuchte eine Fernsehsendung zu Halloween das Haus.',
  'en:Manila City Hall':
      'Das Rathaus im historischen Zentrum von Manila. Es steht auf der Liste der Orte, an denen es spuken soll.',
  'en:Manila Film Center':
      'Ein Filmpalast in Pasay. 1981 stürzte beim Bau ein Gerüst ein, Arbeiter starben. Seitdem erzählt man von ihren Geistern.',
  'en:Teachers Camp':
      'Ein Schulungszentrum für Lehrer in Baguio, mehr als hundert Jahre alt. Viele Gäste erzählen von unheimlichen Nächten.',
  'Päpstliche und Königliche Universität des heiligen Thomas von Aquin in Manila':
      'Eine katholische Universität, gegründet im Jahr 1611. Studierende geben Spukgeschichten über die alten Gebäude weiter.',
  'Burg Hunedoara':
      'Eine mächtige Burg in Siebenbürgen, gebaut auf einem Kalkfelsen. Sie gehört zu den bekanntesten Burgen Rumäniens und steht auf der Liste der Spukorte.',
  'Hoia-Baciu':
      'Ein Wald bei Klausenburg. Bekannt wurde er durch Fotos seltsamer Lichter am Himmel. Auf einer runden Lichtung wachsen keine Bäume.',
  'Burg Poenari':
      'Die Ruine einer Höhenburg in der Walachei. Sie gehörte Vlad dem Dritten, dem Vorbild für den Namen Dracula.',
  'Castle of Good Hope':
      'Die älteste erhaltene Festung Südafrikas, gebaut von 1666 bis 1679. Über dem Eingang hängt die älteste Glocke des Landes. Auch hier soll es spuken.',
  'en:Erasmus Castle':
      'Eine Villa auf einem Hügel in Pretoria, auf Afrikaans „das Spukhaus“ genannt. Menschen sahen Licht in leeren Fenstern.',
  'en:Fort Frederick, Eastern Cape':
      'Eine Festung von 1799 in Gqeberha, gebaut gegen einen Angriff der Franzosen. Die Geister eines Shakespeare-Stücks sollen hier umgehen.',
  'en:Old Presidency':
      'Ein Museum in Bloemfontein, früher Haus der Präsidenten. Man hört dort angeblich Kutschen in den Stall fahren, und der Geist eines Hundes soll umgehen.',
  'en:St Catherine\'s School, Germiston':
      'Eine Schule in Germiston. 1972 erzählte ein Hausmeister, eine graue Gestalt habe ihn aus der Aula gejagt.',
  'en:Somerset Hospital (Cape Town)':
      'Ein Krankenhaus in Kapstadt, eröffnet 1864 und heute ein Denkmal. Es steht auf der Liste der Orte, an denen es spuken soll.',
  'Barranco de Badajoz':
      'Eine Schlucht auf Teneriffa. Berichte erzählen von Lichtern, weißen Gestalten und seltsamen Wesen.',
  'en:Bélmez Faces':
      'In einem Haus in Andalusien erschienen ab 1971 Gesichter auf dem Betonboden. Die einen halten sie für ein Rätsel, andere sagen, sie seien gemalt.',
  'en:Government House (Thailand)':
      'Der Sitz der Regierung in Bangkok, gebaut wie ein venezianischer Palast. Auch er steht auf der Liste der Spukorte.',
  'en:Kham Chanot':
      'Eine bewaldete Insel im Nordosten Thailands. Nach der Sage ist sie das Tor zur Welt der Naga, der großen Schlangenwesen.',
  'Khao Lak':
      'Ein Berg und ein Küstenort in Südthailand. Der Tsunami von 2004 traf die Gegend schwer. Seitdem steht sie auf der Liste der Spukorte.',
  'Lumphini-Park':
      'Der größte Park im Zentrum von Bangkok. Auch er steht auf der Liste der Orte, an denen es spuken soll.',
  'Ratchaprasong':
      'Eine große Kreuzung in Bangkok mit dem Erawan-Schrein. Er wurde 1956 gebaut, weil beim Hotelbau vieles schiefging und man an schlechtes Karma dachte.',
  'en:Teochew Cemetery (Bangkok)':
      'Ein großer Friedhof in Bangkok, lange als Ort der Geister gefürchtet. Heute ist dort auch ein Park, in dem Menschen Sport treiben.',
  'en:Wat Kudi Dao':
      'Ein alter Tempel in Ayutthaya, der wieder hergerichtet wurde. Er steht auf der Liste der Orte, an denen es spuken soll.',
  'Wat Prasat (Nonthaburi)':
      'Ein buddhistischer Tempel in der Provinz Nonthaburi. Auch er steht auf der Liste der Orte, an denen es spuken soll.',
  'en:Wat Samian Nari':
      'Ein Tempel an einer Schnellstraße in Bangkok. Zwei Schwestern in Schwarz sollen hier Menschen und Autos erschrecken.',
  'Wat Suwannaram':
      'Ein königlicher Tempel in Bangkok am Ufer eines Kanals, bekannt für seine alten Wandbilder. Auch er steht auf der Liste der Spukorte.',
  'en:Al Jazirah Al Hamra':
      'Ein verlassenes Dorf im Süden von Ras al-Chaima. Es wurde durch Geistergeschichten und als Drehort bekannt.',
  'en:Shard End Lake':
      'Ein See in Birmingham, entstanden aus einer alten Kiesgrube. Ein örtlicher Geisterverein sammelte Berichte über einen Mann mit Zylinder.',
  'en:Villa Del Mar':
      'Ein Haus von 1917 am Meer, im Volksmund El Castillo. Die Einheimischen nennen es ein Spukhaus.',
  'Chillingham Castle':
      'Ein Schloss in Northumberland, über 700 Jahre alt. Die Besitzer werben mit seinen Geistern, viele Fernsehteams waren dort.',
  'Burg Frankenstein (Odenwald)':
      'Eine Burgruine im Odenwald. Sie wird oft mit dem Roman „Frankenstein“ in Verbindung gebracht. Mehr steht unter „Spukorte“.',
  'en:Aradale Mental Hospital':
      'Eine frühere Psychiatrie in Ararat. Heute gibt es dort Führungen und Suchen nach Geistern.',
  'en:Beechworth Asylum':
      'Eine frühere Psychiatrie in Beechworth, mehr als hundert Jahre lang in Betrieb. Nachts werden Geisterführungen angeboten.',
  'en:Kenmore Asylum':
      'Eine geschlossene Psychiatrie in Goulburn, die unter Denkmalschutz steht. Sie wird oft zu den Spukorten des Landes gezählt.',
  'en:Norwich State Hospital':
      'Eine frühere Psychiatrie in Connecticut. Fernsehteams suchten in den leeren Häusern nach Geistern.',
  'en:Amargosa Opera House and Hotel':
      'Ein Opernhaus mit Hotel im Death Valley. Eine Tänzerin erweckte es in den 1960er Jahren wieder zum Leben. Der Ort ringsum ist fast eine Geisterstadt.',
  'en:Chambers Mansion':
      'Ein Haus von 1887 in San Francisco. Eine Frau namens Claudia soll hier umgehen. Ob sie wirklich im Haus starb, ist nicht sicher.',
  'en:Clyde Hotel':
      'Ein Hotel von 1912 in Portland, das auch unter dem Namen Ben Stark Hotel bekannt war. Es steht auf der Liste der Spukorte.',
  'en:Congress Plaza Hotel':
      'Ein großes Hotel in Chicago, eröffnet vor der Weltausstellung von 1893. Es gilt als eines der Häuser der Stadt mit den meisten Spukberichten.',
  'en:Cosmopolitan Hotel and Restaurant':
      'Ein altes Haus in San Diego, heute Hotel und Gasthaus. 2011 drehte dort eine Geistersendung.',
  'Crescent Hotel (Eureka Springs, Arkansas)':
      'Ein Hotel in den Bergen von Arkansas, das Geisterführungen anbietet. Am bekanntesten ist Zimmer 218.',
  'en:Glasshayes':
      'Ein Landhaus im New Forest, später ein Hotel. Frühere Bewohner sollen es nie ganz verlassen haben.',
  'en:Glen Tavern Inn':
      'Ein Hotel in Santa Paula. Es wirbt damit, dass hier die Vergangenheit lebendig wird. 2013 war eine Geistersendung zu Gast.',
  'Hollywood Roosevelt Hotel':
      'Ein Luxushotel von 1927 in Hollywood. Marilyn Monroe wohnte zwei Jahre lang hier. Auch von diesem Haus erzählt man Geistergeschichten.',
  'Hotel del Coronado':
      'Ein großes Holzhotel am Strand. 1892 starb hier die junge Kate Morgan. Gäste ihres Zimmers berichteten von flackerndem Licht und Stimmen.',
  'en:Hotel Union Square':
      'Ein Hotel von 1908 in San Francisco. In Zimmer 207 soll der Geist der Autorin Lillian Hellman umgehen.',
  'en:Jean Bonnet Tavern':
      'Ein alter Gasthof in Pennsylvania. Ein früherer Wirt, Jean Bonnet, soll dort noch immer umgehen.',
  'en:Murphys Hotel':
      'Eines der ältesten Hotels in Kalifornien, aus der Zeit des Goldrauschs. Auch hier soll es spuken.',
  'en:Old Talbott Tavern':
      'Ein Gasthof von 1779 in Kentucky. Die Zimmer heißen nach Menschen, die dort umgehen sollen. Am bekanntesten ist der Geist des Räubers Jesse James.',
  'en:Queen Anne Hotel':
      'Ein Hotel in San Francisco, früher eine Mädchenschule. Die alte Schulleiterin Mary Lake soll noch immer in Zimmer 410 sein.',
  'en:Skirvin Hilton Hotel':
      'Ein Hotel in Oklahoma City. Basketballspieler gaben einmal dem Spuk im Haus die Schuld an ihrer Niederlage.',
  'en:Yankee Pedlar Inn':
      'Ein Hotel in Connecticut. In Zimmer 353 starb die erste Besitzerin Alice Conley. Dort sollen die meisten Dinge geschehen.',
  'en:Agnes Keith House':
      'Das Wohnhaus der Schriftstellerin Agnes Keith auf Borneo, heute Museum. Sie schrieb selbst über eine Gestalt, die sie dort sah.',
  'Borley Rectory':
      'Ein Pfarrhaus, das als das Haus mit den meisten Geistern Englands galt. 1939 brannte es ab. Mehr steht unter „Berühmte Fälle“.',
  'Casa de Nariño':
      'Der Amtssitz des Präsidenten in Bogotá. Auch dieser Palast steht auf der Liste der Orte, an denen es spuken soll.',
  'Casa Loma':
      'Ein Herrenhaus wie eine Burg in Toronto, gebaut von 1911 bis 1914. Eine Radioreporterin verbrachte hier eine Nacht, um über Geister zu berichten.',
  'en:Villa Fraccaroli':
      'Eine Villa aus dem 19. Jahrhundert, auch „Schloss der Geister“ genannt. Hier sollen im Krieg Verwundete gelegen und Erscheinungen gesehen haben.',
  'en:Cinnamon Hill':
      'Ein altes Plantagenhaus in der Nähe von Rose Hall, später im Besitz des Sängers Johnny Cash. Auch hier soll die weiße Hexe umgehen.',
  'en:Judge Joseph Crockett House':
      'Ein altes Haus in Kentucky. Angestellte und Gäste erzählen von einer Frau, die hier gestorben sein soll. Bestätigt ist das nicht.',
  'en:Dydall\'s Mill, Hoveton':
      'Eine alte Windmühle in Norfolk. Die Tochter des Müllers soll von den Flügeln erschlagen worden sein und noch immer umgehen.',
  'Gainsborough Old Hall':
      'Ein Herrenhaus von 1460. Ein Mädchen soll im Turm auf ihren Liebsten warten, der nie kam.',
  'en:Halsham House':
      'Ein altes Schulhaus in Yorkshire. Eine Geistersendung erzählte 2016 vom Geist eines Kindes.',
  'Skinwalker Ranch':
      'Eine Ranch in Utah, von der seit den 1990er Jahren über Lichter und seltsame Tiere berichtet wird. Eindeutige Fotos gibt es nicht.',
  'en:Tinker Swiss Cottage':
      'Ein Schweizer Landhaus in Illinois aus dem 19. Jahrhundert, heute Museum. Jeden Monat gibt es dort Geisterführungen.',
  'Weißes Haus':
      'Der Amtssitz der US-Präsidenten. Immer wieder erzählten Bewohner und Gäste, sie hätten Abraham Lincoln gesehen.',
  'Winchester House':
      'Ein riesiges Haus mit Türen und Treppen, die nirgends hinführen. Man erzählt, die Besitzerin habe Geister verwirren wollen. Mehr steht unter „Spukorte“.',
  'en:Camp Chase':
      'Ein Lager aus dem amerikanischen Bürgerkrieg mit Friedhof. Eine „Dame in Grau“ soll dort nach ihrem Liebsten suchen.',
  'Joliet Correctional Center':
      'Ein Gefängnis in Illinois, in Betrieb von 1858 bis 2002. Heute steht es leer und wird zu den Spukorten gezählt.',
  'Ohio State Reformatory':
      'Ein früheres Gefängnis in Mansfield, Ohio. Es steht unter Denkmalschutz und auf der Liste der Spukorte.',
  'Yuma Territorial Prison State Historic Park':
      'Die Ruine eines Gefängnisses in der Wüste von Arizona. Wachturm, Tor und Zellen stehen noch. Auch hier soll es spuken.',
  'en:St. John\'s Orphanage':
      'Ein früheres Kinderheim in Goulburn. Führungen sollten junge Leute davon abhalten, das leere Haus zu zerstören.',
  'en:Lake Gardens, Victoria':
      'Ein Vorort von Ballarat. Er steht auf dem Gelände einer früheren Psychiatrie, deshalb erzählt man von Geistern.',
  'Princess Theatre (Melbourne)':
      'Ein Theater in Melbourne. 1888 starb hier der Sänger Frederick Federici am Ende einer Vorstellung. Für ihn blieb bei Premieren lange ein Platz frei.',
  'en:Nam Koo Terrace':
      'Ein altes Haus in Hongkong, bekannt als Spukhaus von Wan Chai. Im Krieg sollen hier Frauen gelitten haben und gestorben sein.',
  'en:Sai Ying Pun Community Complex':
      'Ein Gemeindehaus in Hongkong hinter der Fassade einer alten Klinik. Als sie leer stand, nannte man sie das Geisterhaus der High Street.',
  'en:Tat Tak School':
      'Eine verlassene Grundschule in Hongkong, ringsum liegen Gräber. Viele der ältesten Geistergeschichten der Stadt spielen hier.',
  'Ballygally Castle':
      'Ein Schloss an der Küste Nordirlands, fünf Kilometer nördlich von Larne. Es gehört zu den bekanntesten Spukorten der Gegend.',
  'en:Highwic':
      'Ein Holzhaus in Auckland, gebaut 1862 für eine große Familie. Heute ist es Museum und steht auf der Liste der Spukorte.',
  'en:The PumpHouse Theatre':
      'Ein Theater in einem alten Pumpenhaus am See. Eine Frau, die es liebte, soll im Aufenthaltsraum der Schauspieler umgehen.',
  'en:Cumberland College, Otago':
      'Ein Wohnheim der Universität in Dunedin, früher für Krankenschwestern. Hier soll eine „Graue Dame“ umgehen.',
  'en:Former Trinity Methodist Church, Dunedin':
      'Eine frühere Kirche in Dunedin, später ein Theater. Über Jahre meldeten Schauspieler und Besucher seltsame Dinge.',
  'Larnach Castle':
      'Eine große Villa in Dunedin aus dem 19. Jahrhundert. Kate und Eliza, Tochter und Frau des Erbauers, sollen hier umgehen. Manche riechen Zigarrenrauch.',
  'Abergeldie Castle':
      'Ein Wohnturm am Fluss Dee. Eine Dienerin soll hier als Hexe verbrannt worden sein und nachts umgehen.',
  'Ackergill Tower':
      'Ein Wohnturm im Norden Schottlands. Ein Mädchen stürzte sich der Sage nach vom Turm, um ihrem Entführer zu entkommen.',
  'Airth Castle':
      'Ein Schloss bei Falkirk, früher ein Hotel. 2024 zerstörte ein Feuer Teile des Geländes. Ein Geisterhund soll Gästen in die Knöchel zwicken.',
  'Ardblair Castle':
      'Eine Burg aus dem 16. Jahrhundert. Lady Jean Drummond liebte einen Mann aus einer verfeindeten Familie und starb an gebrochenem Herzen. Sie soll noch hier sein.',
  'en:Auchentiber':
      'Ein Weiler in Ayrshire. Die „Lady von Clonbeith“ soll über die Felder gehen.',
  'Balgonie Castle':
      'Eine Burg am Fluss Leven. Am bekanntesten ist die „Grüne Jeanie“, dazu kommen viele andere Berichte.',
  'en:Ballechin House':
      'Ein Landhaus in Perthshire, das es nicht mehr gibt. Der Besitzer soll als Geist zurückgekehrt sein. Ende des 19. Jahrhunderts kamen Forscher, um das zu prüfen.',
  'Bedlay Castle':
      'Ein Schloss in einem Wäldchen bei Chryston. Früher gehörte das Land den Bischöfen von Glasgow. Mehrere Geistergeschichten werden hier erzählt.',
  'Ben Macdui':
      'Der zweithöchste Berg Großbritanniens. Bergsteiger erzählen vom „Großen Grauen Mann“, der ihnen im Nebel folgt. Es kann der eigene Schatten auf der Nebelwand sein.',
  'en:Birkwood Castle':
      'Ein neugotisches Landhaus, später Krankenhaus, heute Ruine. In den letzten Jahren entstanden viele Geistergeschichten.',
  'Boleskine House':
      'Ein Herrenhaus am Loch Ness. Es gehörte dem Okkultisten Aleister Crowley und später dem Musiker Jimmy Page. Nach einem Brand blieb lange nur eine Ruine.',
  'Borthwick Castle':
      'Eine sehr gut erhaltene Burg südlich von Edinburgh. Maria Stuart war hier 1563 und 1566 zu Gast. Auch sie steht auf der Liste der Spukorte.',
  'en:Brims Castle':
      'Die Ruine eines Wohnturms aus dem 16. Jahrhundert an der Nordküste. Eine weiße Dame, die Tochter eines früheren Herrn, soll hier umgehen.',
  'Carbisdale Castle':
      'Ein Schloss in den Highlands, von 1945 bis 2011 eine Jugendherberge. Es steht auf der Liste der schottischen Spukorte.',
  'en:Carnegie Hall, Dunfermline':
      'Ein Theater in Dunfermline, benannt nach dem Industriellen Andrew Carnegie. Auch hier soll es spuken.',
  'Castle Coeffin':
      'Eine Burgruine auf der Insel Lismore. Ein Mädchen soll hier umgegangen sein, bis man sie neben ihrem Liebsten in Norwegen begrub.',
  'Castle Levan':
      'Ein Wohnturm in der Stadt Gourock. Lange verfiel er, später richtete man ihn wieder her. Auch hier soll es spuken.',
  'Clonbeith Castle':
      'Eine Ruine in Ayrshire. Die „Lady von Clonbeith“ ist eine Geistergeschichte aus den 1820er Jahren. Ihr Geist soll über die Felder gehen.',
  'Comlongon Castle':
      'Ein Wohnturm im Süden Schottlands bei dem Ort Clarencefield. Auch dieser Turm steht auf der Liste der Spukorte.',
  'Cortachy Castle':
      'Ein Schloss der Familie Ogilvy. Ein unsichtbarer Trommler soll schlagen, wenn jemand aus der Familie stirbt.',
  'Craigdarroch House':
      'Ein Herrenhaus bei Moniaive im Süden Schottlands. Es steht auf der Liste der Orte, an denen es spuken soll.',
  'Craignethan Castle':
      'Eine Burgruine über einem Nebenfluss des Clyde, gebaut im 16. Jahrhundert. Auch sie steht auf der Liste der Spukorte.',
  'Culzean Castle':
      'Ein Schloss über dem Meer, umgebaut von 1777 bis 1792. Ein Dudelsackspieler und eine Dienerin sollen hier umgehen.',
  'Dornoch Castle':
      'Eine Burg gegenüber der Kathedrale, heute Hotel. Der Schafdieb Andrew McCornish wurde hier gehängt und soll noch umgehen.',
  'Duns Castle':
      'Ein Schloss im Süden Schottlands in der Nähe des Ortes Duns. Es steht auf der Liste der schottischen Spukorte.',
  'Duntrune Castle':
      'Eine sehr alte, noch bewohnte Burg am Loch Crinan. Ein Dudelsackpfeifer ohne Hände soll hier spielen. Er hatte seine Leute mit der Musik gewarnt.',
  'Ethie Castle':
      'Ein Schloss bei Arbroath, das einst Kardinal David Beaton gehörte. Eine geheime Treppe führt von seinem Zimmer hinauf. Er soll noch umgehen.',
  'Fyvie Castle':
      'Eine Burg in Aberdeenshire. Hier gibt es viele Geistersagen. Am bekanntesten ist der Fluch der weinenden Steine, den ein Seher ausgesprochen haben soll.',
  'Garleton Castle':
      'Eine Burgruine in den Garleton Hills. Auch hier soll eine Gestalt durch die Reste der Räume gehen.',
  'Castle Grant':
      'Eine Burg in den Highlands. Lady Barbara Grant wurde der Sage nach eingesperrt, weil sie den falschen Mann liebte. Sie soll noch zu sehen sein.',
  'Hermitage Castle':
      'Eine düstere Burg nahe der englischen Grenze. Ihr Herr William de Soulis verlor sie um 1320, auch weil man ihn der Hexerei verdächtigte.',
  'Hill House (Helensburgh)':
      'Eine berühmte Villa des Architekten Charles Rennie Mackintosh. Einige sahen hier eine schwarz gekleidete Gestalt.',
  'Castle Huntly':
      'Eine Burg bei Dundee, die heute als Gefängnis dient. Eine junge Frau in einem weißen Kleid soll dort umgehen.',
  'Huntingtower Castle':
      'Eine Burg bei dem Dorf Huntingtower nahe Perth, früher Ruthven Castle genannt. Sie steht auf der Liste der schottischen Spukorte.',
  'Inveraray Castle':
      'Der Stammsitz des Clans Campbell am Loch Fyne. Auch dieses Schloss steht auf der Liste der Spukorte.',
  'Kellie Castle':
      'Eine Burg in Fife. Im ältesten Turm aus der Zeit um 1360 soll ein Geist umgehen, auf der Treppe sollen rote Schuhe zu sehen sein.',
  'Kinnaird Castle (Aberdeenshire)':
      'Eine Burg auf einer Landspitze in Fraserburgh, in die ein Leuchtturm gebaut wurde. Daneben steht der geheimnisvolle Weinturm.',
  'Kinneil House':
      'Ein Herrenhaus am Rand der Stadt Bo’ness. Im Inneren sind alte Wandmalereien erhalten. Auch hier soll es spuken.',
  'Knock Castle (Skye)':
      'Eine Burgruine auf der Insel Skye. Eine grüne Frau zeigt dem Besitzer, was kommt: Ist sie froh, gibt es gute Nachricht, weint sie, kommt Unglück.',
  'Leith Hall':
      'Ein Herrenhaus in Aberdeenshire. Der Laird John Leith der Dritte soll hier umgehen. Eine Bewohnerin schrieb Bücher über das, was sie erlebte.',
  'Linlithgow Palace':
      'Die Ruine eines Königsschlosses, in dem Maria Stuart geboren wurde. Zwei Geister sind bekannt, und Kinder führen hier andere Kinder herum.',
  'Loch Leven Castle':
      'Eine Burgruine auf einer Insel im See. Maria Stuart war hier gefangen und floh 1568 mit einem Boot.',
  'en:Cobden\'s Hotel':
      'Ein Hotel in den Bergen von Wales, einst im Besitz eines bekannten Cricketspielers. Seine Tochter Evelyn soll im Haus geblieben sein.',
  'en:Llancaiach Fawr':
      'Ein Herrenhaus aus der Tudorzeit in Wales. Ein Journalist besuchte es 2018, schrieb über vier Geister und sah selbst keinen.',
  'en:Maesmawr Hall':
      'Ein altes Fachwerkhaus in Wales. Eine Fernsehsendung über Spuk war hier zu Gast.',
  'Newton House (Llandeilo)':
      'Ein Herrenhaus in Wales mit einem großen Park. Butler Walter soll noch da sein. Man riecht seinen Tabak, heißt es.',
  'Plas Teg':
      'Ein Herrenhaus zwischen Wrexham und Mold. Es gilt als eines der Häuser in Wales mit den meisten Spukberichten.',
  'en:Point of Ayr Lighthouse':
      'Ein Leuchtturm am Strand von Talacre. Menschen sahen auf der Plattform einen Wärter in alter Kleidung. Deshalb stand dort zeitweise eine Figur aus Metall.',
  'en:Sker House':
      'Ein Haus an der Küste von Wales, vor über 900 Jahren als Klosterhof gebaut. Die Sage erzählt von einem Mädchen, das hier eingesperrt war.',
  'en:The Skirrid Inn':
      'Ein alter Gasthof in einem walisischen Dorf. Er soll auch als Gericht gedient haben, mit Hinrichtungen im Treppenhaus. Aufgeschrieben wurde das nie.',
  'Forbidden Plateau':
      'Eine Hochebene auf Vancouver Island. Nach einer Erzählung verschwanden hier Frauen und Kinder, seither mied man den Ort. Wie alt diese Geschichte ist, weiß niemand sicher.',
  'en:Tranquille, Kamloops':
      'Ein Ortsteil von Kamloops mit einem geschlossenen Krankenhaus. Um die leeren Häuser ranken sich Geistergeschichten.',
  'en:French Fort Cove':
      'Ein Naturpark in New Brunswick. Eine Nonne ohne Kopf soll hier umgehen. Im Sommer erzählen verkleidete Führer ihre Geschichte.',
  'en:Caledonia Mills':
      'Ein Dorf in Nova Scotia. Um 1922 brach in einem Haus immer wieder Feuer aus. Ein Forscher reiste an, um den Fall zu prüfen.',
  'en:Dagger Woods, Nova Scotia':
      'Ein Waldstück in Nova Scotia. Hier soll ein Wesen heulen, das sich immer genau hinter dir versteckt.',
  'en:Dundurn Castle':
      'Ein großes Herrenhaus in Hamilton, gebaut im klassizistischen Stil. Es steht auf der Liste der Spukorte in Kanada.',
  'en:Grand Theatre (London, Ontario)':
      'Ein Theater in London, Ontario. Der frühere Besitzer Ambrose Small verschwand 1919 spurlos. Er soll sein Haus noch besuchen.',
  'en:The Olde Angel Inn':
      'Ein Gasthaus in Niagara-on-the-Lake. Kapitän Colin Swayze soll hier umgehen. Es heißt, solange die britische Flagge weht, bleibt er friedlich.',
  'en:St. John\'s Shrewsbury Anglican Church':
      'Eine frühere Kirche in Quebec, bekannt als Geisterkirche. Schaulustige haben das Haus und die Grabsteine stark beschädigt. Bitte lass solche Orte in Ruhe.',
  'en:Mount Sir-Wilfrid':
      'Ein Berg in Quebec, früher „Teufelsberg“ genannt. Nach der Sage lebt hier der Wendigo.',
  'en:Fort San':
      'Ein Ferienort an einem See, früher eine Klinik für Tuberkulosekranke. Menschen, die dort starben, sollen geblieben sein.',
  'en:Government House (Saskatchewan)':
      'Ein Amtssitz in Regina. Der frühere Koch Cheun Lee, genannt Howie, soll noch durch das Haus schlurfen.',
  'Althorp':
      'Das Landgut der Familie Spencer. Ein Stallknecht soll nachts prüfen, ob die Kerzen gelöscht sind. Der heutige Besitzer sagt, er habe nie einen Geist gesehen.',
  'en:Belgrave Hall':
      'Ein Haus in Leicester, gebaut ab 1709. 1999 nahm eine Kamera zwei helle Gestalten auf. Das machte das Haus weltweit bekannt.',
  'en:RAF East Kirkby':
      'Ein früherer Flugplatz aus dem Zweiten Weltkrieg, heute Museum. Im Kontrollturm soll es spuken.',
  'en:RAF Elsham Wolds':
      'Ein früherer Militärflugplatz. Der Kontrollturm war später ein Wohnhaus, und die Bewohner erzählten von Geistern.',
  'en:Leicester Guildhall':
      'Das alte Fachwerkrathaus von Leicester. Fünf Geister werden ihm nachgesagt.',
  'en:Old Rectory, Epworth':
      'Das Pfarrhaus der Familie Wesley. Ende 1716 klopfte und polterte es hier wochenlang. Mehr steht unter „Berühmte Fälle“.',
  'en:The Talbot Hotel (Northamptonshire)':
      'Ein altes Hotel in Oundle. Maria Stuart wurde 1587 in der Nähe hingerichtet. Die Treppe soll aus ihrem letzten Schloss stammen.',
  'en:Abbey House, Cambridge':
      'Ein Haus aus dem 17. Jahrhundert in Cambridge. Ein früherer Besitzer und sein Hund sollen hier noch umgehen.',
  'en:Borley Church':
      'Die Dorfkirche neben dem berühmten Pfarrhaus von Borley. Menschen hörten Orgelmusik und Gesang, obwohl niemand da war.',
  'en:The Cloisters (Letchworth)':
      'Eine frühere Schule von 1905. Wer dort spätabends arbeitet, hört manchmal eine Frau grüßen. Viele denken an die Gründerin Annie Lawrence.',
  'en:Flitwick Manor':
      'Ein Landhaus in Bedfordshire, heute Hotel. 1995 berichtete eine Fernsehsendung über den Geist von Flitwick.',
  'en:Littleport':
      'Eine Kleinstadt in den Fens. Ein großer schwarzer Hund, der ein Mädchen beschützte, soll hier noch laufen.',
  'en:Minsden Chapel':
      'Die Ruine einer Kapelle im Feld. Ein Geschichtsschreiber liebte sie so sehr, dass er versprach, nach dem Tod über sie zu wachen.',
  'en:The Old Ferry Boat Inn':
      'Ein Gasthaus am Fluss Ouse. Im Boden liegt ein Grabstein, unter dem die unglücklich verliebte Juliet ruhen soll.',
  'Raynham Hall':
      'Hier entstand 1936 das Foto der „Braunen Dame“ auf der Treppe, eines der bekanntesten Geisterbilder. Du findest es unter „Originale“.',
  'en:50 Berkeley Square':
      'Ein Stadthaus in London, im 19. Jahrhundert das berühmteste Spukhaus der Stadt. Ein Zimmer unter dem Dach soll Menschen zu Tode erschreckt haben.',
  'en:Brookside Theatre':
      'Ein kleines Theater in Romford. 2014 ging eine Aufnahme seiner Überwachungskamera um die Welt.',
  'Bruce Castle':
      'Ein Herrenhaus in Tottenham. Lady Constantia soll sich hier im 17. Jahrhundert vom Balkon gestürzt haben. Aufgeschrieben wurde die Sage erst 1858.',
  'Chislehurst Caves':
      'Ein altes Bergwerk unter einem Londoner Vorort. Viele frühere Führer erzählten in einem Buch, was sie dort unten erlebt haben.',
  'Eltham Palace':
      'Ein Palast im Südosten von London. Ein verstorbener Führer soll nachts weiter Besucher durch die Räume leiten.',
  'en:The Flask, Highgate':
      'Ein altes Gasthaus in Highgate. Neben berühmten Gästen soll es auch einen weiblichen Geist geben.',
  'en:The Grenadier':
      'Ein Gasthaus von 1720 in London. Ein junger Soldat wurde hier der Sage nach beim Kartenspiel des Betrugs beschuldigt und erschlagen.',
  'St Bartholomew-the-Great':
      'Eine alte Klosterkirche in London. Als man im 19. Jahrhundert das Grab des Gründers Rahere öffnete, wurde eine Sandale entwendet. Danach will man ihn gesehen haben.',
  'Theatre Royal Drury Lane':
      'Ein großes Theater im Londoner West End. Der „Mann in Grau“ gilt hier als Glücksbringer: Wo er erscheint, wird das Stück ein Erfolg.',
  'Tower of London':
      'Eine Festung voller Geschichte. Anne Boleyn und zwei junge Prinzen sollen hier umgehen. Mehr steht unter „Spukorte“.',
  'en:Golden Fleece, York':
      'Ein Gasthaus in York, das sich selbst das Haus der Stadt mit den meisten Geistern nennt. Am bekanntesten ist Lady Alice Peckett.',
  'Hylton Castle':
      'Eine Burgruine in Sunderland. Der Stalljunge Robert Skelton, der „Cauld Lad“, soll hier klagen. Er war von seinem Herrn erschlagen worden.',
  'en:Jingling Geordie\'s Hole':
      'Eine Höhle an der Küste bei Tynemouth. Das Klirren der Ketten eines alten Schmugglers soll dort an manchen Abenden zu hören sein.',
  'Lumley Castle':
      'Eine Burg in der Grafschaft Durham, heute Hotel. Lily Lumley soll im Brunnen ermordet worden sein. Cricketspieler wollten hier nicht übernachten.',
  'Scarborough Castle':
      'Eine Burgruine auf einem Felsen über der Nordsee. Drei Geister soll es geben, darunter einen römischen Soldaten.',
  'en:Schooner Hotel':
      'Ein Hotel in Alnmouth aus der Zeit der Postkutschen. Ein Verein zählte hier über 3.000 Sichtungen.',
  'en:Treasurer\'s House, York':
      'Ein Haus in York. 1953 sah ein Lehrling im Keller römische Soldaten, die bis zu den Knien im Boden steckten. Später fand man dort eine alte Römerstraße.',
  'Furness Abbey':
      'Die Ruine eines Klosters im Nordwesten Englands. Ein Abt starb hier um 1246 unter verdächtigen Umständen. Es steht auf der Liste der Spukorte.',
  'en:Ordsall Hall':
      'Ein Herrenhaus in Salford. Die weiße Dame soll Margaret Radclyffe sein, die an gebrochenem Herzen starb.',
  'en:Punch Bowl, Lancashire':
      'Ein früheres Gasthaus in Lancashire. Der Räuber Ned King wurde 1741 hingerichtet und soll dort umgegangen sein.',
  'Rufford Old Hall':
      'Ein Landhaus von etwa 1530. Im Rittersaal sollen eine graue Frau und Königin Elisabeth die Erste zu sehen sein.',
  'en:Abingdon Bridge':
      'Eine alte Brücke über die Themse. Menschen wollen Kopf und Arme einer Frau unter dem Wasser gesehen haben.',
  'Appuldurcombe House':
      'Die Ruine eines Schlosses auf der Isle of Wight. Immer wieder erzählen Menschen von Erscheinungen in den leeren Räumen.',
  'en:Bear Hotel, Woodstock':
      'Ein altes Gasthaus bei Blenheim Palace. In Zimmer 16 soll eine Frau das Licht an- und ausschalten.',
  'Beaulieu Abbey':
      'Ein altes Kloster im New Forest. Besucher berichten von Mönchen, von Gesang und von Schritten.',
  'Beaulieu Palace House':
      'Ein Herrenhaus aus dem 13. Jahrhundert im New Forest. Eine „Dame in Grau“ soll durch Wände gehen. Man hält sie für Lady Isabella, die 1786 starb.',
  'en:Braishfield':
      'Ein Dorf in Hampshire nördlich von Romsey. Es hat den Ruf, ein Spukdorf zu sein.',
  'Bramshill House':
      'Eines der größten Schlösser seiner Zeit. Vierzehn Geister soll es geben, darunter eine Braut, die sich beim Versteckspiel in einer Truhe einschloss.',
  'Burford (Oxfordshire)':
      'Ein Dorf in den Cotswolds. Eine feurige Kutsche mit dem Richter Tanfield und seiner Frau soll über den Ort fliegen und Unglück bringen.',
  'en:Burford Priory':
      'Ein Landhaus auf dem Gelände eines Klosters. Ein kleiner, trauriger Mönch in Braun soll durch die Wände gehen.',
  'en:Bursledon':
      'Ein Dorf am Fluss Hamble. Auf einer alten Bahnbrücke soll Polly Crook umgehen, die gern Apfelschnaps trank.',
  'en:Dead Man\'s Walk, Oxford':
      'Ein Fußweg an der alten Stadtmauer von Oxford. Oberst Windebank wurde hier 1645 erschossen und soll noch zu sehen sein.',
  'en:Dolphin Hotel, Southampton':
      'Das älteste Hotel in Southampton. Das Zimmermädchen Molly soll durch das Erdgeschoss gleiten, sichtbar nur ab den Beinen.',
  'en:Ducker & Son':
      'Ein früherer Schuhmacher in Oxford, gegründet 1898. Auch das kleine Haus steht auf der Liste der Spukorte.',
  'en:Eastgate Hotel':
      'Ein Hotel am Osttor von Oxford. Auch hier erzählen Gäste von Geistern.',
  'en:The George Hotel, Crawley':
      'Ein alter Gasthof in Crawley. Der Nachtwächter Mark Hurston soll vergifteten Wein getrunken haben und noch Runden drehen.',
  'en:Hellfire Caves':
      'Künstliche Höhlen bei West Wycombe, Treffpunkt eines berüchtigten Klubs. Die junge Sukie starb hier der Sage nach durch einen dummen Streich.',
  'en:Hinton Ampner':
      'Ein Landsitz in Hampshire. Das alte Haus war im 18. Jahrhundert wegen lauter Geräusche unbewohnbar. Mary Ricketts schrieb alles auf.',
  'en:Knighton, Isle of Wight':
      'Ein fast verlassener Weiler auf der Isle of Wight. Sir Tristram soll hier einmal im Jahr auf einem Geisterpferd reiten.',
  'en:Lower Bell':
      'Ein Gasthaus an der Straße über Blue Bell Hill. Nach einem Unfall im Jahr 1965 erzählten Fahrer von einer jungen Frau am Straßenrand.',
  'en:The Mermaid Inn, Rye':
      'Ein alter Gasthof in Rye. In Zimmer 16 soll sich ein Duell zweier Männer in alter Kleidung wiederholen.',
  'Netley Abbey':
      'Die Ruine eines Klosters bei Southampton. Ein Baumeister wollte die Kirche abreißen. Um seinen Tod entstand eine bekannte Sage.',
  'en:New College Lane':
      'Eine alte Gasse in Oxford. 1968 berichtete eine Studentenzeitung von einem Geisterpferd mit Kutsche.',
  'en:Northam Bridge':
      'Eine Straßenbrücke in Southampton. Ein durchnässtes Mädchen soll hier erscheinen.',
  'en:The Old Bank Hotel':
      'Ein Hotel in Oxford in einem alten Bankhaus. Eine Frau namens Prudence, die ihren Liebsten verlor, soll dort umgehen.',
  'en:Old Farmhouse, Southampton':
      'Ein Gasthaus in Southampton, früher ein Bauernhof. Eine junge Frau, die ungewollt schwanger wurde, soll geblieben sein.',
  'en:Pluckley':
      'Ein Dorf in Kent. 1989 stand es mit zwölf Geistern im Guinness-Buch als Dorf mit dem meisten Spuk in Großbritannien.',
  'en:Preston Manor, Brighton':
      'Ein Herrenhaus in Brighton. Eine „Weiße Dame“ soll eine ausgeschlossene Nonne gewesen sein.',
  'en:The Red Lion, Southampton':
      'Ein altes Gasthaus in Southampton. 1415 sollen hier die Männer des Southampton-Komplotts verurteilt worden sein. Ein trauriger Zug soll noch aus dem Haus gehen.',
  'en:Ringlestone Inn':
      'Ein abgelegenes altes Gasthaus in Kent. Es ist für seltsame Geräusche aus dem Keller bekannt.',
  'Rochester Castle':
      'Eine Burgruine mit einem mächtigen Wohnturm über dem Fluss Medway. Auch sie steht auf der Liste der Spukorte.',
  'en:Wymering Manor':
      'Das älteste Haus in Portsmouth. Als es Jugendherberge war, kamen Geistersucher aus dem ganzen Land.',
  'en:Ancient Ram Inn':
      'Ein früheres Gasthaus aus dem Mittelalter. Die Besitzer werben mit etwa zwanzig Geistern.',
  'Berry Pomeroy Castle':
      'Eine Burgruine in Devon. Eine „Weiße“ und eine „Blaue Dame“ sollen hier umgehen. Die Geschichten locken viele Besucher an.',
  'en:Bodmin Jail':
      'Ein früheres Gefängnis in Cornwall, gebaut 1779. Heute gibt es dort Führungen, auch nachts.',
  'en:Durdham Down':
      'Eine weite Wiese in Bristol. Ein Gehenkter soll hier jede Nacht den Galgen verlassen haben, um umzugehen.',
  'George Hotel and Pilgrims’ Inn':
      'Ein Gasthaus in Glastonbury, gebaut um 1470 für Gäste der nahen Abtei. Auch hier soll es spuken.',
  'en:Gulliver\'s Tavern':
      'Ein Gasthaus in Bournemouth. Der Schmuggler Isaac Gulliver verkehrte hier und soll noch umgehen.',
  'en:Jay\'s Grave':
      'Ein Grab am Straßenrand im Dartmoor. Hier soll Kitty Jay liegen, die sich das Leben nahm. Immer wieder liegen frische Blumen darauf.',
  'en:Menacuddle':
      'Eine heilige Quelle in einem Wald in Cornwall. Menschen wollen dort ein großes schwarzes Tier gesehen haben.',
  'en:The New Inn, Gloucester':
      'Ein Fachwerkgasthof in Gloucester. 2010 nahm eine Überwachungskamera etwas auf, das sich niemand erklären konnte.',
  'en:Prestbury, Gloucestershire':
      'Ein Dorf in Gloucestershire. Einige nennen es das Dorf mit den meisten Geistern in England.',
  'en:Royal Castle Hotel':
      'Ein Hotel in Dartmouth. Nachts soll eine alte Kutsche vorfahren und Fahrgäste holen, die niemand sieht.',
  'en:Edge Hill, Warwickshire':
      'Ein Höhenzug, an dem 1642 die erste große Schlacht des Bürgerkriegs stattfand. Danach sahen Menschen Heere am Himmel kämpfen. Der König schickte eigene Leute zur Prüfung.',
  'Goodrich Castle':
      'Eine Burgruine am Fluss Wye. Ein Liebespaar wollte vor dem letzten Angriff im Bürgerkrieg fliehen und starb im Sturm. Seine Geister sollen noch dort sein.',
  'Barnbougle Castle':
      'Ein alter Wohnturm am Meer bei Edinburgh. Ein Hund soll heulen, wenn der Herr des Hauses stirbt.',
  'Craig House (Edinburgh)':
      'Ein Landhaus in Edinburgh. Schon in den 1880er Jahren schrieb ein Reiseführer, es werde angeblich von Geistern heimgesucht.',
  'Craigcrook Castle':
      'Eine gut erhaltene Burg in Edinburgh. Der Richter Lord Jeffrey lebte hier und soll geblieben sein.',
  'en:Edinburgh Festival Theatre':
      'Ein Theater in Edinburgh. 1911 starb hier der Zauberkünstler „The Great Lafayette“ bei einem Brand. Er soll noch zu sehen sein.',
  'Edinburgh Playhouse':
      'Ein großes Theater in Edinburgh. Ein Mann im grauen Mantel namens Albert soll auf dem Rang umgehen.',
  'en:Edinburgh Vaults':
      'Gewölbe unter der South Bridge in Edinburgh, in denen früher arme Menschen lebten. Heute gibt es dort Geisterführungen.',
  'Holyrood Palace':
      'Der Palast des Königs in Edinburgh. David Rizzio, der Sekretär von Maria Stuart, wurde hier 1566 ermordet.',
  'Lauriston Castle (Edinburgh)':
      'Ein Landhaus am Meer bei Edinburgh aus dem 16. Jahrhundert. Es steht auf der Liste der schottischen Spukorte.',
  'Lennox Tower':
      'Die Ruine eines Wohnturms bei Edinburgh. Eine „Weiße Frau“ wird in der Gegend immer wieder gesehen.',
  'en:Mary King\'s Close':
      'Eine alte Gasse unter den Häusern von Edinburgh. Schon im 17. Jahrhundert erzählte man hier von Geistern. Besucher legen Puppen für ein Mädchen namens Annie ab.',
  'en:Queensberry House':
      'Ein Haus aus dem 17. Jahrhundert, heute Teil des schottischen Parlaments. Ein Küchenjunge starb hier 1707, und sein Geist soll geblieben sein.',
  'en:Regent Terrace':
      'Eine elegante Straße in Edinburgh mit 34 Häusern. Auch sie steht auf der Liste der Spukorte.',
  'en:Royal Lyceum Theatre':
      'Ein Theater in Edinburgh. Eine „Blaue Dame“ soll die Schauspielerin Ellen Terry sein, die bei der ersten Vorstellung auf der Bühne stand.',
  'en:The Scotsman Hotel':
      'Ein Hotel in einem alten Zeitungshaus in Edinburgh. Ein Drucker und ein Fälscher sollen noch umgehen.',
  'en:The Witchery':
      'Ein Gasthaus am Edinburgher Schloss. Auf dem Hügel wurden einst Menschen als Hexen verbrannt. Eine von ihnen soll noch hier sein.',
  'Cahaba (Alabama)':
      'Eine verlassene Stadt, einst Hauptstadt von Alabama. Im 19. und 20. Jahrhundert entstanden hier viele Geistergeschichten.',
  'en:Dr. John R. Drish House':
      'Ein altes Plantagenhaus in Tuscaloosa. Seit Anfang des 20. Jahrhunderts erzählt man hier von Spuk.',
  'en:Greenwood (Alexandria, Alabama)':
      'Ein Plantagenhaus in Alabama, gebaut von 1842 bis 1850. Ein früheres Kindermädchen soll noch dort sein.',
  'en:Huntingdon College':
      'Eine Hochschule in Montgomery. Die „Rote Dame“ soll eine Studentin sein, die sich hier vor langer Zeit das Leben nahm.',
  'en:Kenworthy Hall':
      'Ein Plantagenhaus mit einem Turm. Eine junge Frau soll dort am Fenster auf ihren Liebsten warten, der im Bürgerkrieg starb.',
  'en:Mount Nebo Cemetery':
      'Ein ländlicher Friedhof in Alabama. Auf einigen Grabsteinen sind Abgüsse von Gesichtern. Das macht ihn vielen unheimlich.',
  'en:Newton, Alabama':
      'Eine Kleinstadt in Alabama. Hier wurde 1864 Bill Sketoe gehängt. Das Loch unter seinen Füßen soll sich immer wieder geleert haben.',
  'en:Rocky Hill Castle':
      'Ein Plantagenhaus, das es nicht mehr gibt. Ein zorniger Baumeister, den man nicht bezahlt hatte, soll dort gehämmert haben.',
  'Sturdivant Hall':
      'Ein Herrenhaus in Selma. Der frühere Besitzer John Parkman starb auf der Flucht aus dem Gefängnis. Er soll zurückgekehrt sein.',
  'en:Sweetwater Mansion':
      'Ein Plantagenhaus in Florence, gebaut 1828. Im Bürgerkrieg wohnten Offiziere beider Seiten dort. Zahlreiche Erscheinungen werden berichtet.',
  'en:Bird Cage Theatre':
      'Ein Theater in Tombstone aus der Zeit der Silberminen. Viele Einschusslöcher sind noch zu sehen. Besucher hören Musik und Lachen.',
  'en:Gadsden Hotel':
      'Ein Hotel in Arizona. Vor allem in Zimmer 333 und im Keller sollen Gäste Seltsames erlebt haben.',
  'en:El Adobe de Capistrano':
      'Ein Gasthaus in einem alten Gerichtshaus. Die frühere Zelle ist heute Weinkeller, und dort soll es spuken.',
  'en:Berkeley Faculty Club':
      'Das Klubhaus der Professoren in Berkeley. In Zimmer 219 wohnte lange ein Gelehrter. Gäste hörten dort jemanden Gedichte sprechen.',
  'en:Katie Wheeler Library':
      'Eine Bücherei in Irvine, gebaut nach dem Vorbild eines alten Hauses. Die frühere Bewohnerin Kathryn Irvine soll noch hier sein.',
  'en:Leonis Adobe':
      'Eines der ältesten Wohnhäuser im Gebiet von Los Angeles, heute Museum. Der alte Besitzer Miguel Leonis soll noch durch das Haus gehen.',
  'en:Mission San Juan Capistrano':
      'Eine spanische Missionsstation von 1776. Beim Erdbeben von 1812 stürzte die Kirche ein. Die junge Magdalena soll noch mit einer Kerze zu sehen sein.',
  'en:Rio Theater (Monte Rio)':
      'Ein kleines Kino in Monte Rio. Die Kinder der Besitzer erzählten von einer Frau, die sonst niemand sah.',
  'en:Searsville, California':
      'Eine verschwundene Siedlung in Kalifornien. Auf dem Grund des Stausees sollen ihre Geister wohnen. Die Häuser waren aber schon vorher abgebaut.',
  'en:Stow House':
      'Ein altes Farmhaus in Goleta, heute Museum. 2023 suchte eine Fernsehsendung dort nach Geistern.',
  'en:Whaley House (San Diego, California)':
      'Ein Haus in San Diego, gebaut dort, wo früher ein Galgen stand. Der Gehenkte und Mitglieder der Familie Whaley sollen umgehen.',
  'en:Woodside Store':
      'Ein alter Laden in Kalifornien. Der Hund des früheren Besitzers soll noch dort sein.',
  'en:Yorba Cemetery':
      'Ein alter Friedhof in Yorba Linda. Am 15. Juni soll die „Rosa Dame“ erscheinen. Seit den 1980er Jahren hat sie niemand mehr gemeldet.',
  'Hotel Colorado':
      'Ein Hotel von 1893 in den Bergen von Colorado. Im Zweiten Weltkrieg war es ein Krankenhaus der Marine. Auch hier soll es spuken.',
  'en:Monkey Island (Denver)':
      'Eine kleine Insel in einem Parksee in Denver. Eine jung gestorbene Frau soll dort umgehen.',
  'en:Pioneer Park (Aspen, Colorado)':
      'Ein altes Haus in Aspen. Harriet, die Frau des Erbauers, starb unter ungeklärten Umständen und soll geblieben sein.',
  'Stanley Hotel':
      'Das Hotel, das Stephen King zu seinem Roman „Shining“ anregte. Mehr steht unter „Spukorte“.',
  'en:Victor Hotel':
      'Ein Hotel in einer Bergbaustadt. Ein Bergmann namens Eddy fiel in den Aufzugschacht. Wer Geister sucht, fragt nach seinem Zimmer.',
};
