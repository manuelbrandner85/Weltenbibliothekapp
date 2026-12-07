// What each tarot card says in plain sentences: upright, then reversed.

import 'tarot_minor_arcana.dart';

extension TarotCardSentence on TarotCard {
  String sentence({bool reversed = false}) =>
      _sentences[fullId]![reversed ? 1 : 0];
}

/// Tells what a place in a spread stands for.
const tarotPositionTexts = {
  'Heute': 'Das begleitet dich heute.',
  'Vergangenheit': 'Das wirkt von früher nach.',
  'Gegenwart': 'Das prägt deine Lage gerade jetzt.',
  'Zukunft': 'Dahin kann es sich entwickeln, wenn du so weitergehst.',
  'Herausforderung': 'Das fordert dich im Moment heraus.',
  'Wurzel/Vergangenheit': 'Daraus ist die Sache entstanden.',
  'Mögliche Zukunft': 'Das ist möglich, aber noch offen.',
  'Bewusstes Ziel': 'Das möchtest du gern erreichen.',
  'Nahe Zukunft': 'Das kann als Nächstes kommen.',
  'Dein Standpunkt': 'So stehst du selbst zu der Sache.',
  'Äußere Einflüsse': 'Das kommt von anderen oder von außen dazu.',
  'Hoffnung/Furcht': 'Das hoffst du, oder du fürchtest es ein wenig.',
  'Endergebnis': 'Darauf läuft es hinaus, wenn du nichts änderst.',
  'Du': 'So gehst du gerade in diese Beziehung.',
  'Der andere Mensch': 'So kann es dem anderen Menschen gerade gehen.',
  'Eure Verbindung': 'Das ist zwischen euch.',
  'Was du brauchst': 'Das würde dir guttun.',
  'Was der andere braucht':
      'Das könnte dem anderen guttun. Frag am besten nach.',
};

