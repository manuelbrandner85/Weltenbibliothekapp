// Natural food and a calendar of what is in season.

import '../akten/akten_modell.dart';
import 'heilkunde_modell.dart';

const List<ErnaehrungThema> ernaehrungThemen = [
  ErnaehrungThema(
    id: 'gemuese_jahreszeit',
    name: 'Gemüse nach Jahreszeit',
    kurz: 'Was gerade reif ist, schmeckt am besten und kommt oft aus der Nähe.',
    text: [
      'Im Mai liegt Spargel auf dem Markt, im August leuchten die Tomaten, und im November kommt der Grünkohl. Früher ging es gar nicht anders, denn man aß, was der Garten hergab. Reif geerntetes Gemüse hatte Zeit, sein Aroma zu bilden. Außerdem spart es lange Wege und oft auch Geld.',
      'Viele Fachleute raten zu etwa drei Händen voll Gemüse am Tag. Je bunter es auf dem Teller zugeht, desto mehr verschiedene Vitamine und Pflanzenstoffe bekommst du. Wechsle zwischen Blättern, Wurzeln, Kohl und Früchten. Auch im Winter musst du nicht verzichten. Möhren, Rote Bete, Kohl und Kürbis halten sich im kühlen Keller über Monate.'
    ],
    probier:
        'Schau in dieser Woche in den Saisonkalender und such dir eine Sorte aus, die du lange nicht gegessen hast. Schneide sie klein, mische sie mit etwas Öl und Salz und backe sie bei 200 Grad etwa eine halbe Stunde.',
    achtung:
        'Nimmst du Blutverdünner wie Phenprocoumon, sprich mit deinem Arzt, bevor du plötzlich viel mehr grünes Blattgemüse oder Kohl isst.',
    bild: AktenBild(
        datei: 'heilkunde/e_gemuese_jahreszeit.webp',
        breite: 960,
        hoehe: 640,
        text: 'Gemüse auf dem Wochenmarkt in Münster',
        herkunft: 'Dietmar Rabich, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:M%C3%BCnster,_Wochenmarkt_--_2017_--_2333.jpg'),
  ),
  ErnaehrungThema(
    id: 'vollkorn',
    name: 'Vollkorn',
    kurz: 'Das ganze Korn macht länger satt und tut dem Darm gut.',
    text: [
      'Ein Getreidekorn hat drei Teile: die Schale, den Keimling und den weißen Mehlkörper. Für helles Mehl bleibt fast nur der Mehlkörper übrig. Im vollen Korn stecken dagegen auch Ballaststoffe, Vitamine der B-Gruppe, Eisen und Magnesium. Große Langzeitstudien zeigen, dass Menschen mit viel Vollkorn im Schnitt seltener an Herzkrankheiten, Darmkrebs und Altersdiabetes erkranken.',
      'Dunkles Brot ist nicht automatisch Vollkornbrot, denn manchmal färbt nur Malz den Teig. Achte auf das Wort Vollkorn im Namen. Wenn du bisher wenig davon isst, steigere dich über einige Wochen. Dein Darm braucht etwas Zeit und genug zu trinken, sonst gibt es Blähungen.'
    ],
    probier:
        'Rühre abends fünf Esslöffel Haferflocken mit Milch oder Wasser an und stell sie kalt. Morgens gibst du einen geriebenen Apfel und ein paar Nüsse dazu. Das Frühstück ist fertig und hält bis zum Mittag.',
    achtung:
        'Bei Zöliakie darfst du Weizen, Dinkel, Roggen und Gerste nicht essen. Hirse, Buchweizen und Reis sind gute Alternativen.',
    bild: AktenBild(
        datei: 'heilkunde/e_vollkorn.webp',
        breite: 960,
        hoehe: 708,
        text: 'Pieter Bruegel der Ältere, „Die Kornernte“, 1565',
        herkunft: 'Pieter Bruegel the Elder, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:The_Harvesters.jpg'),
  ),
  ErnaehrungThema(
    id: 'huelsenfruechte',
    name: 'Hülsenfrüchte',
    kurz: 'Linsen, Bohnen und Erbsen liefern viel Eiweiß für wenig Geld.',
    text: [
      'Schon vor Jahrtausenden bauten Menschen im Nahen Osten Linsen und Erbsen an. Sie enthalten viel pflanzliches Eiweiß, Ballaststoffe, Eisen und Folsäure. Zusammen mit Brot, Reis oder Nudeln ergänzen sich die Eiweiße besonders gut. Darum gibt es in so vielen Ländern Gerichte wie Reis mit Bohnen oder Linsen mit Spätzle.',
      'Auch der Boden freut sich. An den Wurzeln leben Bakterien, die Stickstoff aus der Luft binden und die Erde fruchtbar machen. Rote Linsen sind in einer Viertelstunde gar und ideal für den Anfang. Getrocknete Bohnen weichst du über Nacht ein. Gieß das Einweichwasser weg, dann vertragen viele Menschen sie besser.'
    ],
    probier:
        'Koche 200 Gramm rote Linsen mit einer Dose Tomaten, einem halben Liter Wasser, Zwiebel und etwas Kreuzkümmel fünfzehn Minuten. Schmecke mit Salz und einem Spritzer Zitrone ab. Das reicht für drei Teller Suppe.',
    achtung:
        'Rohe Bohnen sind giftig. Koche sie mindestens zehn Minuten sprudelnd und danach weiter, bis sie weich sind. Bei Gicht sprich mit deinem Arzt über die Menge.',
    bild: AktenBild(
        datei: 'heilkunde/e_huelsenfruechte.webp',
        breite: 960,
        hoehe: 807,
        text: 'Annibale Carracci, „Der Bohnenesser“, um 1585',
        herkunft: 'Annibale Carracci, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Annibale_Carracci_-_The_Beaneater_-_WGA04408.jpg'),
  ),
  ErnaehrungThema(
    id: 'sauerkraut',
    name: 'Sauerkraut selbst machen',
    kurz:
        'Aus Weißkohl und Salz wird mit Geduld ein haltbares, lebendiges Gemüse.',
    text: [
      'Auf jedem Kohlblatt sitzen winzige Milchsäurebakterien. Gibst du Salz dazu und hältst die Luft fern, vermehren sie sich und machen das Kraut sauer. Die Säure schützt es vor dem Verderben. So kamen Familien früher durch den Winter. Auf langen Seereisen nahm der Kapitän James Cook Sauerkraut mit, um seine Mannschaft vor der Mangelkrankheit Skorbut zu schützen.',
      'Rohes Sauerkraut enthält noch lebende Bakterien, gekochtes nicht mehr. Beides liefert Ballaststoffe und etwas Vitamin C. Wie es auf den Bauch wirkt, ist von Mensch zu Mensch verschieden. Beginne mit einer kleinen Gabel voll am Tag und beobachte, wie es dir bekommt.'
    ],
    probier:
        'Hoble ein Kilo Weißkohl fein, knete ihn mit 20 Gramm Salz, bis viel Saft austritt, und drücke ihn fest in ein sauberes Glas. Der Saft muss alles bedecken. Leg den Deckel nur locker auf und lass es eine Woche bei Zimmertemperatur stehen, danach drei Wochen kühl.',
    achtung:
        'Riecht es faulig oder siehst du Schimmel, wirf alles weg. Wer Histamin schlecht verträgt oder auf Salz achten muss, isst wenig oder gar nichts davon.',
    bild: AktenBild(
        datei: 'heilkunde/e_sauerkraut.webp',
        breite: 960,
        hoehe: 640,
        text: 'Selbst gemachtes Sauerkraut',
        herkunft: 'Eugene Zelenko, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Belarusian-Russian_Sauerkraut-1.jpg'),
  ),
  ErnaehrungThema(
    id: 'joghurt_kefir',
    name: 'Joghurt und Kefir',
    kurz: 'Gesäuerte Milch ist mild, sättigend und oft leichter zu vertragen.',
    text: [
      'Hirtenvölker entdeckten früh, dass warme Milch dick und sauer wird und sich dann länger hält. Bei Joghurt sind Milchsäurebakterien am Werk, bei Kefir kommen Hefen dazu. Deshalb prickelt er ein wenig. Beide liefern Eiweiß und Kalzium für Knochen und Muskeln. Ein Teil des Milchzuckers ist schon abgebaut, darum bekommen sie manchen Menschen besser als Milch.',
      'Nimm am besten Naturjoghurt ohne Zucker und süße ihn mit Obst. In fertigem Fruchtjoghurt steckt oft erstaunlich viel Zucker und nur wenig Frucht. Auch aus Soja oder Hafer gibt es gesäuerte Sorten. Achte beim Einkauf darauf, dass ihnen Kalzium zugesetzt ist.'
    ],
    probier:
        'Erwärme einen Liter haltbare Milch auf etwa 42 Grad und rühre zwei Esslöffel frischen Naturjoghurt hinein. Fülle alles in saubere Gläser und halte sie acht Stunden warm, zum Beispiel im Backofen bei eingeschaltetem Licht. Danach gut kühlen.',
    achtung:
        'Schwangere und kleine Kinder essen keine Erzeugnisse aus Rohmilch. Einige Antibiotika und Schilddrüsenmittel brauchen Abstand zu Milchprodukten, frag in der Apotheke nach.',
    bild: AktenBild(
        datei: 'heilkunde/e_joghurt_kefir.webp',
        breite: 960,
        hoehe: 1076,
        text: 'Jan Vermeer, „Das Milchmädchen“, um 1660',
        herkunft: 'Johannes Vermeer, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Johannes_Vermeer_-_Het_melkmeisje_-_Google_Art_Project.jpg'),
  ),
  ErnaehrungThema(
    id: 'nuesse_samen',
    name: 'Nüsse und Samen',
    kurz: 'Eine kleine Handvoll am Tag steckt voller guter Fette.',
    text: [
      'Wer durch den Herbstwald geht, findet Haselnüsse und mit etwas Glück Walnüsse. In ihnen liegt die ganze Kraft für einen neuen Baum. Sie enthalten ungesättigte Fette, Eiweiß, Magnesium und Vitamin E. Studien zeigen, dass Menschen, die regelmäßig Nüsse essen, im Schnitt ein gesünderes Herz haben. Eine Handvoll am Tag, etwa 25 Gramm, gilt als gutes Maß.',
      'Samen können das genauso gut. Kürbiskerne, Sonnenblumenkerne und Leinsamen wachsen bei uns und kosten wenig. Geschroteten Leinsamen kannst du ins Müsli rühren, er liefert Ballaststoffe und wertvolle Fettsäuren. Kaufe Nüsse am besten ungesalzen und bewahre sie kühl, trocken und dunkel auf. Schmecken sie bitter oder ranzig, gehören sie in den Abfall.'
    ],
    probier:
        'Röste zwei Handvoll Kürbis- und Sonnenblumenkerne ohne Fett in der Pfanne, bis sie duften. Lass sie abkühlen und fülle sie in ein Schraubglas. Streue jeden Tag einen Löffel davon über Suppe, Salat oder Brot.',
    achtung:
        'Nussallergien können lebensgefährlich sein. Kinder unter fünf Jahren bekommen keine ganzen Nüsse, weil sie sich daran verschlucken können.',
    bild: AktenBild(
        datei: 'heilkunde/e_nuesse_samen.webp',
        breite: 960,
        hoehe: 640,
        text: 'Verschiedene Nüsse in der Schale',
        herkunft: 'Baileynorwood, CC0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Pecans,_hazelnuts,_walnuts,_almonds,_Brazil_nuts_on_a_table_with_logs_3.jpg'),
  ),
  ErnaehrungThema(
    id: 'oele',
    name: 'Gute Öle',
    kurz:
        'Pflanzenöle liefern Fette, die dein Körper nicht selbst herstellen kann.',
    text: [
      'Fett macht nicht nur satt, es hilft auch, Vitamine aus dem Gemüse aufzunehmen. Rapsöl, Walnussöl und Leinöl liefern eine Fettsäure, die der Körper nicht selbst bilden kann. Olivenöl gehört seit der Antike zur Küche rund ums Mittelmeer. Ein bis zwei Esslöffel gutes Öl am Tag reichen den meisten Menschen aus.',
      'Nicht jedes Öl verträgt Hitze. Leinöl und andere kalt gepresste Öle mit empfindlichen Fetten gehören in die kalte Küche. Zum Braten nimmst du raffiniertes Rapsöl oder ein dafür ausgewiesenes Öl. Fängt es in der Pfanne an zu rauchen, ist es zu heiß und bildet schädliche Stoffe. Dann gieß es weg und beginne neu.'
    ],
    probier:
        'Verrühre 250 Gramm Magerquark mit etwas Milch, Salz und frischem Schnittlauch. Gib einen Esslöffel Leinöl darüber und iss dazu Pellkartoffeln. Dieses einfache Gericht ist in der Lausitz seit Langem zu Hause.',
    achtung:
        'Leinöl wird schnell ranzig. Kaufe kleine Flaschen, lagere sie im Kühlschrank und brauche sie innerhalb weniger Wochen auf.',
    bild: AktenBild(
        datei: 'heilkunde/e_oele.webp',
        breite: 960,
        hoehe: 960,
        text: 'Olivenöl',
        herkunft: 'margenauer, CC0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Bottle_of_olive_oil.jpg'),
  ),
  ErnaehrungThema(
    id: 'wasser_tee',
    name: 'Wasser und Kräutertee',
    kurz: 'Trinken ist die einfachste gute Gewohnheit überhaupt.',
    text: [
      'Dein Körper besteht zu mehr als der Hälfte aus Wasser. Er verliert jeden Tag etwas davon, beim Atmen, Schwitzen und auf der Toilette. Für die meisten Erwachsenen sind etwa eineinhalb Liter Getränke am Tag ein guter Richtwert. Bei Hitze, Sport oder Fieber darf es mehr sein. Leitungswasser ist in Deutschland streng geprüft und kostet fast nichts.',
      'Kräutertee bringt Abwechslung. Pfefferminze, Melisse, Hagebutte und Lindenblüte schmecken auch kalt. Wechsle ruhig zwischen den Sorten, dann trinkst du nie wochenlang nur ein einziges Kraut. Ältere Menschen spüren Durst oft weniger. Für sie ist eine gefüllte Karaffe auf dem Tisch eine freundliche Erinnerung.'
    ],
    probier:
        'Stell morgens einen Krug mit einem Liter Wasser bereit und gib ein paar Minzblätter oder Gurkenscheiben hinein. Am Nachmittag soll er leer sein. So siehst du ganz ohne Zählen, ob du genug trinkst.',
    achtung:
        'Bei Herzschwäche oder Nierenkrankheit kann zu viel Flüssigkeit schaden. Dann gilt die Menge, die dein Arzt dir nennt. Babys bekommen Kräutertee nur nach Rücksprache.',
    bild: AktenBild(
        datei: 'heilkunde/e_wasser_tee.webp',
        breite: 960,
        hoehe: 960,
        text: 'Eine Tasse Kräutertee',
        herkunft: 'PagesAndPathsPH, CC0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Herbal_Tea_03.jpg'),
  ),
  ErnaehrungThema(
    id: 'gewuerze',
    name: 'Gewürze',
    kurz: 'Mit Kümmel, Ingwer und Kräutern brauchst du weniger Salz.',
    text: [
      'Für Pfeffer und Zimt fuhren Schiffe einst um die halbe Welt. Heute stehen die Schätze in jedem Küchenregal. Gewürze geben Geschmack, ohne dass du viel Salz brauchst. Viele regen Speichel und Verdauung an. Kümmel im Kohl und Fenchelsamen im Brot sind alte Küchenkniffe, die schwere Speisen bekömmlicher machen sollen.',
      'Am meisten Duft bekommst du, wenn du ganze Samen frisch zerstößt. Harte Gewürze wie Kümmel oder Lorbeer dürfen mitkochen, zarte Kräuter kommen erst zum Schluss hinein. Lagere alles dunkel und trocken und nicht direkt über dem Herd. Fertige Mischungen bestehen oft zum großen Teil aus Salz, also schau auf die Zutatenliste.'
    ],
    probier:
        'Mische je einen Teelöffel Kümmel, Koriandersamen und Fenchelsamen und röste sie kurz in der trockenen Pfanne. Zerstoße sie im Mörser. Streue die Mischung über Ofengemüse oder Kartoffeln und lass das Salz erst einmal weg.',
    achtung:
        'Der billige Cassia-Zimt enthält Cumarin, das in größeren Mengen der Leber schadet. Wer viel Zimt isst, nimmt besser Ceylon-Zimt. Hoch dosierte Kapseln sind kein Küchengewürz.',
    bild: AktenBild(
        datei: 'heilkunde/e_gewuerze.webp',
        breite: 960,
        hoehe: 1076,
        text: 'Mörser und frische Gewürze',
        herkunft: 'Mohamed Shadhir, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Spices,_ponding_bowls_and_plunger.jpg'),
  ),
  ErnaehrungThema(
    id: 'wildkraeuter',
    name: 'Wildkräuter in der Küche',
    kurz: 'Brennnessel, Giersch und Löwenzahn wachsen oft direkt vor der Tür.',
    text: [
      'Wenn im März das erste Grün durchs Laub kommt, beginnt die Zeit der Wildkräuter. Für unsere Vorfahren waren sie nach dem langen Winter das erste frische Gemüse. Junge Brennnesseln schmecken wie Spinat, Löwenzahn bringt eine herbe Note in den Salat, und Gänseblümchen schmücken jedes Butterbrot. Viele Wildkräuter enthalten mehr Vitamine und Mineralstoffe als gezüchteter Salat.',
      'Sammle nur, was du ganz sicher erkennst, und nimm nie mehr als einen kleinen Teil. Meide Straßenränder, gespritzte Felder und Wege, auf denen viele Hunde laufen. In Naturschutzgebieten ist das Pflücken verboten. Wasche alles gründlich und gare es, wenn du in einer Gegend mit Fuchsbandwurm lebst. Am schönsten lernst du bei einer geführten Kräuterwanderung.'
    ],
    probier:
        'Pflücke mit Handschuhen zwei Hände voll junger Brennnesselspitzen und wasche sie. Dünste sie mit einer Zwiebel in etwas Butter, gib zwei gekochte Kartoffeln und einen halben Liter Brühe dazu und püriere alles zu einer grünen Suppe.',
    achtung:
        'Bärlauch wird leicht mit Maiglöckchen, Herbstzeitlose und Aronstab verwechselt. Diese Pflanzen sind giftig, zwei davon lebensgefährlich. Der Geruch an den Fingern ist kein sicheres Zeichen. Im Zweifel lass die Pflanze stehen.',
    bild: AktenBild(
        datei: 'heilkunde/e_wildkraeuter.webp',
        breite: 960,
        hoehe: 640,
        text: 'Suppe aus jungen Brennnesseln',
        herkunft: 'Abuluntu, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Abuluntu_nettle_soup.jpg'),
  ),
  ErnaehrungThema(
    id: 'obst',
    name: 'Obst',
    kurz: 'Zwei Hände voll am Tag bringen Farbe, Frische und Vitamine.',
    text: [
      'Der Apfel vom Baum nebenan braucht keinen Vergleich mit fernen Früchten zu scheuen. Viele wertvolle Stoffe sitzen direkt unter der Schale. Deshalb wasche ihn gut und iss ihn am besten ganz. Beeren enthalten besonders viele Farbstoffe, die Pflanzen vor Sonne und Schädlingen schützen. Zwei Portionen Obst am Tag gelten als gutes Maß.',
      'Saft ist kein voller Ersatz. Ihm fehlen die Ballaststoffe, und ein Glas enthält den Zucker mehrerer Früchte. Auch pürierte Getränke rutschen schneller hinunter als ein Stück Obst zum Kauen. Im Winter sind tiefgekühlte Beeren eine gute Wahl, denn sie werden reif geerntet und rasch eingefroren.'
    ],
    probier:
        'Schneide zwei Äpfel in Spalten und lass sie mit etwas Wasser und einer Prise Zimt zehn Minuten leise dünsten. Das schmeckt warm mit Naturjoghurt und ersetzt an kalten Tagen den süßen Nachtisch.',
    achtung:
        'Grapefruit kann die Wirkung vieler Medikamente stark verändern. Frag in der Apotheke nach, wenn du regelmäßig etwas einnimmst.',
    bild: AktenBild(
        datei: 'heilkunde/e_obst.webp',
        breite: 960,
        hoehe: 720,
        text: 'Frisch gepflückte Äpfel',
        herkunft: 'Oxfordian Kissuth, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Apples_in_a_basket.jpg'),
  ),
  ErnaehrungThema(
    id: 'weniger_zucker',
    name: 'Weniger Zucker',
    kurz: 'Dein Geschmack gewöhnt sich in wenigen Wochen an weniger Süße.',
    text: [
      'Früher war Zucker ein teures Gewürz, heute steckt er in Brot, Wurst, Soßen und Getränken. Zu viel davon schadet den Zähnen und begünstigt Übergewicht. Die Weltgesundheitsorganisation rät, dass höchstens ein Zehntel der täglichen Energie aus zugesetztem Zucker, Honig, Sirup und Säften kommt. Bei Erwachsenen sind das etwa 50 Gramm.',
      'Am leichtesten gelingt es bei den Getränken. Ein großes Glas Limonade kann schon über 30 Gramm enthalten. Verdünne sie Schritt für Schritt mit Wasser. Auf Verpackungen verbirgt sich Zucker hinter Wörtern wie Glukosesirup, Dextrose oder Maltose. Du musst auf nichts ganz verzichten. Ein Stück Kuchen am Sonntag, mit Freude gegessen, hat seinen Platz.'
    ],
    probier:
        'Nimm eine Woche lang in Kaffee oder Tee nur noch die Hälfte deines gewohnten Zuckers. In der zweiten Woche halbierst du noch einmal. Die meisten Menschen schmecken danach erst, wie süß vieles vorher war.',
    achtung:
        'Spritzt du Insulin oder nimmst Tabletten gegen Diabetes, ändere deine Ernährung nur zusammen mit deinem Arzt, sonst droht Unterzuckerung.',
    bild: AktenBild(
        datei: 'heilkunde/e_weniger_zucker.webp',
        breite: 960,
        hoehe: 640,
        text: 'Würfelzucker',
        herkunft: 'Dietmar Rabich, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:W%C3%BCrfelzucker_--_2018_--_3582.jpg'),
  ),
  ErnaehrungThema(
    id: 'essen_in_ruhe',
    name: 'Essen in Ruhe',
    kurz: 'Wie du isst, zählt fast so viel wie das, was auf dem Teller liegt.',
    text: [
      'Zwischen Bildschirm und Termin ist das Brötchen weg, bevor du es geschmeckt hast. Dein Körper braucht ungefähr zwanzig Minuten, bis er Sättigung meldet. Wer schnell isst, merkt deshalb oft zu spät, dass es genug war. Gründliches Kauen nimmt dem Magen Arbeit ab, denn die Verdauung beginnt schon im Mund.',
      'In vielen Kulturen beginnt das Essen mit einem Dank oder einem Moment der Stille. Das muss nicht religiös sein. Ein Atemzug vor dem ersten Bissen genügt. Gemeinsame Mahlzeiten tun auch der Seele gut, weil man erzählt und zuhört. Iss, wenn du hungrig bist, und hör auf, wenn du angenehm satt bist.'
    ],
    probier:
        'Iss heute eine Mahlzeit ohne Telefon und Fernseher. Leg nach jedem dritten Bissen das Besteck hin und achte auf Geschmack, Duft und Wärme. Nimm dir zwanzig Minuten Zeit und beobachte, wann du satt bist.',
    achtung:
        'Wenn Essen dir ständig Angst macht oder du heimlich hungerst oder erbrichst, hol dir bitte früh Hilfe in einer Arztpraxis oder Beratungsstelle.',
    bild: AktenBild(
        datei: 'heilkunde/e_essen_in_ruhe.webp',
        breite: 960,
        hoehe: 732,
        text: 'Vincent van Gogh, „Die Kartoffelesser“, 1885',
        herkunft: 'Vincent van Gogh, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Vincent_van_Gogh_-_The_potato_eaters_-_Google_Art_Project.jpg'),
  ),
  ErnaehrungThema(
    id: 'vorraete',
    name: 'Vorräte ohne Abfall',
    kurz: 'Gut gelagert hält vieles länger, als du denkst.',
    text: [
      'In deutschen Haushalten landen jedes Jahr pro Person rund 75 Kilogramm Lebensmittel im Abfall. Großmutters Speisekammer zeigt, dass es anders geht. Kartoffeln mögen es dunkel und kühl, Brot liegt gut im Kasten, Tomaten gehören nicht in den Kühlschrank. Äpfel lagerst du getrennt, weil ihr Reifegas anderes Obst schneller altern lässt.',
      'Das Mindesthaltbarkeitsdatum ist kein Wegwerfdatum. Schau, riech und probier ein wenig, dann entscheide. Anders ist es beim Verbrauchsdatum auf Hackfleisch oder frischem Fisch, danach gehört die Ware in den Müll. Stell Neues immer nach hinten und Älteres nach vorn. Reste vom Mittag schmecken am nächsten Tag als Suppe, Auflauf oder Salat.'
    ],
    probier:
        'Bestimme einen festen Resteabend in der Woche. Nimm alles, was weg muss, brate es mit Zwiebeln an und gib zwei verquirlte Eier oder gekochte Nudeln dazu. Schreib danach auf, was du wirklich einkaufen musst.',
    achtung:
        'Verschimmeltes Brot, Obstmus und Joghurt wirfst du ganz weg, denn die Gifte sind nicht sichtbar. Grüne oder stark keimende Kartoffeln isst du nicht mehr.',
    bild: AktenBild(
        datei: 'heilkunde/e_vorraete.webp',
        breite: 960,
        hoehe: 643,
        text: 'Eingemachtes im Glas',
        herkunft: 'Karen and Brad Emerson, CC BY 2.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Lemon_ginger_pear_preserves_(29422396751).jpg'),
  ),
];

