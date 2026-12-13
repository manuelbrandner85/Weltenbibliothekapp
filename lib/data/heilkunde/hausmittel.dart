// Home remedies, and when a doctor is the right address.

import 'heilkunde_modell.dart';

const List<HausmittelThema> hausmittelThemen = [
  HausmittelThema(
    id: 'erkaeltung',
    name: 'Erkältung',
    kurz:
        'Meist stecken Viren dahinter, und nach ein bis zwei Wochen ist es überstanden. Hausmittel machen diese Zeit angenehmer.',
    mittel: [
      Hausmittel(
          'Lindenblütentee',
          'Übergieße zwei Teelöffel Lindenblüten mit einer Tasse kochendem Wasser. Lass den Tee zugedeckt zehn Minuten ziehen und gieße ihn ab. Trinke ihn warm in kleinen Schlucken und ruh dich danach zugedeckt aus. Zwei bis drei Tassen am Tag sind üblich.',
          'Bei einer Herzkrankheit oder hohem Fieber sprich vor einer Schwitzkur mit deinem Arzt.'),
      Hausmittel(
          'Warme Hühnersuppe',
          'Koche ein Suppenhuhn mit Möhren, Lauch, Sellerie und etwas Salz etwa zwei Stunden lang leise durch. Iss die Brühe heiß, aber nicht kochend, gern mit Nudeln und klein geschnittenem Gemüse. Ohne Fleisch geht es genauso mit einer kräftigen Gemüsebrühe.',
          'Bei Herzschwäche oder Nierenkrankheit kläre ab, wie viel Salz und Flüssigkeit dir guttun.'),
      Hausmittel(
          'Ansteigendes Fußbad',
          'Stell die Füße in eine Wanne mit angenehm warmem Wasser von etwa 33 Grad. Gieße über eine Viertelstunde langsam wärmeres Wasser nach, bis ungefähr 39 Grad erreicht sind. Trockne die Füße gut ab, zieh Wollsocken an und leg dich hin.',
          'Nicht bei Fieber, Krampfadern, Venenentzündung, offenen Stellen oder Gefühlsstörungen an den Füßen.'),
      Hausmittel(
          'Viel Ruhe und feuchte Luft',
          'Leg dich früher schlafen und streiche Sport für ein paar Tage ganz. Lüfte mehrmals am Tag kurz und kräftig durch und heize das Schlafzimmer nur mäßig. Ein feuchtes Tuch im Raum hilft gegen trockene Luft. Trinke dazu regelmäßig Wasser oder Tee.',
          'Mit Sport warte, bis du dich wirklich gesund fühlst, denn Infekte können in seltenen Fällen aufs Herz gehen.')
    ],
    pflanzen: ['linde', 'holunder', 'thymian', 'hagebutte', 'ingwer'],
    arzt:
        'Geh zum Arzt, wenn du nach zehn Tagen noch keine Besserung spürst.\n\nLass dich untersuchen, wenn das Fieber länger als drei Tage über 39 Grad bleibt.\n\nKommen Atemnot, starke Ohrenschmerzen oder Schmerzen in der Brust dazu, such noch am selben Tag Hilfe.\n\nWird es nach einer Besserung plötzlich wieder schlimmer, melde dich innerhalb eines Tages in der Praxis.\n\nSchwangere, sehr alte Menschen und chronisch Kranke fragen besser schon am ersten oder zweiten Tag nach.',
    notruf:
        'Bei schwerer Atemnot, blauen Lippen oder Verwirrtheit ruf sofort die 112.',
  ),
  HausmittelThema(
    id: 'husten',
    name: 'Husten',
    kurz:
        'Husten reinigt die Atemwege und darf deshalb ein wenig dauern. Trockener Reizhusten braucht eher Schutz, festsitzender Schleim eher Flüssigkeit und Wärme.',
    mittel: [
      Hausmittel(
          'Thymiantee',
          'Übergieße einen Teelöffel getrockneten Thymian mit einer Tasse heißem Wasser und decke sie zu. Nach zehn Minuten gießt du den Tee ab. Trinke bis zu drei Tassen am Tag, am besten frisch aufgebrüht und gut warm.',
          'Nicht bei einer Allergie gegen Lippenblütler wie Thymian oder Oregano. In der Schwangerschaft vorher nachfragen.'),
      Hausmittel(
          'Zwiebelsaft',
          'Schneide eine Zwiebel klein und vermische sie in einem Schraubglas mit zwei Esslöffeln Zucker oder Honig. Stell das Glas einige Stunden in den Kühlschrank, bis sich Saft gebildet hat. Nimm davon mehrmals täglich einen Teelöffel und setze ihn jeden Tag frisch an.',
          'Kinder unter einem Jahr dürfen niemals Honig bekommen, auch nicht in kleinen Mengen. Es droht eine gefährliche Vergiftung durch Bakterien.'),
      Hausmittel(
          'Kalter Auszug aus Eibischwurzel',
          'Übergieße einen Teelöffel geschnittene Eibischwurzel mit einer Tasse kaltem, abgekochtem Wasser. Rühre in der nächsten halben Stunde ab und zu um und gieße dann ab. Erwärme den Auszug nur leicht und trinke ihn schluckweise. Er legt sich wie ein Film auf den gereizten Hals.',
          'Nimm Medikamente mindestens eine Stunde davor oder danach, denn der Schleim kann ihre Aufnahme verzögern.'),
      Hausmittel(
          'Ein Löffel Honig vor dem Schlafen',
          'Lass abends einen Teelöffel Honig langsam im Mund zergehen oder rühre ihn in lauwarmen Tee. Der Honig legt sich weich auf die gereizte Schleimhaut. Viele Menschen husten danach ruhiger. Putz dir anschließend noch die Zähne.',
          'Niemals für Kinder unter einem Jahr. Bei Diabetes rechne den Zucker mit ein.')
    ],
    pflanzen: [
      'thymian',
      'spitzwegerich',
      'efeu',
      'eibisch',
      'malve',
      'islaendisch_moos',
      'schluesselblume'
    ],
    arzt:
        'Dauert der Husten länger als drei Wochen, lass die Ursache klären.\n\nGeh noch am selben Tag zum Arzt, wenn du Blut hustest.\n\nSuch innerhalb eines Tages Hilfe, wenn hohes Fieber, Schüttelfrost oder Schmerzen beim Atmen dazukommen.\n\nBabys unter sechs Monaten mit Husten gehören noch am selben Tag in die Kinderarztpraxis.\n\nWer Asthma oder eine Lungenkrankheit hat und stärker hustet als sonst, meldet sich nach spätestens ein bis zwei Tagen.',
    notruf:
        'Bei Atemnot, blauen Lippen oder wenn jemand sich verschluckt hat und keine Luft bekommt, ruf sofort die 112.',
  ),
  HausmittelThema(
    id: 'halsschmerzen',
    name: 'Halsschmerzen',
    kurz:
        'Ein rauer, schmerzender Hals kündigt oft eine Erkältung an. Feuchtigkeit, Wärme und Schonung tun ihm gut.',
    mittel: [
      Hausmittel(
          'Gurgeln mit Salbeitee',
          'Übergieße zwei Teelöffel Salbeiblätter mit einer Tasse kochendem Wasser und lass sie zugedeckt zehn Minuten ziehen. Gieße ab und lass den Tee lauwarm werden. Gurgle damit mehrmals täglich etwa eine halbe Minute und spuck ihn wieder aus.',
          'In Schwangerschaft und Stillzeit nimm lieber Kamille oder Salzwasser. Kleine Kinder können noch nicht sicher gurgeln.'),
      Hausmittel(
          'Gurgeln mit Salzwasser',
          'Löse einen viertel Teelöffel Salz in einem Glas lauwarmem Wasser auf. Nimm einen Schluck, leg den Kopf in den Nacken und gurgle eine halbe Minute. Spuck das Wasser danach aus. Du kannst das alle paar Stunden wiederholen.',
          'Das Salzwasser bitte nicht schlucken.'),
      Hausmittel(
          'Warmer Halswickel',
          'Tauche ein Baumwolltuch in gut warmes Wasser und wringe es kräftig aus. Prüfe die Wärme am Unterarm und leg das Tuch locker um den Hals. Wickle einen Wollschal darüber. Nimm alles ab, sobald der Wickel abkühlt, und halte den Hals danach warm.',
          'Nicht bei Fieber und nicht, wenn dir Wärme unangenehm ist. Der Wickel darf die Atmung nie einengen.'),
      Hausmittel(
          'Isländisch Moos zum Lutschen',
          'Lutsche mehrmals am Tag eine Pastille mit Isländisch Moos aus der Apotheke, ganz langsam und ohne zu kauen. Die Schleimstoffe legen sich über die gereizte Haut im Rachen. Trinke danach einige Minuten nichts, damit der Schutz haften bleibt.',
          'Kleine Kinder können sich an Pastillen verschlucken. Für sie ist ein lauwarmer Tee besser geeignet.')
    ],
    pflanzen: ['salbei', 'islaendisch_moos', 'malve', 'eibisch', 'kamille'],
    arzt:
        'Werden die Schmerzen nach drei Tagen nicht besser, lass in den Hals schauen.\n\nGeh innerhalb eines Tages zum Arzt, wenn hohes Fieber oder weiße Beläge auf den Mandeln dazukommen.\n\nWenn du den Mund kaum öffnen kannst oder eine Seite stark anschwillt, brauchst du noch am selben Tag Hilfe.\n\nZeigt sich neben den Halsschmerzen ein roter Hautausschlag, melde dich am selben Tag.\n\nHeiserkeit, die länger als drei Wochen anhält, gehört zum Hals-Nasen-Ohren-Arzt.',
    notruf:
        'Wenn du nicht mehr schlucken kannst, dir Speichel aus dem Mund läuft oder das Atmen schwerfällt, ruf sofort die 112.',
  ),
  HausmittelThema(
    id: 'schnupfen',
    name: 'Schnupfen',
    kurz:
        'Die Nase ist zu, der Kopf fühlt sich schwer an. Salzwasser und feuchte Luft helfen dem Schleim beim Abfließen.',
    mittel: [
      Hausmittel(
          'Nasenspülung mit Salzwasser',
          'Löse ein Beutelchen Nasenspülsalz in der angegebenen Menge abgekochtem, lauwarmem Wasser. Beuge dich übers Waschbecken, atme durch den Mund und lass das Wasser durch ein Nasenloch hinein und durch das andere herauslaufen. Schnäuze danach nur ganz sanft.',
          'Nimm nur abgekochtes oder steriles Wasser und reinige die Kanne jedes Mal. Nicht bei Ohrenschmerzen oder häufigem Nasenbluten.'),
      Hausmittel(
          'Dampf mit Kamille',
          'Gib eine Handvoll Kamillenblüten in eine standfeste Schüssel und gieße heißes Wasser darüber. Warte einige Minuten, bis der Dampf nicht mehr brennend heiß ist. Beuge dich mit einem Handtuch über dem Kopf darüber und atme fünf bis zehn Minuten ruhig ein.',
          'Nicht für Kinder, denn es kommt leicht zu schlimmen Verbrühungen. Nicht bei Asthma oder einer Allergie gegen Korbblütler.'),
      Hausmittel(
          'Kopf hoch lagern',
          'Leg dir abends ein zweites Kissen unter, sodass Kopf und Oberkörper etwas höher liegen. So kann der Schleim besser abfließen. Trinke vor dem Schlafen noch eine Tasse warmen Holunderblütentee und lüfte das Zimmer einmal kräftig durch.',
          'Babys brauchen immer eine flache Unterlage ohne Kissen.')
    ],
    pflanzen: ['kamille', 'holunder', 'linde', 'schluesselblume', 'thymian'],
    arzt:
        'Nach zehn Tagen ohne Besserung lohnt sich ein Besuch in der Praxis.\n\nBei starken Schmerzen an Stirn oder Wangen und Fieber geh innerhalb von ein bis zwei Tagen hin.\n\nSchwillt die Haut um ein Auge an oder siehst du schlechter, brauchst du noch am selben Tag Hilfe.\n\nNasentropfen aus der Apotheke nimm höchstens sieben Tage und frag danach nach.\n\nEin Säugling, der wegen der verstopften Nase schlecht trinkt, soll noch am selben Tag untersucht werden.',
    notruf: '',
  ),
  HausmittelThema(
    id: 'fieber',
    name: 'Fieber',
    kurz:
        'Mit Fieber wehrt sich dein Körper gegen Krankheitserreger. Man muss es nicht immer senken, aber du solltest viel trinken und dich gut beobachten.',
    mittel: [
      Hausmittel(
          'Viel trinken',
          'Stell dir Wasser und ungesüßten Tee ans Bett und trinke jede Stunde ein paar Schlucke. Warme Getränke tun gut, solange du fröstelst, kühle, wenn dir heiß ist. Dunkler Urin ist ein Zeichen, dass du mehr trinken solltest.',
          'Bei Herzschwäche oder Nierenkrankheit frag nach, welche Trinkmenge für dich richtig ist.'),
      Hausmittel(
          'Lauwarme Wadenwickel',
          'Tauche zwei Baumwolltücher in lauwarmes Wasser, das nur wenig kühler ist als die Haut. Wringe sie aus und wickle sie um die Waden, darüber ein trockenes Tuch. Nimm sie nach etwa zehn Minuten ab. Du kannst das zwei- bis dreimal wiederholen.',
          'Nur, wenn Hände, Füße und Waden warm sind. Nicht bei Schüttelfrost und nicht bei Säuglingen. Nimm reines Wasser, ohne Essig oder Alkohol.'),
      Hausmittel(
          'Leicht zudecken und ruhen',
          'Bleib im Bett und trage dünne Kleidung aus Baumwolle. Nimm eine dicke Decke nur, solange du frierst, und wechsle danach zu einer leichten. Das Zimmer darf angenehm kühl sein. Miss zwei- bis dreimal am Tag und schreib die Werte auf.',
          'Lass Kinder und ältere Menschen mit Fieber nicht längere Zeit allein.'),
      Hausmittel(
          'Holunderblütentee',
          'Gieße eine Tasse kochendes Wasser über zwei Teelöffel getrocknete Holunderblüten. Lass sie zugedeckt zehn Minuten ziehen und gieße dann ab. Trinke den Tee warm und in Ruhe. In der Volksheilkunde nutzt man ihn von alters her, um leichter zu schwitzen.',
          'Verwende nur getrocknete Blüten. Rohe Beeren, Blätter und Rinde sind unverträglich und führen zu Erbrechen.')
    ],
    pflanzen: ['linde', 'holunder', 'hagebutte'],
    arzt:
        'Ein Baby unter drei Monaten muss schon ab 38 Grad sofort zum Arzt, auch nachts.\n\nBei Kindern unter zwei Jahren geh spätestens nach einem Tag Fieber in die Praxis, bei älteren nach drei Tagen.\n\nErwachsene lassen sich untersuchen, wenn das Fieber über 39 Grad steigt oder länger als drei Tage anhält.\n\nNach einer Reise in die Tropen brauchst du bei jedem Fieber noch am selben Tag ärztliche Hilfe.\n\nGib Kindern und Jugendlichen bei Fieber nie Mittel mit Acetylsalicylsäure und auch keinen Tee aus Weidenrinde oder Mädesüß, ohne vorher zu fragen.',
    notruf:
        'Bei steifem Nacken, Verwirrtheit, Krampfanfall, schwerer Atemnot oder dunklen Hautflecken, die beim Druck mit einem Glas nicht verblassen, ruf sofort die 112.',
  ),
  HausmittelThema(
    id: 'kopfschmerzen',
    name: 'Kopfschmerzen',
    kurz:
        'Oft stecken verspannte Schultern, zu wenig Schlaf oder zu wenig Wasser dahinter. Eine Pause ist meist der beste Anfang.',
    mittel: [
      Hausmittel(
          'Trinken und frische Luft',
          'Trinke langsam ein großes Glas Wasser und geh danach zwanzig Minuten draußen spazieren. Lass die Schultern sinken und atme ruhig in den Bauch. Lege das Telefon weg, denn auch müde Augen können Kopfschmerzen machen.',
          'Bei sehr heftigen Schmerzen leg dich lieber hin und geh nicht allein hinaus.'),
      Hausmittel(
          'Pfefferminzöl auf die Schläfen',
          'Nimm ein fertig verdünntes Pfefferminzöl aus der Apotheke, das für diesen Zweck gedacht ist. Tupfe eine kleine Menge auf Stirn und Schläfen und verreibe sie sanft. Halte Abstand zu den Augen und wasch dir danach gründlich die Hände.',
          'Niemals bei Säuglingen und Kleinkindern, denn Menthol kann bei ihnen einen Atemstillstand auslösen. Nicht bei Asthma oder auf verletzter Haut.'),
      Hausmittel(
          'Wärme für den Nacken',
          'Leg dir ein warmes Kirschkernkissen für fünfzehn Minuten in den Nacken. Schließ die Augen und lass den Unterkiefer locker hängen. Neige danach den Kopf langsam zu jeder Seite und halte die Dehnung jeweils drei ruhige Atemzüge lang.',
          'Prüfe die Wärme vorher am Unterarm. Bei Migräne empfinden viele Menschen Kühle als angenehmer.'),
      Hausmittel(
          'Kühles Tuch im dunklen Zimmer',
          'Zieh die Vorhänge zu und leg dich hin. Tränke einen Waschlappen mit kühlem Wasser, wringe ihn aus und leg ihn auf Stirn und Augen. Erneuere ihn, sobald er warm wird. Gönn dir eine halbe Stunde völlige Stille.',
          'Leg niemals Eis direkt auf die Haut.')
    ],
    pflanzen: ['pfefferminze', 'weide', 'maedesuess', 'lavendel'],
    arzt:
        'Hast du an mehr als zehn Tagen im Monat Kopfschmerzen oder nimmst so oft Schmerzmittel, sprich mit deinem Arzt.\n\nNach einem Sturz oder Schlag auf den Kopf geh bei Kopfschmerzen noch am selben Tag zum Arzt.\n\nSind die Schmerzen neu und du bist über fünfzig Jahre alt, lass dich innerhalb weniger Tage untersuchen.\n\nWerden die Schmerzen über Tage immer stärker oder wecken dich nachts, geh innerhalb von ein bis zwei Tagen hin.\n\nIn der zweiten Hälfte der Schwangerschaft gehören starke Kopfschmerzen noch am selben Tag abgeklärt.',
    notruf:
        'Bei einem schlagartigen, nie gekannten Kopfschmerz, Lähmung, Sprachstörung, Sehstörung, Krampfanfall oder Fieber mit steifem Nacken ruf sofort die 112.',
  ),
  HausmittelThema(
    id: 'einschlafen',
    name: 'Einschlafprobleme',
    kurz:
        'Schlaf lässt sich nicht erzwingen, aber gut vorbereiten. Feste Zeiten und ein ruhiger Abend helfen mehr als jeder Trick.',
    mittel: [
      Hausmittel(
          'Abendtee aus Melisse und Hopfen',
          'Mische zwei Teile Melissenblätter mit einem Teil Hopfenzapfen. Übergieße zwei Teelöffel davon mit einer Tasse heißem Wasser und lass sie zugedeckt zehn Minuten ziehen. Trinke den Tee etwa eine Stunde vor dem Schlafengehen.',
          'Der Tee kann müde machen, also fahr danach nicht mehr Auto. Nicht mit Schlafmitteln oder Alkohol verbinden. In Schwangerschaft und Stillzeit vorher fragen.'),
      Hausmittel(
          'Warmes Fußbad mit Lavendel',
          'Überbrühe eine Handvoll Lavendelblüten mit einem Liter heißem Wasser, lass sie zehn Minuten ziehen und gieße sie ab. Gib den Auszug in eine Wanne mit warmem Wasser. Bade die Füße eine Viertelstunde und zieh danach warme Socken an.',
          'Nicht bei Venenentzündung, offenen Stellen oder Gefühlsstörungen an den Füßen.'),
      Hausmittel(
          'Die Stunde ohne Bildschirm',
          'Schalte eine Stunde vor dem Schlafen Fernseher und Telefon aus und dimme das Licht. Lies etwas Ruhiges oder hör leise Musik. Schreib drei Gedanken auf, die dich beschäftigen, und leg den Zettel weg. Geh erst ins Bett, wenn du wirklich müde bist.',
          'Liegst du länger als zwanzig Minuten wach, steh lieber noch einmal kurz auf.'),
      Hausmittel(
          'Langer Atem',
          'Leg dich auf den Rücken und eine Hand auf den Bauch. Atme durch die Nase ein und zähle dabei bis vier, dann atme langsam aus und zähle bis sechs. Wiederhole das zehnmal. Das längere Ausatmen hilft dem Körper, zur Ruhe zu kommen.',
          'Wird dir dabei schwindlig, atme einfach wieder ganz normal.')
    ],
    pflanzen: ['baldrian', 'melisse', 'hopfen', 'lavendel', 'passionsblume'],
    arzt:
        'Schläfst du über vier Wochen an mindestens drei Nächten pro Woche schlecht, hol dir ärztlichen Rat.\n\nWenn du tagsüber plötzlich einnickst, zum Beispiel am Steuer, geh innerhalb weniger Tage zum Arzt und fahr bis dahin nicht.\n\nLautes Schnarchen mit Atempausen sollte innerhalb der nächsten Wochen untersucht werden.\n\nKommen über zwei Wochen Traurigkeit oder Hoffnungslosigkeit dazu, sprich bald mit einer Ärztin oder einem Arzt.\n\nNimmst du länger als zwei Wochen Schlafmittel, auch pflanzliche, lass dich beraten.',
    notruf:
        'Hast du Gedanken, dir etwas anzutun, ruf sofort die 112 oder die Telefonseelsorge unter 0800 1110111.',
  ),
  HausmittelThema(
    id: 'unruhe',
    name: 'Innere Unruhe',
    kurz:
        'Manchmal läuft alles auf Hochtouren, auch wenn der Tag längst ruhig sein könnte. Bewegung, Atem und feste Pausen bringen dich wieder herunter.',
    mittel: [
      Hausmittel(
          'Melissentee in Ruhe trinken',
          'Übergieße zwei Teelöffel Melissenblätter mit einer Tasse heißem Wasser und decke sie zu. Nach zehn Minuten ist der Tee fertig. Setz dich zum Trinken hin und mach nichts anderes nebenbei. Zwei bis drei Tassen über den Tag verteilt sind üblich.',
          'Bei einer Schilddrüsenkrankheit oder in Schwangerschaft und Stillzeit frag vorher in der Apotheke nach.'),
      Hausmittel(
          'Zügig gehen',
          'Zieh feste Schuhe an und geh dreißig Minuten zügig, am besten durch einen Park oder Wald. Zähle die ersten hundert Schritte mit. Schau dann bewusst in die Ferne und hör auf die Geräusche. Regelmäßig am Tag wirkt es besser als einmal in der Woche lang.',
          'Bei Herzkrankheit oder nach langer Pause fang langsam an und lass dich vorher beraten.'),
      Hausmittel(
          'Anspannen und loslassen',
          'Setz dich bequem hin und balle beide Fäuste fünf Sekunden lang. Lass dann los und spüre zwanzig Sekunden nach. Mach so weiter mit Schultern, Gesicht, Bauch und Beinen. Nach etwa zehn Minuten bist du einmal durch den ganzen Körper gewandert.',
          'Lass Körperteile aus, die verletzt sind oder wehtun.'),
      Hausmittel(
          'Lavendelsäckchen',
          'Fülle eine Handvoll getrocknete Lavendelblüten in ein Baumwollsäckchen und binde es zu. Leg es neben dein Kopfkissen oder in die Nähe deines Lieblingsplatzes. Knete es leicht, dann duftet es wieder stärker. Nach einigen Monaten füllst du frische Blüten ein.',
          'Nicht ins Bett von Säuglingen legen. Wer auf Düfte mit Husten oder Kopfschmerzen reagiert, lässt es weg.')
    ],
    pflanzen: ['melisse', 'baldrian', 'lavendel', 'passionsblume', 'hopfen'],
    arzt:
        'Hält die Unruhe länger als zwei Wochen an, lass die Ursache klären.\n\nBei Herzrasen, Zittern und Gewichtsverlust geh innerhalb einer Woche hin, denn dahinter kann die Schilddrüse stecken.\n\nWenn Angst dich davon abhält, das Haus zu verlassen oder zu arbeiten, hol dir in den nächsten Tagen Hilfe.\n\nBeginnt die Unruhe, nachdem du ein neues Medikament bekommen oder eines abgesetzt hast, ruf noch am selben Tag in der Praxis an.',
    notruf:
        'Bei Druck oder Schmerz in der Brust, Atemnot oder Gedanken, dir etwas anzutun, ruf sofort die 112.',
  ),
  HausmittelThema(
    id: 'sodbrennen',
    name: 'Sodbrennen',
    kurz:
        'Steigt saurer Magensaft in die Speiseröhre, brennt es hinter dem Brustbein. Oft helfen schon kleinere Mahlzeiten und ein früheres Abendessen.',
    mittel: [
      Hausmittel(
          'Haferschleim',
          'Koche drei Esslöffel zarte Haferflocken mit einem viertel Liter Wasser und einer Prise Salz auf. Lass alles fünf Minuten leise köcheln, bis es sämig wird. Iss den Schleim lauwarm und langsam. Er ist mild und belastet den Magen kaum.',
          'Bei Zöliakie nimm nur Hafer, der als glutenfrei gekennzeichnet ist.'),
      Hausmittel(
          'Auszug aus Eibischwurzel',
          'Setze einen Teelöffel Eibischwurzel mit einer Tasse kaltem, abgekochtem Wasser an und lass sie eine halbe Stunde ziehen. Gieße den Auszug ab und trinke ihn leicht angewärmt in kleinen Schlucken. Seine Schleimstoffe sollen gereizte Schleimhäute umhüllen.',
          'Nimm Medikamente mindestens eine Stunde früher oder später ein.'),
      Hausmittel(
          'Oberkörper hoch lagern',
          'Iss die letzte Mahlzeit mindestens drei Stunden vor dem Schlafen. Stell das Kopfende deines Bettes etwa fünfzehn Zentimeter höher, zum Beispiel mit stabilen Holzklötzen. Leg dich am besten auf die linke Seite. So läuft weniger Säure zurück.',
          'Ein zusätzliches Kissen allein knickt den Bauch eher ab und hilft deshalb oft nicht.'),
      Hausmittel(
          'Auslöser finden',
          'Schreib zwei Wochen lang auf, was du isst und wann es brennt. Häufige Auslöser sind Alkohol, Kaffee, Schokolade, fettes Essen und große Portionen am Abend. Lass danach immer nur eine Sache weg und beobachte, was sich ändert.',
          'Pfefferminztee kann Sodbrennen verstärken, auch wenn er sonst als Magentee gilt.')
    ],
    pflanzen: ['eibisch', 'malve', 'kamille', 'leinsamen'],
    arzt:
        'Hast du länger als zwei Wochen immer wieder Sodbrennen, lass es untersuchen.\n\nBleibt Essen im Hals stecken oder tut das Schlucken weh, geh innerhalb weniger Tage zum Arzt.\n\nBei ungewolltem Gewichtsverlust mach noch in dieser Woche einen Termin aus.\n\nNimmst du länger als zwei Wochen Mittel gegen Magensäure ohne Rezept, sprich mit deinem Arzt.\n\nSchwarzer Stuhl muss noch am selben Tag abgeklärt werden.',
    notruf:
        'Bei Druck oder Schmerz in der Brust, der in Arm, Rücken oder Kiefer zieht, oder wenn du Blut erbrichst, ruf sofort die 112. Es kann ein Herzinfarkt sein.',
  ),
  HausmittelThema(
    id: 'blaehungen',
    name: 'Blähungen',
    kurz:
        'Luft im Bauch gehört zur Verdauung, drückt aber manchmal unangenehm. Samen wie Kümmel und Fenchel sind die Klassiker der Hausapotheke.',
    mittel: [
      Hausmittel(
          'Tee aus Fenchel, Anis und Kümmel',
          'Mische die drei Samen zu gleichen Teilen und zerstoße einen Teelöffel davon frisch im Mörser. Übergieße ihn mit einer Tasse kochendem Wasser und lass ihn zugedeckt zehn Minuten ziehen. Trinke den Tee warm nach dem Essen.',
          'Nicht bei einer Allergie gegen Doldenblütler wie Sellerie. Kinder unter vier Jahren, Schwangere und Stillende nur nach Rücksprache.'),
      Hausmittel(
          'Bauch sanft reiben',
          'Leg dich entspannt auf den Rücken und stell die Beine auf. Streiche mit der warmen flachen Hand im Uhrzeigersinn um den Nabel, zuerst ganz leicht und dann mit etwas mehr Druck. Fünf bis zehn Minuten reichen aus.',
          'Nicht nach einer frischen Bauchoperation und nicht bei starken Schmerzen. In der Schwangerschaft nur ganz leicht streichen.'),
      Hausmittel(
          'Wärme auf den Bauch',
          'Fülle eine Wärmflasche zu zwei Dritteln mit heißem, aber nicht kochendem Wasser und drücke die Luft heraus. Wickle sie in ein Handtuch und leg sie eine Viertelstunde auf den Bauch. Atme dabei tief und langsam weiter.',
          'Keine Wärme bei Fieber oder bei Schmerzen im rechten Unterbauch, denn es könnte der Blinddarm sein.'),
      Hausmittel(
          'Langsam essen und danach gehen',
          'Kaue jeden Bissen gründlich und leg das Besteck zwischendurch ab. So schluckst du weniger Luft. Verzichte eine Weile auf Getränke mit Kohlensäure und auf Kaugummi. Geh nach dem Essen zehn Minuten spazieren, das bringt den Darm in Bewegung.',
          'Hülsenfrüchte musst du nicht streichen. Fang mit kleinen Mengen an, dann gewöhnt sich der Darm daran.')
    ],
    pflanzen: ['kuemmel', 'fenchel', 'anis', 'pfefferminze', 'kamille'],
    arzt:
        'Halten die Beschwerden länger als drei Wochen an, lass sie untersuchen.\n\nWechselst du über mehr als zwei Wochen zwischen Durchfall und Verstopfung, mach einen Termin aus.\n\nBei Blut im Stuhl oder ungewolltem Gewichtsverlust geh innerhalb weniger Tage zum Arzt.\n\nSchwillt der Bauch an und es gehen weder Stuhl noch Winde ab, brauchst du sofort Hilfe.',
    notruf:
        'Bei plötzlichen, heftigen Bauchschmerzen mit hartem Bauch oder Kreislaufschwäche ruf sofort die 112.',
  ),
  HausmittelThema(
    id: 'durchfall',
    name: 'Durchfall',
    kurz:
        'Meist ist ein Infekt oder verdorbenes Essen schuld, und nach wenigen Tagen ist es vorbei. Am wichtigsten ist, verlorenes Wasser und Salz zu ersetzen.',
    mittel: [
      Hausmittel(
          'Trinklösung aus der Apotheke',
          'Besorge dir eine fertige Mischung aus Salzen und Traubenzucker und löse sie genau nach Anleitung in abgekochtem Wasser auf. Trinke sie in kleinen Schlucken über den Tag verteilt. So bekommt dein Körper zurück, was er verliert.',
          'Cola mit Salzstangen ist kein guter Ersatz, denn sie enthält zu viel Zucker. Kinder brauchen immer eine fertige Lösung aus der Apotheke.'),
      Hausmittel(
          'Geriebener Apfel',
          'Wasche einen Apfel und reibe ihn mit der Schale fein. Lass ihn einige Minuten stehen, bis er bräunlich wird, und iss ihn dann langsam mit dem Löffel. Das Pektin aus dem Apfel kann im Darm Wasser binden. Zwei bis drei Äpfel am Tag sind genug.',
          'Wer Fruchtzucker schlecht verträgt oder gegen Äpfel allergisch ist, lässt ihn weg.'),
      Hausmittel(
          'Möhrensuppe',
          'Schneide ein halbes Kilo Möhren klein und koche sie mit einem Liter Wasser mindestens eine Stunde lang weich. Püriere alles, fülle mit abgekochtem Wasser wieder auf einen Liter auf und gib einen knappen Teelöffel Salz dazu. Iss über den Tag verteilt kleine Portionen.',
          'Die Suppe ersetzt bei kleinen Kindern keine Trinklösung und keinen Arztbesuch.'),
      Hausmittel(
          'Getrocknete Heidelbeeren',
          'Kaue mehrmals am Tag langsam einen Esslöffel getrocknete Heidelbeeren. Du kannst sie auch mit einer Tasse Wasser zehn Minuten leise kochen und den Sud lauwarm trinken. Ihre Gerbstoffe nutzt man in der Volksheilkunde seit Langem bei leichtem Durchfall.',
          'Frische Heidelbeeren wirken eher abführend. Nimm deshalb nur getrocknete.')
    ],
    pflanzen: ['heidelbeere', 'kamille', 'himbeere', 'flohsamen'],
    arzt:
        'Säuglinge mit Durchfall müssen innerhalb weniger Stunden zum Arzt, kleine Kinder noch am selben Tag.\n\nErwachsene gehen hin, wenn der Durchfall nach drei Tagen nicht besser ist.\n\nBei Blut im Stuhl oder Fieber über 39 Grad lass dich noch am selben Tag untersuchen.\n\nÄltere Menschen, Schwangere und chronisch Kranke melden sich schon nach einem Tag.\n\nNimmst du täglich Medikamente oder die Pille, frag am ersten Tag nach, ob sie noch richtig wirken.',
    notruf:
        'Bei Verwirrtheit, Ohnmacht, Schläfrigkeit oder wenn über viele Stunden kein Urin mehr kommt, ruf sofort die 112.',
  ),
  HausmittelThema(
    id: 'verstopfung',
    name: 'Verstopfung',
    kurz:
        'Nicht jeder Mensch muss täglich zur Toilette. Unangenehm wird es, wenn der Stuhl hart ist und du stark pressen musst.',
    mittel: [
      Hausmittel(
          'Flohsamen mit viel Wasser',
          'Rühre einen Teelöffel Flohsamenschalen in ein großes Glas Wasser und trinke es sofort aus, bevor es dick wird. Trinke gleich danach noch ein zweites Glas. Fang mit einmal täglich an und gib deinem Darm zwei bis drei Tage Zeit.',
          'Ohne genug Wasser kann der Hals oder Darm verstopfen. Nicht bei Schluckstörungen, Darmverengung oder direkt vor dem Schlafen. Medikamente eine Stunde versetzt nehmen.'),
      Hausmittel(
          'Eingeweichte Pflaumen',
          'Leg abends fünf getrocknete Pflaumen in ein Glas Wasser. Iss sie am nächsten Morgen vor dem Frühstück und trinke das Einweichwasser dazu. Wenn es dir bekommt, kannst du das jeden Tag machen und die Menge langsam anpassen.',
          'Zu viele Pflaumen führen zu Blähungen. Bei Diabetes zählt der Fruchtzucker mit.'),
      Hausmittel(
          'Feste Zeit am Morgen',
          'Trinke nach dem Aufstehen ein Glas lauwarmes Wasser und frühstücke in Ruhe. Setz dich danach zehn Minuten ohne Druck auf die Toilette. Stell die Füße auf einen kleinen Hocker, dann liegt der Darm günstiger. Halte den Drang nie lange zurück.',
          'Starkes Pressen belastet Kreislauf und Hämorrhoiden.'),
      Hausmittel(
          'Mehr Ballaststoffe und Bewegung',
          'Iss über einige Wochen nach und nach mehr Vollkornbrot, Gemüse, Hülsenfrüchte und Haferflocken. Trinke dazu etwa eineinhalb Liter am Tag. Geh täglich mindestens eine halbe Stunde. Alles zusammen wirkt besser als jede Einzelheit für sich.',
          'Steigere langsam, sonst gibt es Blähungen. Bei Herz- oder Nierenkrankheit kläre die Trinkmenge.')
    ],
    pflanzen: ['flohsamen', 'leinsamen'],
    arzt:
        'Dauert die Verstopfung länger als zwei Wochen, geh zum Arzt.\n\nHast du Blut im Stuhl oder nimmst ungewollt ab, mach innerhalb weniger Tage einen Termin aus.\n\nÄndert sich dein Stuhlgang nach dem fünfzigsten Lebensjahr plötzlich und für mehr als drei Wochen, lass das untersuchen.\n\nAbführmittel nimm nicht länger als ein bis zwei Wochen ohne ärztlichen Rat.\n\nKinder, die länger als drei Tage keinen Stuhlgang haben und über Schmerzen klagen, gehören in die Kinderarztpraxis.',
    notruf:
        'Bei starken Bauchschmerzen, aufgeblähtem Bauch und Erbrechen ohne Stuhl und Winde ruf sofort die 112. Es kann ein Darmverschluss sein.',
  ),
  HausmittelThema(
    id: 'uebelkeit',
    name: 'Übelkeit',
    kurz:
        'Ob Reise, Magen-Darm-Infekt oder Aufregung, Übelkeit hat viele Gründe. Kleine Schlucke und frische Luft sind ein guter Anfang.',
    mittel: [
      Hausmittel(
          'Ingwertee',
          'Schneide drei dünne Scheiben frischen Ingwer ab und übergieße sie mit einer Tasse heißem Wasser. Lass sie zugedeckt zehn Minuten ziehen. Trinke den Tee lauwarm in ganz kleinen Schlucken. Vor einer Reise kannst du ihn eine halbe Stunde früher trinken.',
          'In der Schwangerschaft, bei Gallensteinen oder wenn du Blutverdünner nimmst, sprich vorher mit Arzt oder Apotheke.'),
      Hausmittel(
          'Kleine Schlucke, kleine Bissen',
          'Warte nach dem Erbrechen etwa eine halbe Stunde. Nimm dann alle paar Minuten einen Teelöffel Wasser oder Kamillentee. Bleibt alles drin, versuch etwas Zwieback oder trockenes Brot. Fettes, Süßes und stark Gewürztes lässt du noch einen Tag weg.',
          'Kinder trocknen schnell aus. Für sie gibt es in der Apotheke fertige Trinklösungen.'),
      Hausmittel(
          'Frische Luft und fester Blick',
          'Öffne ein Fenster oder geh nach draußen und atme langsam durch die Nase ein und durch den Mund aus. Auf der Reise schau nach vorn auf den Horizont. Lies nicht während der Fahrt und setz dich im Auto möglichst nach vorn.',
          'Wer selbst fährt, hält sofort an einer sicheren Stelle an.'),
      Hausmittel(
          'Druck am Handgelenk',
          'Leg drei Finger quer auf die Innenseite deines Unterarms, gleich unter die Handgelenksfalte. Direkt dahinter zwischen den beiden Sehnen liegt der Punkt. Drücke ihn zwei bis drei Minuten sanft mit dem Daumen und wechsle dann die Seite.',
          'Der Punkt stammt aus der chinesischen Heilkunde. Drücke nur so fest, dass es angenehm bleibt.')
    ],
    pflanzen: ['ingwer', 'kamille', 'pfefferminze', 'melisse'],
    arzt:
        'Erbrichst du länger als einen Tag, geh zum Arzt. Bei kleinen Kindern melde dich nach wenigen Stunden.\n\nÜbelkeit ohne klaren Grund, die länger als eine Woche dauert, sollte untersucht werden.\n\nNach einem Schlag auf den Kopf ist Übelkeit ein Grund, sofort Hilfe zu holen.\n\nSchwangere, die nichts bei sich behalten, melden sich noch am selben Tag in der Praxis.\n\nKannst du wichtige Medikamente nicht bei dir behalten, ruf noch am selben Tag in der Praxis an.',
    notruf:
        'Bei Schmerzen in der Brust, Blut im Erbrochenen, stärksten Bauchschmerzen, Verwirrtheit oder Verdacht auf eine Vergiftung ruf sofort die 112.',
  ),
  HausmittelThema(
    id: 'regelschmerzen',
    name: 'Regelschmerzen',
    kurz:
        'Krämpfe in den ersten Tagen der Regel kennen sehr viele Frauen. Wärme, sanfte Bewegung und Ruhe können sie lindern.',
    mittel: [
      Hausmittel(
          'Wärmflasche auf den Unterbauch',
          'Fülle eine Wärmflasche zu zwei Dritteln mit heißem, nicht kochendem Wasser und wickle sie in ein Handtuch. Leg sie auf den Unterbauch oder ans Kreuz und ruh dich eine Viertelstunde aus. Wiederhole das, sooft es dir guttut.',
          'Nicht direkt auf die Haut legen und nicht mit der Wärmflasche einschlafen. Nicht bei Fieber.'),
      Hausmittel(
          'Schafgarbentee',
          'Übergieße einen Teelöffel Schafgarbenkraut mit einer Tasse heißem Wasser und lass es zugedeckt zehn Minuten ziehen. Trinke zwei bis drei Tassen am Tag, gern schon ein bis zwei Tage vor der Regel. Der Tee schmeckt leicht bitter.',
          'Nicht bei einer Allergie gegen Korbblütler wie Arnika oder Kamille und nicht in der Schwangerschaft.'),
      Hausmittel(
          'Sanftes Dehnen',
          'Knie dich auf eine Matte, setz dich auf die Fersen und beuge den Oberkörper nach vorn, bis die Stirn den Boden berührt. Lass die Arme locker liegen und atme zehnmal tief in den Rücken. Geh danach ein paar Minuten langsam umher.',
          'Bei Knieproblemen leg dich stattdessen auf die Seite und zieh die Beine leicht an.'),
      Hausmittel(
          'Schmerzen aufschreiben',
          'Trag in einen Kalender ein, wann die Regel beginnt, wie stark sie ist und wie sehr es wehtut. Nutze dafür eine Zahl von null bis zehn. Nach drei Monaten erkennst du ein Muster, und in der Praxis hilft die Liste sehr.',
          'Starke Schmerzen musst du nicht einfach aushalten. Dahinter kann zum Beispiel eine Endometriose stecken.')
    ],
    pflanzen: [
      'schafgarbe',
      'frauenmantel',
      'kamille',
      'melisse',
      'gaensebluemchen'
    ],
    arzt:
        'Kannst du wegen der Schmerzen an einem Tag im Monat nicht arbeiten oder zur Schule gehen, lass das in den nächsten Wochen untersuchen.\n\nWerden die Schmerzen über drei Monate hinweg stärker, mach einen Termin aus.\n\nBrauchst du länger als drei Tage pro Monat Schmerzmittel, sprich mit deiner Ärztin.\n\nBei Fieber oder übel riechendem Ausfluss geh noch am selben Tag hin.\n\nMusst du Binde oder Tampon über mehrere Stunden jede Stunde wechseln, such sofort Hilfe.',
    notruf:
        'Bei plötzlichen, sehr starken Unterbauchschmerzen, Ohnmacht oder einer möglichen Schwangerschaft mit Schmerzen und Blutung ruf sofort die 112.',
  ),
  HausmittelThema(
    id: 'blasenentzuendung',
    name: 'Blasenentzündung',
    kurz:
        'Es brennt beim Wasserlassen, und du musst ständig zur Toilette. Leichte Fälle klingen oft in wenigen Tagen ab, doch die Nieren brauchen Schutz.',
    mittel: [
      Hausmittel(
          'Viel trinken und oft gehen',
          'Trinke über den Tag verteilt etwa zwei Liter Wasser oder milden Kräutertee. Geh zur Toilette, sobald du den Drang spürst, und lass dir Zeit, bis die Blase ganz leer ist. So werden Keime herausgespült.',
          'Bei Herzschwäche oder Nierenkrankheit darfst du die Trinkmenge nicht einfach erhöhen. Frag vorher nach.'),
      Hausmittel(
          'Tee aus Birkenblättern und Goldrute',
          'Mische Birkenblätter und Goldrutenkraut zu gleichen Teilen. Übergieße zwei Teelöffel davon mit einer Tasse kochendem Wasser und lass sie zehn Minuten ziehen. Trinke drei Tassen am Tag und dazu viel Wasser. Der Tee wird traditionell zum Durchspülen genutzt.',
          'Nicht bei Wasser in den Beinen durch Herz- oder Nierenkrankheit, nicht bei Allergie gegen Birkenpollen oder Korbblütler, nicht in der Schwangerschaft.'),
      Hausmittel(
          'Wärme für Bauch und Füße',
          'Zieh warme Socken an und leg dir eine eingewickelte Wärmflasche auf den Unterbauch. Nach einer Viertelstunde machst du eine Pause. Zieh nasse Badekleidung immer gleich aus und setz dich nicht auf kalte Steine.',
          'Keine Wärme bei Fieber. Dann gehörst du in ärztliche Behandlung.')
    ],
    pflanzen: ['goldrute', 'birke', 'kapuzinerkresse', 'meerrettich'],
    arzt:
        'Schwangere, Männer und Kinder gehen bei Verdacht auf eine Blasenentzündung noch am selben Tag zum Arzt.\n\nIst es nach zwei bis drei Tagen nicht besser, lass deinen Urin untersuchen.\n\nBei Fieber, Schüttelfrost oder Schmerzen in der Seite brauchst du noch am selben Tag Hilfe, denn dann können die Nieren betroffen sein.\n\nSiehst du Blut im Urin, geh innerhalb eines Tages hin.\n\nWer Diabetes hat oder öfter als zweimal im halben Jahr betroffen ist, meldet sich gleich am ersten Tag.',
    notruf:
        'Bei hohem Fieber mit Verwirrtheit, schnellem Atem oder Kreislaufschwäche ruf sofort die 112.',
  ),
  HausmittelThema(
    id: 'muskelkater',
    name: 'Muskelkater',
    kurz:
        'Feine Risse in den Muskelfasern machen sich ein bis zwei Tage nach dem Sport bemerkbar. Sie schließen sich von allein wieder.',
    mittel: [
      Hausmittel(
          'Warmes Bad',
          'Lass Wasser mit etwa 37 Grad in die Wanne laufen und bleib eine Viertelstunde darin. Du kannst einen Aufguss aus einer Handvoll Rosmarinblättern dazugeben. Steh danach langsam auf und ruh dich warm eingepackt noch etwas aus.',
          'Nicht bei Fieber oder schwerer Herzkrankheit. Rosmarin regt viele Menschen an, deshalb bade lieber nicht spätabends.'),
      Hausmittel(
          'Lockere Bewegung',
          'Geh am nächsten Tag spazieren, fahr gemütlich Rad oder schwimm ein paar ruhige Bahnen. Zwanzig Minuten genügen. Die Bewegung soll sich leicht anfühlen und nicht wehtun. Mit anstrengendem Training wartest du, bis die Schmerzen verschwunden sind.',
          'Kräftiges Dehnen und feste Massagen können den Muskel jetzt zusätzlich reizen.'),
      Hausmittel(
          'Einreiben mit Arnikasalbe',
          'Trage eine fertige Arnikasalbe aus der Apotheke zwei- bis dreimal täglich dünn auf die schmerzenden Stellen auf. Verteile sie ohne Druck. Viele Sportler nutzen Arnika seit Generationen nach großen Anstrengungen.',
          'Nur äußerlich und nur auf heiler Haut. Nicht bei einer Allergie gegen Korbblütler. Arnika darf man nicht einnehmen.')
    ],
    pflanzen: ['arnika', 'rosmarin', 'beinwell'],
    arzt:
        'Dauern die Schmerzen länger als eine Woche, lass sie untersuchen.\n\nKam der Schmerz plötzlich wie ein Stich während des Sports, geh innerhalb eines Tages hin, denn es kann ein Muskelfaserriss sein.\n\nSiehst du einen Bluterguss oder eine Delle im Muskel, warte höchstens einen Tag.\n\nIst eine Wade geschwollen, warm und gespannt, such noch am selben Tag Hilfe, weil es ein Blutgerinnsel sein kann.',
    notruf:
        'Wird dein Urin nach extremer Belastung dunkelbraun und bist du sehr schwach, oder kommt Atemnot dazu, ruf sofort die 112.',
  ),
  HausmittelThema(
    id: 'ruecken',
    name: 'Verspannter Rücken',
    kurz:
        'Langes Sitzen, Stress oder eine falsche Bewegung machen den Rücken hart. Bewegung hilft fast immer besser als Bettruhe.',
    mittel: [
      Hausmittel(
          'Wärme mit dem Kirschkernkissen',
          'Erwärme ein Kirschkernkissen nach Anleitung und prüfe die Temperatur am Unterarm. Leg es zwanzig Minuten auf die verspannte Stelle und atme ruhig weiter. Beweg dich danach sanft durch, solange die Muskeln noch warm sind.',
          'Nicht bei Fieber, frischer Verletzung oder wenn du an der Stelle wenig spürst.'),
      Hausmittel(
          'Stufenlagerung',
          'Leg dich auf den Rücken und leg die Unterschenkel auf einen Stuhl oder einen festen Kissenstapel. Hüfte und Knie sind dabei etwa rechtwinklig gebeugt. Bleib zehn Minuten so liegen und lass den unteren Rücken schwer in den Boden sinken.',
          'Roll dich zum Aufstehen erst auf die Seite. Im letzten Drittel der Schwangerschaft ist die Seitenlage besser.'),
      Hausmittel(
          'Katze und Kuh',
          'Geh auf Hände und Knie. Mach beim Ausatmen den Rücken rund wie eine Katze und lass ihn beim Einatmen sanft durchhängen. Wiederhole das zehnmal ganz langsam. Mach die Übung morgens und abends, aber nur so weit, wie es angenehm bleibt.',
          'Hör auf, wenn der Schmerz ins Bein ausstrahlt.'),
      Hausmittel(
          'Jede halbe Stunde aufstehen',
          'Stell dir bei der Arbeit einen leisen Wecker auf dreißig Minuten. Steh dann auf, kreise zehnmal die Schultern nach hinten und geh ein paar Schritte. Telefoniere im Stehen und wechsle oft die Haltung. Dein Rücken mag Abwechslung.',
          'Geh zum Heben schwerer Dinge in die Hocke und halte den Rücken gerade.')
    ],
    pflanzen: ['beinwell', 'arnika', 'rosmarin', 'weide'],
    arzt:
        'Sind die Schmerzen nach zwei Wochen nicht deutlich besser, geh zum Arzt.\n\nStrahlen sie ins Bein aus oder kribbelt der Fuß, lass dich innerhalb weniger Tage untersuchen.\n\nNach einem Sturz brauchst du noch am selben Tag Klarheit, besonders bei Osteoporose.\n\nKommen Fieber oder ungewollter Gewichtsverlust dazu, geh innerhalb eines Tages hin.\n\nWecken dich die Schmerzen über eine Woche jede Nacht, mach einen Termin aus.',
    notruf:
        'Kannst du Urin oder Stuhl nicht mehr halten, wird es zwischen den Beinen taub oder versagt ein Bein, ruf sofort die 112.',
  ),
  HausmittelThema(
    id: 'prellung',
    name: 'Prellung',
    kurz:
        'Ein Stoß oder Sturz, und schon wird die Stelle dick und blau. Wer früh kühlt und hochlagert, bremst die Schwellung.',
    mittel: [
      Hausmittel(
          'Pause, Kühlen, Druck, Hochlagern',
          'Hör sofort mit der Belastung auf. Wickle ein Kühlkissen in ein Tuch und kühle zehn bis fünfzehn Minuten, danach machst du eine Pause. Leg einen elastischen Verband locker an und lagere Arm oder Bein höher als das Herz.',
          'Nie Eis direkt auf die Haut legen. Werden Finger oder Zehen blass, kalt oder taub, lockere den Verband sofort.'),
      Hausmittel(
          'Beinwellsalbe',
          'Trage eine fertige Beinwellsalbe aus der Apotheke nach Anleitung zwei- bis viermal täglich auf die unverletzte Haut auf. Streiche sie nur sanft aus. Beinwell wird seit Jahrhunderten bei stumpfen Verletzungen von Muskeln und Gelenken genutzt.',
          'Nur äußerlich und auf heiler Haut, nicht länger als vier bis sechs Wochen im Jahr. Nicht für Schwangere, Stillende und kleine Kinder. Beinwell nie essen oder als Tee trinken.'),
      Hausmittel(
          'Arnikaumschlag',
          'Verdünne Arnikatinktur genau so, wie es auf der Packung steht, mit Wasser. Tränke ein sauberes Tuch damit und leg es eine halbe Stunde auf die geprellte Stelle. Du kannst das am ersten Tag zwei- bis dreimal wiederholen.',
          'Nicht auf offene Wunden, Augen oder Schleimhäute und nicht bei Korbblütler-Allergie. Wird die Haut rot oder juckt sie, hör auf.')
    ],
    pflanzen: ['arnika', 'beinwell', 'gaensebluemchen'],
    arzt:
        'Kannst du den Fuß, die Hand oder das Gelenk nicht belasten, lass noch am selben Tag einen Bruch ausschließen.\n\nWird die Schwellung nach zwei Tagen nicht kleiner, geh zum Arzt.\n\nNimmst du Blutverdünner, melde dich bei einem großen Bluterguss noch am selben Tag.\n\nBekommst du nach einem Stoß auf die Rippen schlecht Luft, warte keinen Tag.\n\nBlaue Flecken, die ohne Grund über mehr als zwei Wochen immer wieder auftauchen, gehören untersucht.',
    notruf:
        'Nach einem Schlag auf Kopf oder Bauch mit Bewusstlosigkeit, Erbrechen, starken Schmerzen oder Verwirrtheit ruf sofort die 112.',
  ),
  HausmittelThema(
    id: 'kleine_wunden',
    name: 'Kleine Wunden',
    kurz:
        'Schürfwunden und kleine Schnitte schließen sich meist gut von selbst. Sauberkeit und ein guter Schutz sind das Wichtigste.',
    mittel: [
      Hausmittel(
          'Spülen und schützen',
          'Wasch dir zuerst die Hände. Spüle die Wunde unter fließendem, lauwarmem Trinkwasser aus, bis kein Schmutz mehr zu sehen ist. Tupfe die Haut rundherum trocken und klebe ein sauberes Pflaster auf. Wechsle es täglich und immer dann, wenn es nass ist.',
          'Tief steckende Gegenstände nicht herausziehen. Das macht nur die Ärztin oder der Arzt.'),
      Hausmittel(
          'Druck bei Blutung',
          'Leg eine saubere Kompresse auf die Wunde und drücke fünf bis zehn Minuten fest darauf, ohne nachzuschauen. Halte die verletzte Stelle dabei hoch. Wenn die Blutung steht, klebst du ein Pflaster darüber und schonst die Stelle einen Tag.',
          'Nimmst du Blutverdünner, dauert es länger. Dann drücke geduldig weiter und hol dir eher Hilfe.'),
      Hausmittel(
          'Ringelblumensalbe',
          'Ist die Wunde geschlossen und trocken, trage zweimal täglich dünn eine fertige Ringelblumensalbe auf. Sie hält die junge Haut weich und geschmeidig. Verstreiche sie sanft mit sauberen Fingern und schütze die Stelle noch einige Wochen vor starker Sonne.',
          'Nicht bei einer Allergie gegen Korbblütler. Selbst gemachte Salben gehören nicht in offene Wunden, weil sie Keime enthalten können.')
    ],
    pflanzen: ['ringelblume', 'kamille', 'hamamelis', 'spitzwegerich'],
    arzt:
        'Klaffende oder tiefe Wunden gehören innerhalb von etwa sechs Stunden versorgt.\n\nBei jedem Biss von Tier oder Mensch geh noch am selben Tag zum Arzt.\n\nWird die Wunde nach ein bis zwei Tagen rot, heiß, dick oder eitert sie, lass sie noch am selben Tag anschauen.\n\nLiegt deine letzte Tetanusimpfung länger als zehn Jahre zurück oder weißt du es nicht, melde dich noch am selben Tag. Bei schmutzigen oder tiefen Wunden gilt das schon nach fünf Jahren.\n\nHeilt eine Wunde nach zwei Wochen nicht ab, vor allem bei Diabetes, lass sie untersuchen.',
    notruf:
        'Spritzt das Blut oder lässt sich die Blutung auch mit festem Druck nicht stoppen, ruf sofort die 112 und drücke weiter.',
  ),
  HausmittelThema(
    id: 'sonnenbrand',
    name: 'Sonnenbrand',
    kurz:
        'Rote, heiße Haut ist eine echte Verbrennung. Kühlen, trinken und Schatten helfen sofort, und vorbeugen ist immer besser.',
    mittel: [
      Hausmittel(
          'Feuchte, kühle Tücher',
          'Tränke saubere Baumwolltücher mit kühlem Leitungswasser, wringe sie leicht aus und leg sie auf die rote Haut. Erneuere sie, sobald sie warm werden. Zwanzig Minuten sind ein guter Anfang, danach machst du eine Pause und wiederholst es.',
          'Kein Eis und kein eiskaltes Wasser, denn das schadet der Haut zusätzlich. Wenn du frierst, hör auf.'),
      Hausmittel(
          'Aloe-vera-Gel',
          'Nimm ein fertiges Gel mit möglichst wenigen Zusätzen und ohne Duftstoffe. Trage es dünn auf die unverletzte Haut auf und lass es einziehen. Du kannst es im Kühlschrank aufbewahren, dann wirkt es angenehm kühl. Wiederhole es mehrmals täglich.',
          'Nicht auf Blasen oder offene Stellen. Teste das Gel zuerst an einer kleinen Stelle, denn manche Menschen reagieren allergisch.'),
      Hausmittel(
          'Trinken und bedecken',
          'Trinke in den nächsten Stunden mehrere Gläser Wasser, denn verbrannte Haut verliert viel Flüssigkeit. Trage weite, dichte Kleidung aus Baumwolle und bleib im Schatten, bis die Haut ganz abgeheilt ist. Das dauert oft eine Woche.',
          'Johanniskraut, manche Antibiotika und einige andere Mittel machen die Haut empfindlicher für Sonne. Frag in der Apotheke nach.')
    ],
    pflanzen: ['aloe', 'ringelblume', 'hamamelis'],
    arzt:
        'Babys und Kleinkinder mit Sonnenbrand sollen noch am selben Tag zum Arzt.\n\nBilden sich Blasen auf einer Fläche, die größer ist als deine Hand, geh noch am selben Tag hin.\n\nBei Fieber, Schüttelfrost, Kopfschmerzen oder Übelkeit hol dir sofort Rat.\n\nWerden die Schmerzen nach zwei Tagen stärker oder eitert die Haut, lass sie anschauen.\n\nVeränderte Muttermale zeigst du innerhalb der nächsten zwei Wochen der Hautärztin.',
    notruf:
        'Bei Verwirrtheit, Ohnmacht, sehr hohem Fieber oder steifem Nacken nach langer Sonne ruf sofort die 112.',
  ),
  HausmittelThema(
    id: 'insektenstich',
    name: 'Insektenstich',
    kurz:
        'Es juckt, brennt und schwillt an, doch meistens ist es nach wenigen Tagen vergessen. Wichtig ist, eine Allergie früh zu erkennen.',
    mittel: [
      Hausmittel(
          'Stachel entfernen und kühlen',
          'Steckt nach einem Bienenstich noch der Stachel, dann entferne ihn sofort. Streife ihn mit dem Fingernagel oder einer Karte zur Seite weg. Kühle die Stelle danach zehn Minuten mit einem Kühlkissen, das du in ein Tuch gewickelt hast.',
          'Je schneller der Stachel draußen ist, desto weniger Gift gelangt in die Haut.'),
      Hausmittel(
          'Wärme mit dem Stichheiler',
          'Setze einen Stichheiler aus der Apotheke möglichst bald auf den Stich und halte ihn wenige Sekunden lang, so wie es in der Anleitung steht. Die kurze Wärme kann Juckreiz und Schmerz dämpfen. Danach lässt du die Haut in Ruhe.',
          'Niemals heiße Löffel oder Feuerzeuge nehmen, damit verbrennst du dich. Für kleine Kinder beachte die Altersangabe.'),
      Hausmittel(
          'Spitzwegerich von der Wiese',
          'Pflücke unterwegs ein sauberes Blatt Spitzwegerich abseits von Straßen und Hundewegen. Spüle es ab und reibe es zwischen den Fingern, bis Saft austritt. Tupfe den Saft auf den Stich. Das ist ein altes Mittel der Wanderer gegen Juckreiz.',
          'Nur auf heile Haut und nicht auf aufgekratzte Stiche geben.'),
      Hausmittel(
          'Halbe Zwiebel auflegen',
          'Schneide eine Zwiebel frisch auf und drücke die Schnittfläche einige Minuten sanft auf den Stich. Der Saft fühlt sich angenehm kühl an und wird in vielen Familien so genutzt. Wasch die Haut danach mit klarem Wasser ab.',
          'Nicht in der Nähe der Augen und nicht auf offener Haut verwenden.')
    ],
    pflanzen: ['spitzwegerich', 'zwiebel', 'hamamelis'],
    arzt:
        'Schwillt die Stelle über mehr als zehn Zentimeter an oder wird sie nach einem Tag heißer und röter, geh innerhalb eines Tages hin.\n\nZieht ein roter Streifen vom Stich weg oder bekommst du Fieber, brauchst du noch am selben Tag Hilfe.\n\nWächst nach einem Zeckenstich in den nächsten Tagen oder Wochen ein roter Ring, geh innerhalb weniger Tage zum Arzt.\n\nHattest du nach einem Stich schon einmal Ausschlag am ganzen Körper, lass dich in den nächsten Wochen auf eine Allergie testen.',
    notruf:
        'Bei Stichen in Mund oder Hals, Atemnot, Schwindel, Schwellung im Gesicht oder Ausschlag am ganzen Körper ruf sofort die 112. Benutze ein Notfallset, wenn du eines hast.',
  ),
  HausmittelThema(
    id: 'trockene_haut',
    name: 'Trockene Haut',
    kurz:
        'Kälte, Heizungsluft und heißes Duschen nehmen der Haut Fett und Wasser. Weniger waschen und richtig cremen bringt oft schnell Erleichterung.',
    mittel: [
      Hausmittel(
          'Kurz und lauwarm duschen',
          'Dusche höchstens fünf bis zehn Minuten mit lauwarmem Wasser. Nimm ein mildes Waschmittel ohne Duftstoffe und nur dort, wo du es wirklich brauchst. Tupfe dich danach trocken, statt zu rubbeln. Jeden Tag musst du nicht duschen.',
          'Desinfektionsmittel und Spülmittel trocknen die Hände stark aus. Trage beim Putzen Handschuhe.'),
      Hausmittel(
          'Auf feuchte Haut cremen',
          'Trage innerhalb von drei Minuten nach dem Duschen eine fettreiche Creme ohne Duftstoffe auf. So schließt du das Wasser in der Haut ein. Creme Hände und Schienbeine abends noch einmal ein und zieh über Nacht dünne Baumwollhandschuhe an.',
          'Probiere neue Cremes erst einige Tage in der Armbeuge aus.'),
      Hausmittel(
          'Haferbad',
          'Fülle eine Tasse feine Haferflocken in einen Baumwollstrumpf und knote ihn zu. Häng ihn unter das einlaufende lauwarme Wasser und drücke ihn aus, bis es milchig wird. Bade zehn bis fünfzehn Minuten darin und creme dich danach ein.',
          'Die Wanne wird rutschig, also steig vorsichtig heraus. Nicht bei einer Haferallergie.'),
      Hausmittel(
          'Luft und Kleidung',
          'Heize im Winter nur mäßig und lüfte mehrmals täglich kurz. Trage weiche Baumwolle direkt auf der Haut und Wolle erst darüber. Schütze Gesicht und Hände draußen mit Creme, Schal und Handschuhen. Trinke über den Tag verteilt genug Wasser.',
          'Wird die Haut trotz guter Pflege über Wochen nicht besser, kann auch eine Krankheit dahinterstecken.')
    ],
    pflanzen: ['ringelblume', 'hamamelis', 'aloe', 'malve'],
    arzt:
        'Juckt die Haut länger als zwei Wochen oder so stark, dass du nicht schlafen kannst, geh zum Arzt.\n\nReißt sie ein, nässt sie oder bilden sich gelbe Krusten, lass sie innerhalb von ein bis zwei Tagen anschauen.\n\nBei Babys mit rauen, roten Stellen hol dir innerhalb einer Woche Rat in der Kinderarztpraxis.\n\nBist du gleichzeitig ständig durstig, sehr müde oder nimmst ab, lass in den nächsten Tagen Blutzucker und Schilddrüse prüfen.',
    notruf: '',
  ),
];