const _sentences = {
  'major_0': [
    'Etwas Neues beginnt, und du darfst neugierig losgehen. Du musst noch nicht alles wissen.',
    'Du springst vielleicht zu schnell oder weichst einer Verantwortung aus. Schau erst hin, dann geh los.',
  ],
  'major_1': [
    'Du hast alles, was du für den ersten Schritt brauchst. Jetzt zählt, dass du es auch nutzt.',
    'Deine Kraft verteilt sich auf zu viele Dinge. Such dir eine Sache aus und bleib dabei.',
  ],
  'major_2': [
    'Du weißt schon mehr, als du dir zutraust. Nimm dir Ruhe und hör auf dein Gefühl.',
    'Du überhörst gerade deine innere Stimme. Frag weniger andere und mehr dich selbst.',
  ],
  'major_3': [
    'Es ist eine gute Zeit zum Wachsen, Genießen und Gestalten. Was du pflegst, gedeiht.',
    'Du kümmerst dich vielleicht um alle, nur nicht um dich. Lass auch anderen Raum zum Wachsen.',
  ],
  'major_4': [
    'Klare Regeln und ein Plan geben dir Halt. Du darfst Verantwortung übernehmen und Grenzen setzen.',
    'Zu viel Kontrolle macht es gerade eng. Lockere eine Regel, die niemandem mehr hilft.',
  ],
  'major_5': [
    'Ein bewährter Weg oder ein erfahrener Mensch kann dir helfen. Du musst nicht alles neu erfinden.',
    'Eine alte Regel passt nicht mehr zu dir. Prüf selbst, was du wirklich glaubst.',
  ],
  'major_6': [
    'Du stehst vor einer Wahl, die zu deinen Werten passen soll. Entscheide mit dem Herzen und steh dazu.',
    'Etwas zwischen dir und einem Menschen oder zwischen Kopf und Herz stimmt nicht überein. Sprich es an.',
  ],
  'major_7': [
    'Du kommst voran, wenn du dein Ziel im Blick behältst. Halte die Zügel ruhig in der Hand.',
    'Es zieht dich in verschiedene Richtungen. Halte kurz an und entscheide, wohin du willst.',
  ],
  'major_8': [
    'Mit Geduld und Freundlichkeit erreichst du gerade mehr als mit Druck. Du bist stärker, als du denkst.',
    'Du zweifelst an dir, oder die Wut übernimmt das Steuer. Sei erst einmal gut zu dir selbst.',
  ],
  'major_9': [
    'Ein Rückzug tut dir gut. In der Stille findest du deine eigene Antwort.',
    'Du bist vielleicht zu lange mit allem allein. Lass jemanden wieder ein Stück näher.',
  ],
  'major_10': [
    'Etwas dreht sich, und das ist nicht ganz in deiner Hand. Geh mit und nutz den neuen Schwung.',
    'Du stemmst dich gegen eine Veränderung, die schon begonnen hat. Frag dich, was du selbst beeinflussen kannst.',
  ],
  'major_11': [
    'Es geht um Ehrlichkeit und einen fairen Ausgleich. Schau dir beide Seiten in Ruhe an.',
    'Etwas fühlt sich unfair an, oder ein Urteil fiel zu schnell. Prüf die Tatsachen noch einmal.',
  ],
  'major_12': [
    'Eine Pause ist jetzt kein Verlust. Aus einem anderen Blickwinkel sieht die Sache neu aus.',
    'Du wartest oder opferst dich, obwohl es nichts mehr bringt. Du darfst loslassen und dich bewegen.',
  ],
  'major_13': [
    'Ein Abschnitt geht zu Ende und macht Platz für etwas Neues. Die Karte meint einen Wandel, keinen wirklichen Tod.',
    'Du hältst an etwas fest, das eigentlich vorbei ist. Nimm in Ruhe Abschied, Stück für Stück.',
  ],
  'major_14': [
    'Die Mitte ist gerade dein bester Platz. Mische in kleinen Schritten, bis es passt.',
    'Von einer Sache ist es zu viel geworden. Nimm etwas Tempo heraus.',
  ],
  'major_15': [
    'Eine Gewohnheit oder Bindung hält dich fester, als dir guttut. Die Kette ist lockerer, als sie aussieht.',
    'Du löst dich gerade aus einem alten Muster. Bleib dran, auch wenn es ungewohnt ist.',
  ],
  'major_16': [
    'Etwas, das nicht mehr trägt, kommt ins Wanken. Danach siehst du klarer, worauf du bauen kannst.',
    'Du schiebst eine nötige Veränderung vor dir her. Ein kleiner ehrlicher Schritt macht es leichter.',
  ],
  'major_17': [
    'Nach einer schweren Zeit wird es heller. Du darfst wieder hoffen und dir etwas wünschen.',
    'Dir fehlt gerade die Zuversicht. Such dir heute eine kleine Sache, die dir guttut.',
  ],
  'major_18': [
    'Nicht alles ist so, wie es gerade wirkt. Warte mit der Entscheidung, bis du klarer siehst.',
    'Der Nebel lichtet sich. Eine Sorge zeigt sich kleiner, als sie schien.',
  ],
  'major_19': [
    'Es ist Zeit für Freude, Wärme und Offenheit. Zeig ruhig, was dir gelungen ist.',
    'Die Freude ist da, nur etwas verdeckt. Schau auf das, was heute schon gut ist.',
  ],
  'major_20': [
    'Du hörst einen Ruf, etwas zu ändern. Zieh ehrlich Bilanz und fang neu an.',
    'Du bist zu streng mit dir. Ein alter Fehler muss nicht über heute bestimmen.',
  ],
  'major_21': [
    'Etwas rundet sich ab, und du darfst stolz sein. Danach beginnt ein neuer Kreis.',
    'Es fehlt noch ein letztes Stück bis zum Abschluss. Bring eine offene Sache zu Ende.',
  ],
  'wands_1': [
    'Ein neuer Funke ist da. Folge der Idee, solange sie dich begeistert.',
    'Die Idee will noch nicht zünden. Gib ihr Zeit und fang kleiner an.',
  ],
  'wands_2': [
    'Du überlegst, wohin es gehen soll. Schau weit voraus und entscheide dich dann.',
    'Du zögerst vor dem Sprung. Ein kleiner Test nimmt dir die Angst.',
  ],
  'wands_3': [
    'Was du begonnen hast, ist unterwegs. Du darfst größer denken.',
    'Es dauert länger als gedacht. Prüf den Plan und bleib geduldig.',
  ],
  'wands_4': [
    'Es gibt einen Grund zum Feiern. Teil ihn mit Menschen, die dir nahe sind.',
    'Du übersiehst einen Erfolg, oder zu Hause ist es unruhig. Halte kurz inne und schau, was gut ist.',
  ],
  'wands_5': [
    'Verschiedene Meinungen prallen aufeinander. Ein fairer Streit kann die Sache besser machen.',
    'Du gehst einem Streit aus dem Weg. Sag ruhig, was dir wichtig ist.',
  ],
  'wands_6': [
    'Deine Mühe wird gesehen. Nimm das Lob an.',
    'Der Beifall fehlt, oder er ist dir zu wichtig geworden. Frag dich, ob du selbst zufrieden bist.',
  ],
  'wands_7': [
    'Du musst deinen Standpunkt verteidigen. Bleib ruhig und steh zu dir.',
    'Es ist dir gerade zu viel Gegenwind. Such dir aus, welcher Kampf sich lohnt.',
  ],
  'wands_8': [
    'Jetzt geht es schnell voran. Antworte zügig und halte die Augen offen.',
    'Etwas stockt, oder eine Nachricht kam falsch an. Frag lieber einmal nach.',
  ],
  'wands_9': [
    'Du bist müde, aber fast am Ziel. Eine Reserve hast du noch.',
    'Du rechnest überall mit Angriffen und bist erschöpft. Ruh dich aus, bevor du weitermachst.',
  ],
  'wands_10': [
    'Du trägst gerade sehr viel. Schau, was davon wirklich deine Aufgabe ist.',
    'Die Last ist zu schwer geworden. Gib etwas ab und bitte um Hilfe.',
  ],
  'wands_11': [
    'Deine Neugier ist geweckt. Probier etwas aus, ohne dass es perfekt sein muss.',
    'Viele Ideen, aber noch kein Plan. Wähle eine und schreib den ersten Schritt auf.',
  ],
  'wands_12': [
    'Du willst los, und die Kraft dafür ist da. Nutz den Schwung.',
    'Du bist ungeduldig und handelst schnell aus Ärger. Atme einmal durch, bevor du losstürmst.',
  ],
  'wands_13': [
    'Du strahlst Wärme und Selbstvertrauen aus. Andere lassen sich gern von dir anstecken.',
    'Eifersucht oder der Wunsch nach Beachtung stören dich. Besinn dich auf das, was du kannst.',
  ],
  'wands_14': [
    'Du hast eine klare Vorstellung und kannst andere mitnehmen. Geh voran.',
    'Du drängst andere vielleicht zu sehr. Hör erst zu, dann entscheide.',
  ],
  'cups_1': [
    'Dein Herz öffnet sich für etwas Neues. Lass das Gefühl zu.',
    'Ein Gefühl staut sich an. Sprich es aus oder schreib es auf.',
  ],
  'cups_2': [
    'Zwei Menschen begegnen sich auf Augenhöhe. Nähe wächst, wenn beide geben.',
    'Das Geben und Nehmen ist aus dem Gleichgewicht. Redet darüber, was jeder braucht.',
  ],
  'cups_3': [
    'Freunde und gemeinsames Lachen tun dir gut. Melde dich bei ihnen.',
    'Es wird viel geredet, aber wenig gesagt. Such die Menschen, bei denen du echt sein kannst.',
  ],
  'cups_4': [
    'Du bist gelangweilt oder unzufrieden. Vielleicht übersiehst du ein gutes Angebot.',
    'Deine Lust kehrt zurück. Greif zu, wenn dir jemand die Hand reicht.',
  ],
  'cups_5': [
    'Du trauerst um etwas Verlorenes. Das darf sein, und nicht alles ist weg.',
    'Der Schmerz lässt langsam nach. Du kannst wieder nach vorn schauen.',
  ],
  'cups_6': [
    'Eine schöne Erinnerung meldet sich. Sie zeigt dir, was dir einmal Freude gemacht hat.',
    'Du lebst viel in dem, was früher war. Hol ein Stück davon ins Heute.',
  ],
  'cups_7': [
    'Es gibt viele Möglichkeiten und viele Träume. Prüf, was davon wirklich zu dir passt.',
    'Du siehst klarer, was du willst. Jetzt kannst du dich entscheiden.',
  ],
  'cups_8': [
    'Du lässt etwas zurück, das dich nicht mehr erfüllt. Der Weg weiter ist richtig.',
    'Du bleibst aus Angst vor dem Wechsel. Frag dich, was dich wirklich hält.',
  ],
  'cups_9': [
    'Ein Wunsch erfüllt sich, oder du bist einfach zufrieden. Genieß es.',
    'Du hast viel, und trotzdem fehlt etwas. Frag dich, was dich wirklich satt macht.',
  ],
  'cups_10': [
    'Es ist Wärme da, in der Familie oder unter Freunden. Zeig, dass du dankbar bist.',
    'In der Familie knirscht es. Ein erstes freundliches Wort kann viel ändern.',
  ],
  'cups_11': [
    'Eine Idee oder ein Gefühl überrascht dich. Nimm es spielerisch auf.',
    'Du träumst dich gerade weg oder bist schnell verletzt. Komm mit einem kleinen Schritt zurück ins Heute.',
  ],
  'cups_12': [
    'Eine Einladung des Herzens steht im Raum. Folge ihr mit offenen Augen.',
    'Die Stimmung schwankt, und Worte halten nicht, was sie versprechen. Schau auf die Taten.',
  ],
  'cups_13': [
    'Du spürst genau, was andere brauchen. Schenk dir selbst dasselbe Mitgefühl.',
    'Die Gefühle anderer werden dir zu viel. Du darfst dich abgrenzen.',
  ],
  'cups_14': [
    'Du bleibst ruhig, auch wenn es um dich stürmt. Deine Besonnenheit hilft allen.',
    'Gefühle werden versteckt oder als Druckmittel benutzt. Bleib ehrlich, auch zu dir.',
  ],
  'swords_1': [
    'Ein klarer Gedanke bringt den Durchbruch. Sprich die Wahrheit freundlich aus.',
    'Im Kopf ist es gerade durcheinander. Schreib alles auf und sortier es dann.',
  ],
  'swords_2': [
    'Du schiebst eine Entscheidung auf, weil beide Seiten gleich schwer wiegen. Du darfst die Augen öffnen.',
    'Eine neue Information hilft dir weiter. Jetzt fällt die Entscheidung leichter.',
  ],
  'swords_3': [
    'Etwas tut weh. Lass den Kummer zu und such dir jemanden, der zuhört.',
    'Die Wunde beginnt zu heilen. Sei weiter sanft mit dir.',
  ],
  'swords_4': [
    'Du brauchst Ruhe. Eine Pause bringt dich jetzt weiter als noch mehr Einsatz.',
    'Du kommst nicht zur Ruhe. Leg heute früher alles weg und schlaf dich aus.',
  ],
  'swords_5': [
    'Ein Streit hat Verlierer auf beiden Seiten. Frag dich, ob du recht haben oder Frieden willst.',
    'Eine Versöhnung ist möglich. Mach den ersten Schritt, wenn er sich richtig anfühlt.',
  ],
  'swords_6': [
    'Du bist auf dem Weg in ruhigeres Wasser. Es wird Schritt für Schritt leichter.',
    'Altes Gepäck hält dich noch zurück. Klär eine Sache, dann geht es weiter.',
  ],
  'swords_7': [
    'Jemand spielt nicht mit offenen Karten, oder du gehst einen Umweg. Klugheit ist gut, Ehrlichkeit besser.',
    'Dein Gewissen meldet sich. Ein offenes Wort macht dich freier.',
  ],
  'swords_8': [
    'Du fühlst dich gefangen, doch ein Teil der Fesseln sind Gedanken. Es gibt einen Ausweg.',
    'Du siehst wieder Möglichkeiten. Nimm die erste, die sich leicht anfühlt.',
  ],
  'swords_9': [
    'Sorgen halten dich wach. Nachts wirken sie größer, als sie bei Tag sind.',
    'Das Schwerste liegt hinter dir. Sprich mit jemandem über das, was noch drückt.',
  ],
  'swords_10': [
    'Ein Tiefpunkt ist erreicht, und damit ist auch die Wende nah. Du musst da nicht allein durch.',
    'Du kommst wieder auf die Beine. Geh es langsam an.',
  ],
  'swords_11': [
    'Du bist wach und neugierig. Stell Fragen und prüf, was du hörst.',
    'Worte werden gerade schnell spitz. Überleg kurz, bevor du etwas weitersagst.',
  ],
  'swords_12': [
    'Du denkst und handelst schnell. Das hilft, wenn das Ziel klar ist.',
    'Du gehst mit dem Kopf durch die Wand. Nimm Rücksicht und etwas Tempo heraus.',
  ],
  'swords_13': [
    'Du siehst klar und lässt dir nichts vormachen. Sag ehrlich, was du denkst.',
    'Alte Enttäuschung macht dich hart. Lass ein wenig Wärme zu.',
  ],
  'swords_14': [
    'Ein kühler Kopf und faire Regeln bringen die Lösung. Entscheide nach den Tatsachen.',
    'Der Verstand will alles bestimmen. Frag auch, wie es den anderen damit geht.',
  ],
  'pentacles_1': [
    'Eine handfeste Chance liegt vor dir, vielleicht bei Arbeit oder Geld. Pflanz den Samen.',
    'Eine Gelegenheit passt nicht oder ist vorbei. Rechne nach, bevor du zusagst.',
  ],
  'pentacles_2': [
    'Du jonglierst mit mehreren Aufgaben. Das klappt, wenn du beweglich bleibst.',
    'Es sind zu viele Bälle in der Luft. Leg einen davon ab.',
  ],
  'pentacles_3': [
    'Gemeinsam entsteht etwas Gutes. Dein Können wird gebraucht.',
    'Im Team läuft es nicht rund. Klärt, wer was macht.',
  ],
  'pentacles_4': [
    'Du hältst zusammen, was du hast. Sicherheit tut gut, solange sie dich nicht einengt.',
    'Du hältst sehr fest. Gib etwas aus der Hand und schau, was passiert.',
  ],
  'pentacles_5': [
    'Es ist gerade knapp, oder du fühlst dich allein. Hilfe ist näher, als du denkst.',
    'Es geht wieder aufwärts. Nimm Unterstützung an.',
  ],
  'pentacles_6': [
    'Geben und Nehmen sind im Fluss. Teil, was du übrig hast, und nimm an, was du brauchst.',
    'Eine Hilfe hat einen Haken, oder nur einer gibt. Sprecht über die Erwartungen.',
  ],
  'pentacles_7': [
    'Du hast gesät, jetzt braucht es Geduld. Schau, was gut wächst.',
    'Das Warten fällt dir schwer. Prüf, ob sich die Mühe noch lohnt.',
  ],
  'pentacles_8': [
    'Übung macht dich besser. Bleib mit Sorgfalt bei deiner Arbeit.',
    'Du feilst zu lange, oder die Arbeit langweilt dich. Gut genug darf reichen.',
  ],
  'pentacles_9': [
    'Du stehst auf eigenen Füßen. Genieß, was du dir aufgebaut hast.',
    'Außen ist alles da, innen fehlt Gesellschaft. Lade jemanden ein.',
  ],
  'pentacles_10': [
    'Etwas hat Bestand, in der Familie oder beim Besitz. Denk langfristig.',
    'In der Familie geht es um Geld oder Erwartungen. Redet früh und offen darüber.',
  ],
  'pentacles_11': [
    'Du lernst etwas Nützliches. Fang praktisch an.',
    'Du schiebst das Lernen vor dir her. Eine Viertelstunde heute reicht.',
  ],
  'pentacles_12': [
    'Schritt für Schritt kommst du an. Auf dich ist Verlass.',
    'Du steckst in der Routine fest. Ändere eine Kleinigkeit.',
  ],
  'pentacles_13': [
    'Du sorgst gut für dich und andere. Mach es dir gemütlich.',
    'Du kümmerst dich um alles und vergisst dich selbst. Dein Wert hängt nicht am Besitz.',
  ],
  'pentacles_14': [
    'Du gehst klug mit Geld und Zeit um. Deine Ruhe gibt anderen Sicherheit.',
    'Arbeit oder Geld nehmen zu viel Raum ein. Plan heute eine Stunde ohne beides.',
  ],
};