/// What is in season here, by month.
const Map<int, List<String>> saisonKalender = {
  1: [
    'Grünkohl',
    'Rosenkohl',
    'Feldsalat',
    'Lauch',
    'Pastinaken',
    'Schwarzwurzeln',
    'Möhren',
    'Rote Bete',
    'Weißkohl',
    'Chicorée',
    'Äpfel'
  ],
  2: [
    'Grünkohl',
    'Rosenkohl',
    'Feldsalat',
    'Lauch',
    'Pastinaken',
    'Möhren',
    'Knollensellerie',
    'Rotkohl',
    'Chicorée',
    'Kartoffeln',
    'Äpfel'
  ],
  3: [
    'Lauch',
    'Feldsalat',
    'Pastinaken',
    'Möhren',
    'Rote Bete',
    'Wirsing',
    'Knollensellerie',
    'Bärlauch',
    'Chicorée',
    'Äpfel'
  ],
  4: [
    'Rhabarber',
    'Spinat',
    'Bärlauch',
    'Radieschen',
    'Lauch',
    'Möhren',
    'Rote Bete',
    'Spargel',
    'Äpfel'
  ],
  5: [
    'Spargel',
    'Rhabarber',
    'Spinat',
    'Radieschen',
    'Kopfsalat',
    'Kohlrabi',
    'Mangold',
    'Frühlingszwiebeln',
    'Rucola',
    'Erdbeeren'
  ],
  6: [
    'Erdbeeren',
    'Spargel',
    'Rhabarber',
    'Erbsen',
    'Kohlrabi',
    'Blumenkohl',
    'Brokkoli',
    'Fenchel',
    'Kopfsalat',
    'Mangold',
    'Kirschen',
    'Johannisbeeren'
  ],
  7: [
    'Himbeeren',
    'Johannisbeeren',
    'Kirschen',
    'Stachelbeeren',
    'Heidelbeeren',
    'Gurken',
    'Zucchini',
    'Buschbohnen',
    'Tomaten',
    'Erbsen',
    'Fenchel',
    'Frühkartoffeln'
  ],
  8: [
    'Tomaten',
    'Gurken',
    'Zucchini',
    'Paprika',
    'Zuckermais',
    'Buschbohnen',
    'Auberginen',
    'Brombeeren',
    'Heidelbeeren',
    'Pflaumen',
    'Mirabellen',
    'Birnen'
  ],
  9: [
    'Pflaumen',
    'Äpfel',
    'Birnen',
    'Weintrauben',
    'Kürbis',
    'Zuckermais',
    'Tomaten',
    'Brokkoli',
    'Spinat',
    'Kartoffeln',
    'Zwiebeln',
    'Stangensellerie'
  ],
  10: [
    'Äpfel',
    'Birnen',
    'Quitten',
    'Weintrauben',
    'Kürbis',
    'Rote Bete',
    'Möhren',
    'Weißkohl',
    'Rotkohl',
    'Feldsalat',
    'Knollensellerie',
    'Fenchel'
  ],
  11: [
    'Grünkohl',
    'Rosenkohl',
    'Feldsalat',
    'Lauch',
    'Pastinaken',
    'Schwarzwurzeln',
    'Wirsing',
    'Kürbis',
    'Topinambur',
    'Steckrüben',
    'Äpfel',
    'Birnen'
  ],
  12: [
    'Grünkohl',
    'Rosenkohl',
    'Feldsalat',
    'Lauch',
    'Rotkohl',
    'Wirsing',
    'Schwarzwurzeln',
    'Steckrüben',
    'Möhren',
    'Kürbis',
    'Chicorée',
    'Äpfel'
  ],
};
