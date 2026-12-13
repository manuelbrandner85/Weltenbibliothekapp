// What you see on the cards of Pamela Colman Smith, and what they say for love,
// work and as advice. Written for this app. The scans are from Wikimedia.

import 'akten/akten_modell.dart';
import 'tarot_minor_arcana.dart';

class TarotDeutung {
  const TarotDeutung(this.bild, this.aufrecht, this.umgekehrt);

  /// What the original card of 1910 shows.
  final String bild;
  final TarotRat aufrecht;
  final TarotRat umgekehrt;
}

class TarotRat {
  const TarotRat(this.liebe, this.arbeit, this.rat);

  final String liebe;
  final String arbeit;
  final String rat;
}

extension TarotCardOriginal on TarotCard {
  TarotDeutung get deutung => tarotDeutungen[fullId]!;

  AktenBild get original {
    final o = _scans[fullId]!;
    return AktenBild(
      datei: 'tarot/$fullId.webp',
      breite: o.breite,
      hoehe: 900,
      text: '$name ($nameEn), Originalkarte von 1910.',
      herkunft: 'Pamela Colman Smith, gemeinfrei',
      url: 'https://commons.wikimedia.org/wiki/File:${o.seite}',
    );
  }
}

class _Scan {
  const _Scan(this.seite, this.breite);

  /// File name on Commons.
  final String seite;
  final int breite;
}

const _scans = <String, _Scan>{
  'major_0': _Scan('RWS_Tarot_00_Fool.jpg', 537),
  'major_1': _Scan('RWS_Tarot_01_Magician.jpg', 519),
  'major_2': _Scan('RWS_Tarot_02_High_Priestess.jpg', 524),
  'major_3': _Scan('RWS_Tarot_03_Empress.jpg', 527),
  'major_4': _Scan('RWS_Tarot_04_Emperor.jpg', 524),
  'major_5': _Scan('RWS_Tarot_05_Hierophant.jpg', 522),
  'major_6': _Scan('RWS_Tarot_06_Lovers.jpg', 526),
  'major_7': _Scan('RWS_Tarot_07_Chariot.jpg', 521),
  'major_8': _Scan('RWS_Tarot_08_Strength.jpg', 522),
  'major_9': _Scan('RWS_Tarot_09_Hermit.jpg', 527),
  'major_10': _Scan('RWS_Tarot_10_Wheel_of_Fortune.jpg', 517),
  'major_11': _Scan('RWS_Tarot_11_Justice.jpg', 522),
  'major_12': _Scan('RWS_Tarot_12_Hanged_Man.jpg', 512),
  'major_13': _Scan('RWS_Tarot_13_Death.jpg', 521),
  'major_14': _Scan('RWS_Tarot_14_Temperance.jpg', 518),
  'major_15': _Scan('RWS_Tarot_15_Devil.jpg', 511),
  'major_16': _Scan('RWS_Tarot_16_Tower.jpg', 520),
  'major_17': _Scan('RWS_Tarot_17_Star.jpg', 522),
  'major_18': _Scan('RWS_Tarot_18_Moon.jpg', 521),
  'major_19': _Scan('RWS_Tarot_19_Sun.jpg', 522),
  'major_20': _Scan('RWS_Tarot_20_Judgement.jpg', 523),
  'major_21': _Scan('RWS_Tarot_21_World.jpg', 521),
  'wands_1': _Scan('Wands01.jpg', 518),
  'wands_2': _Scan('Wands02.jpg', 523),
  'wands_3': _Scan('Wands03.jpg', 517),
  'wands_4': _Scan('Wands04.jpg', 519),
  'wands_5': _Scan('Wands05.jpg', 519),
  'wands_6': _Scan('Wands06.jpg', 524),
  'wands_7': _Scan('Wands07.jpg', 520),
  'wands_8': _Scan('Wands08.jpg', 523),
  'wands_9': _Scan('Wands09.jpg', 522),
  'wands_10': _Scan('Wands10.jpg', 516),
  'wands_11': _Scan('Wands11.jpg', 520),
  'wands_12': _Scan('Wands12.jpg', 523),
  'wands_13': _Scan('Wands13.jpg', 524),
  'wands_14': _Scan('Wands14.jpg', 517),
  'cups_1': _Scan('Cups01.jpg', 521),
  'cups_2': _Scan('Cups02.jpg', 520),
  'cups_3': _Scan('Cups03.jpg', 524),
  'cups_4': _Scan('Cups04.jpg', 524),
  'cups_5': _Scan('Cups05.jpg', 526),
  'cups_6': _Scan('Cups06.jpg', 523),
  'cups_7': _Scan('Cups07.jpg', 520),
  'cups_8': _Scan('Cups08.jpg', 522),
  'cups_9': _Scan('Cups09.jpg', 522),
  'cups_10': _Scan('Cups10.jpg', 520),
  'cups_11': _Scan('Cups11.jpg', 523),
  'cups_12': _Scan('Cups12.jpg', 520),
  'cups_13': _Scan('Cups13.jpg', 522),
  'cups_14': _Scan('Cups14.jpg', 526),
  'swords_1': _Scan('Swords01.jpg', 520),
  'swords_2': _Scan('Swords02.jpg', 526),
  'swords_3': _Scan('Swords03.jpg', 517),
  'swords_4': _Scan('Swords04.jpg', 524),
  'swords_5': _Scan('Swords05.jpg', 520),
  'swords_6': _Scan('Swords06.jpg', 521),
  'swords_7': _Scan('Swords07.jpg', 522),
  'swords_8': _Scan('Swords08.jpg', 522),
  'swords_9': _Scan('Swords09.jpg', 522),
  'swords_10': _Scan('Swords10.jpg', 519),
  'swords_11': _Scan('Swords11.jpg', 519),
  'swords_12': _Scan('Swords12.jpg', 521),
  'swords_13': _Scan('Swords13.jpg', 517),
  'swords_14': _Scan('Swords14.jpg', 524),
  'pentacles_1': _Scan('Pents01.jpg', 520),
  'pentacles_2': _Scan('Pents02.jpg', 521),
  'pentacles_3': _Scan('Pents03.jpg', 524),
  'pentacles_4': _Scan('Pents04.jpg', 520),
  'pentacles_5': _Scan('Pents05.jpg', 521),
  'pentacles_6': _Scan('Pents06.jpg', 520),
  'pentacles_7': _Scan('Pents07.jpg', 522),
  'pentacles_8': _Scan('Pents08.jpg', 524),
  'pentacles_9': _Scan('Pents09.jpg', 519),
  'pentacles_10': _Scan('Pents10.jpg', 523),
  'pentacles_11': _Scan('Pents11.jpg', 521),
  'pentacles_12': _Scan('Pents12.jpg', 521),
  'pentacles_13': _Scan('Pents13.jpg', 520),
  'pentacles_14': _Scan('Pents14.jpg', 519),
};

const tarotDeutungen = <String, TarotDeutung>{
  'major_0': TarotDeutung(
    'Ein junger Mensch steht am Rand einer Klippe und schaut zum Himmel, '
    'hinter ihm die Sonne. Er trägt ein Bündel am Stab, in der Hand eine '
    'weiße Rose, und ein weißer Hund springt neben ihm.',
    TarotRat(
      'Eine frische Begegnung oder ein neuer Ton in der Beziehung. Geh offen '
          'darauf zu.',
      'Du darfst etwas ausprobieren, das du noch nie gemacht hast.',
      'Geh los, aber schau auch auf den Weg.',
    ),
    TarotRat(
      'Jemand spielt mit Gefühlen oder will sich nicht festlegen.',
      'Ein Plan ist noch zu unfertig, um alles darauf zu setzen.',
      'Stell dir vor dem Sprung eine Frage: Was passiert, wenn es schiefgeht?',
    ),
  ),
  'major_1': TarotDeutung(
    'Ein Mann hebt einen Stab zum Himmel und zeigt mit der anderen Hand zur '
    'Erde. Vor ihm auf dem Tisch liegen Kelch, Schwert, Münze und Stab, über '
    'seinem Kopf schwebt eine liegende Acht.',
    TarotRat(
      'Wer den ersten Schritt macht, hat jetzt gute Karten.',
      'Du hast das Können und die Mittel. Zeig, was du daraus machst.',
      'Nutz, was schon auf deinem Tisch liegt.',
    ),
    TarotRat(
      'Schöne Worte reichen nicht. Achte darauf, was jemand wirklich tut.',
      'Du verzettelst dich, oder jemand verspricht mehr, als er halten kann.',
      'Nimm dir eine Aufgabe vor und leg die anderen weg.',
    ),
  ),
  'major_2': TarotDeutung(
    'Eine Frau in blauem Gewand sitzt zwischen einer schwarzen und einer '
    'weißen Säule. Auf ihrem Schoß liegt eine halb verdeckte Schriftrolle, '
    'zu ihren Füßen ein Halbmond.',
    TarotRat(
      'Zwischen euch ist etwas, das noch niemand ausgesprochen hat. Lass ihm '
          'Zeit.',
      'Beobachte erst und sprich später. Es gibt noch etwas, das du nicht '
          'weißt.',
      'Vertrau deiner leisen Ahnung.',
    ),
    TarotRat(
      'Geheimnisse stehen zwischen euch. Frag behutsam nach.',
      'Wichtige Informationen fehlen oder werden zurückgehalten.',
      'Zieh dich kurz zurück, bevor du andere nach ihrer Meinung fragst.',
    ),
  ),
  'major_3': TarotDeutung(
    'Eine gekrönte Frau sitzt auf weichen Kissen im Freien. Vor ihr steht '
    'reifes Korn, hinter ihr wächst ein Wald, und ein Herz mit dem Zeichen '
    'der Venus lehnt an ihrem Sitz.',
    TarotRat(
      'Zärtlichkeit, Nähe und Genuss haben Platz. Auch Familie kann ein '
          'Thema werden.',
      'Ein Vorhaben gedeiht, wenn du es pflegst wie einen Garten.',
      'Gönn dir etwas Schönes und gib den Dingen Zeit zum Wachsen.',
    ),
    TarotRat(
      'Fürsorge wird zu eng, oder einer gibt viel mehr als der andere.',
      'Die Ideen fließen gerade nicht. Das geht vorbei.',
      'Kümmere dich heute zuerst um dich selbst.',
    ),
  ),
  'major_4': TarotDeutung(
    'Ein bärtiger Herrscher in Rüstung und rotem Mantel sitzt auf einem '
    'Steinthron mit Widderköpfen. Hinter ihm stehen kahle Berge.',
    TarotRat(
      'Verlässlichkeit zählt jetzt mehr als große Gefühle.',
      'Ordnung, Plan und klare Zuständigkeiten bringen dich weiter.',
      'Sag deutlich, was gilt, und steh dazu.',
    ),
    TarotRat(
      'Einer bestimmt, der andere passt sich an. Redet über Augenhöhe.',
      'Starre Regeln oder ein strenger Chef bremsen dich.',
      'Gib ein Stück Kontrolle ab und schau, was geschieht.',
    ),
  ),
  'major_5': TarotDeutung(
    'Ein Geistlicher mit dreifacher Krone sitzt zwischen zwei Säulen und '
    'hebt die Hand zum Segen. Zwei Mönche knien vor ihm, zu seinen Füßen '
    'liegen gekreuzte Schlüssel.',
    TarotRat(
      'Gemeinsame Werte tragen euch. Eine Bindung kann fester werden.',
      'Lerne von jemandem, der den Weg schon gegangen ist.',
      'Hol dir einen guten Rat, bevor du ganz von vorn anfängst.',
    ),
    TarotRat(
      'Erwartungen der Familie oder der Umgebung stören eure eigene Art.',
      'Etwas wird so gemacht, weil es immer so war. Prüf, ob es noch passt.',
      'Trenne, was du glaubst, von dem, was man dir beigebracht hat.',
    ),
  ),
  'major_6': TarotDeutung(
    'Ein Mann und eine Frau stehen nackt unter einem großen Engel. Hinter '
    'ihr windet sich eine Schlange um einen Baum, hinter ihm brennen Flammen '
    'an einem Baum.',
    TarotRat(
      'Eine echte Verbindung und der Wunsch, sich füreinander zu entscheiden.',
      'Du musst wählen. Nimm den Weg, hinter dem du stehen kannst.',
      'Entscheide mit ganzem Herzen oder noch gar nicht.',
    ),
    TarotRat(
      'Ihr wollt gerade Verschiedenes. Sprecht es aus, bevor es Abstand '
          'schafft.',
      'Eine Aufgabe oder ein Team passt nicht zu deinen Werten.',
      'Frag dich, was du wählen würdest, wenn niemand zuschaut.',
    ),
  ),
  'major_7': TarotDeutung(
    'Ein gerüsteter Wagenlenker steht unter einem Baldachin aus Sternen. Vor '
    'seinem Wagen liegen eine schwarze und eine weiße Sphinx, Zügel sind '
    'nicht zu sehen.',
    TarotRat(
      'Ihr kommt voran, wenn beide in dieselbe Richtung wollen.',
      'Mit einem klaren Ziel setzt du dich durch.',
      'Bring deine widersprüchlichen Wünsche auf einen Weg.',
    ),
    TarotRat(
      'Einer zieht, der andere bremst. Klärt erst das Ziel.',
      'Du kämpfst an zu vielen Stellen zugleich.',
      'Halt an und leg die Richtung neu fest.',
    ),
  ),
  'major_8': TarotDeutung(
    'Eine Frau in Weiß schließt sanft das Maul eines Löwen. Über ihrem Kopf '
    'schwebt eine liegende Acht, Blumen schmücken Haar und Gürtel.',
    TarotRat(
      'Geduld und Zärtlichkeit öffnen mehr als Forderungen.',
      'Bleib ruhig, auch wenn es hitzig wird. Das wirkt.',
      'Begegne deiner Wut oder Angst wie einem Tier, das Vertrauen braucht.',
    ),
    TarotRat(
      'Eifersucht oder Selbstzweifel nehmen viel Raum ein.',
      'Du traust dir zu wenig zu, oder du reagierst zu scharf.',
      'Sei heute so geduldig mit dir wie mit einem Kind.',
    ),
  ),
  'major_9': TarotDeutung(
    'Ein alter Mann steht allein auf einem verschneiten Gipfel. In der einen '
    'Hand hält er einen Stab, in der anderen eine Laterne, in der ein Stern '
    'leuchtet.',
    TarotRat(
      'Etwas Abstand hilft dir zu spüren, was du wirklich willst.',
      'Arbeite in Ruhe und prüf die Sache gründlich.',
      'Such dir heute eine stille Stunde.',
    ),
    TarotRat(
      'Rückzug ist zur Mauer geworden. Lass jemanden herein.',
      'Du machst alles allein. Frag jemanden nach seiner Sicht.',
      'Geh wieder unter Menschen, auch wenn es nur kurz ist.',
    ),
  ),
  'major_10': TarotDeutung(
    'Ein großes Rad mit Buchstaben schwebt in den Wolken. Eine Sphinx sitzt '
    'obenauf, eine Schlange gleitet hinab, ein Wesen mit Schakalkopf steigt '
    'auf. In den Ecken lesen vier geflügelte Wesen.',
    TarotRat(
      'Etwas kommt in Bewegung, oft ganz ohne dein Zutun.',
      'Eine Wende oder eine günstige Gelegenheit zeigt sich.',
      'Greif zu, wenn das Rad sich dreht.',
    ),
    TarotRat(
      'Dasselbe Muster kehrt zurück. Schau, welchen Anteil du daran hast.',
      'Es läuft gerade gegen dich. Das bleibt nicht so.',
      'Steuere, was du steuern kannst, und lass den Rest ziehen.',
    ),
  ),
  'major_11': TarotDeutung(
    'Eine gekrönte Gestalt in Rot sitzt zwischen zwei Säulen. In der einen '
    'Hand hält sie ein aufrechtes Schwert, in der anderen eine Waage.',
    TarotRat(
      'Ehrlichkeit und ein faires Geben und Nehmen tragen euch.',
      'Verträge, Absprachen und klare Zahlen sind jetzt wichtig.',
      'Wäge ab und steh dann zu deinem Urteil.',
    ),
    TarotRat(
      'Alte Rechnungen werden aufgemacht. Das hilft niemandem.',
      'Etwas ist ungerecht verteilt. Sprich es sachlich an.',
      'Prüf zuerst, ob du beide Seiten wirklich kennst.',
    ),
  ),
  'major_12': TarotDeutung(
    'Ein Mann hängt an einem Fuß kopfüber an einem Baum in Form eines T. '
    'Sein Gesicht ist ruhig, und um seinen Kopf leuchtet ein Schein.',
    TarotRat(
      'Warten ist gerade besser als drängen.',
      'Eine Sache steckt fest. Schau sie einmal von der anderen Seite an.',
      'Lass für einen Tag alles so stehen, wie es ist.',
    ),
    TarotRat(
      'Du opferst dich für jemanden, der es gar nicht merkt.',
      'Du wartest auf ein Zeichen, das nicht kommt.',
      'Beende das Warten mit einer kleinen Entscheidung.',
    ),
  ),
  'major_13': TarotDeutung(
    'Ein Skelett in schwarzer Rüstung reitet auf einem weißen Pferd und '
    'trägt eine Fahne mit weißer Rose. Ein König liegt am Boden, ein Kind '
    'schaut zu ihm auf, und am Horizont steht die Sonne.',
    TarotRat(
      'Ein Abschnitt endet. Das kann auch eine alte Art sein, miteinander '
          'umzugehen.',
      'Eine Aufgabe ist vorbei und macht Platz für die nächste.',
      'Verabschiede dich bewusst von dem, was vorbei ist.',
    ),
    TarotRat(
      'Ihr haltet an etwas fest, das beiden nicht mehr guttut.',
      'Du schiebst einen Abschluss auf, der längst fällig ist.',
      'Nimm einen kleinen Abschied, der große wird dadurch leichter.',
    ),
  ),
  'major_14': TarotDeutung(
    'Ein Engel mit roten Flügeln gießt Wasser von einem Kelch in den '
    'anderen. Ein Fuß steht im Wasser, der andere an Land, hinter ihm führt '
    'ein Weg zu einem Licht in den Bergen.',
    TarotRat(
      'Ihr findet ein Maß, das für beide passt.',
      'Mit Geduld und kleinen Anpassungen wird es gut.',
      'Such den Mittelweg und bleib dabei.',
    ),
    TarotRat(
      'Einer von euch bekommt zu viel oder zu wenig.',
      'Arbeit und Pausen sind aus dem Gleichgewicht.',
      'Lass heute eine Sache weg, statt eine neue dazuzunehmen.',
    ),
  ),
  'major_15': TarotDeutung(
    'Ein gehörntes Wesen mit Fledermausflügeln hockt auf einem dunklen '
    'Block. Daran sind ein Mann und eine Frau gekettet, doch die Ketten '
    'hängen locker um ihren Hals.',
    TarotRat(
      'Starke Anziehung, vielleicht auch Abhängigkeit. Schau genau hin, was '
          'dich hält.',
      'Geld oder Druck hält dich an einem Platz, der dir nicht guttut.',
      'Benenne, was dich festhält. Damit lockert sich die Kette schon.',
    ),
    TarotRat(
      'Du befreist dich aus einer Bindung, die zu eng war.',
      'Du erkennst eine schlechte Gewohnheit und kannst sie ändern.',
      'Feiere jeden Tag, an dem du der Versuchung widerstehst.',
    ),
  ),
  'major_16': TarotDeutung(
    'Ein Blitz trifft einen hohen Turm und schlägt die Krone herunter. Zwei '
    'Menschen stürzen hinab, aus den Fenstern schlagen Flammen.',
    TarotRat(
      'Eine plötzliche Wahrheit ändert vieles. Danach wisst ihr, was trägt.',
      'Ein Plan oder eine Struktur bricht zusammen, die schon Risse hatte.',
      'Rette, was dir wichtig ist, und lass den Rest fallen.',
    ),
    TarotRat(
      'Ihr geht einem nötigen Gespräch aus dem Weg.',
      'Du spürst das Wackeln schon. Handle, bevor es einstürzt.',
      'Sprich heute eine unbequeme Wahrheit freundlich aus.',
    ),
  ),
  'major_17': TarotDeutung(
    'Eine nackte Frau kniet am Ufer eines Teiches und gießt Wasser aus zwei '
    'Krügen, einen ins Wasser, einen auf das Land. Über ihr leuchten ein '
    'großer und sieben kleine Sterne.',
    TarotRat(
      'Neues Vertrauen wächst, auch nach einer Enttäuschung.',
      'Deine Idee hat Zukunft. Bleib ihr treu.',
      'Wünsch dir etwas und sag es jemandem.',
    ),
    TarotRat(
      'Du hast die Hoffnung auf Nähe ein wenig verloren. Gib ihr Raum.',
      'Dir fehlt der Antrieb. Erinnere dich, warum du begonnen hast.',
      'Such heute ein kleines gutes Zeichen.',
    ),
  ),
  'major_18': TarotDeutung(
    'Zwischen zwei Türmen scheint der Mond mit einem Gesicht. Ein Hund und '
    'ein Wolf heulen ihn an, und aus dem Wasser kriecht ein Krebs auf einen '
    'langen Weg.',
    TarotRat(
      'Gefühle sind stark, aber noch unklar. Deute nicht zu viel hinein.',
      'Es fehlt Klarheit. Frag nach, bevor du unterschreibst.',
      'Schlaf eine Nacht darüber.',
    ),
    TarotRat(
      'Ein Missverständnis löst sich auf.',
      'Was verschwiegen wurde, kommt ans Licht.',
      'Prüf deine Sorge an den Tatsachen.',
    ),
  ),
  'major_19': TarotDeutung(
    'Ein nacktes Kind reitet auf einem weißen Pferd und trägt eine rote '
    'Fahne. Hinter einer Mauer blühen Sonnenblumen, darüber strahlt eine '
    'große Sonne.',
    TarotRat(
      'Wärme, Lachen und Offenheit. Zeig deine Freude.',
      'Deine Arbeit wird gesehen und macht dir Spaß.',
      'Genieß das Gute, ohne nach dem Haken zu suchen.',
    ),
    TarotRat(
      'Die Freude ist noch da, nur vom Alltag verdeckt.',
      'Ein Erfolg lässt auf sich warten oder wird nicht gelobt.',
      'Geh hinaus ins Licht und nimm jemanden mit.',
    ),
  ),
  'major_20': TarotDeutung(
    'Ein Engel bläst eine Posaune mit einer Fahne. Männer, Frauen und Kinder '
    'stehen mit offenen Armen aus ihren Gräbern auf.',
    TarotRat(
      'Vergeben macht einen neuen Anfang möglich.',
      'Du spürst, was deine eigentliche Aufgabe ist.',
      'Zieh ehrlich Bilanz und folge dem Ruf.',
    ),
    TarotRat(
      'Ein alter Vorwurf steht noch im Raum.',
      'Du verurteilst dich für einen Fehler, aus dem du längst gelernt hast.',
      'Verzeih dir und schreib auf, was du mitnimmst.',
    ),
  ),
  'major_21': TarotDeutung(
    'Eine tanzende Gestalt mit violettem Tuch schwebt in einem Kranz aus '
    'Blättern. In den Ecken sind ein Mensch, ein Adler, ein Stier und ein '
    'Löwe zu sehen.',
    TarotRat(
      'Ihr seid angekommen, oder du bist es bei dir selbst.',
      'Ein großes Vorhaben ist geschafft.',
      'Feiere den Abschluss, bevor du das Nächste beginnst.',
    ),
    TarotRat(
      'Etwas zwischen euch ist noch nicht zu Ende gesprochen.',
      'Kurz vor dem Ziel fehlt ein letzter Schritt.',
      'Schreib auf, was noch offen ist, und erledige das Kleinste zuerst.',
    ),
  ),
  'wands_1': TarotDeutung(
    'Eine Hand kommt aus einer Wolke und hält einen Stab, an dem junge '
    'Blätter sprießen. Unten liegen ein Fluss und eine Burg auf einem Hügel.',
    TarotRat(
      'Es knistert. Ein neues Feuer oder ein neuer Schwung zu zweit.',
      'Eine zündende Idee oder ein neues Angebot.',
      'Fang an, solange die Lust da ist.',
    ),
    TarotRat(
      'Die Leidenschaft braucht gerade Anlauf.',
      'Der Start verzögert sich.',
      'Mach den ersten Schritt kleiner.',
    ),
  ),
  'wands_2': TarotDeutung(
    'Ein Mann steht auf einer Burgmauer, eine kleine Weltkugel in der Hand, '
    'und schaut über Land und Meer. Einen Stab hält er, der andere steht '
    'hinter ihm.',
    TarotRat(
      'Ihr überlegt, wie es weitergehen soll. Träumt ruhig größer.',
      'Du planst den nächsten großen Schritt.',
      'Entscheide dich für eine Richtung.',
    ),
    TarotRat(
      'Einer will weiter, der andere bleiben.',
      'Du planst und planst und beginnst nicht.',
      'Teste deine Idee einen Tag lang.',
    ),
  ),
  'wands_3': TarotDeutung(
    'Ein Mann steht mit dem Rücken zu uns auf einer Anhöhe und blickt über '
    'eine weite Bucht. Drei Stäbe stehen neben ihm in der Erde.',
    TarotRat(
      'Was ihr begonnen habt, wächst. Schaut gemeinsam nach vorn.',
      'Erste Ergebnisse sind unterwegs.',
      'Denk weiter voraus als sonst.',
    ),
    TarotRat(
      'Ihr wartet aufeinander, statt zu reden.',
      'Eine Lieferung, Antwort oder Zusage lässt auf sich warten.',
      'Prüf deinen Plan und gib ihm mehr Zeit.',
    ),
  ),
  'wands_4': TarotDeutung(
    'Vier Stäbe tragen eine Girlande aus Blättern und Blumen. Dahinter heben '
    'zwei Menschen Sträuße hoch, im Hintergrund steht eine Burg.',
    TarotRat(
      'Ein Fest, ein Einzug oder ein Ja zueinander.',
      'Ein Etappenziel ist erreicht.',
      'Feiere mit den Menschen, die dir geholfen haben.',
    ),
    TarotRat(
      'Zu Hause ist die Stimmung gerade wacklig.',
      'Ein Erfolg geht unter, weil schon das Nächste wartet.',
      'Sag heute jemandem Danke.',
    ),
  ),
  'wands_5': TarotDeutung(
    'Fünf junge Männer schwingen lange Stäbe gegeneinander. Niemand ist '
    'verletzt, es sieht eher nach Übung als nach Krieg aus.',
    TarotRat(
      'Ihr reibt euch aneinander. Das kann auch beleben.',
      'Konkurrenz und viele Meinungen. Daraus kann Gutes entstehen.',
      'Streite fair und um die Sache.',
    ),
    TarotRat(
      'Ihr schluckt den Ärger hinunter. Er kommt wieder.',
      'Ein Streit im Team schwelt.',
      'Sag einen Satz, der mit Ich beginnt.',
    ),
  ),
  'wands_6': TarotDeutung(
    'Ein Reiter mit Lorbeerkranz zieht auf einem geschmückten Pferd durch '
    'eine Menge. Auch an seinem Stab hängt ein Kranz.',
    TarotRat(
      'Du wirst gesehen und geschätzt.',
      'Lob, Beförderung oder ein gewonnener Auftrag.',
      'Nimm den Applaus an und teile ihn.',
    ),
    TarotRat(
      'Einer braucht zu viel Bestätigung.',
      'Die Anerkennung bleibt aus.',
      'Lob dich selbst für das, was gut war.',
    ),
  ),
  'wands_7': TarotDeutung(
    'Ein Mann steht auf einer Anhöhe und wehrt mit seinem Stab sechs andere '
    'ab, die von unten kommen.',
    TarotRat(
      'Du verteidigst eure Beziehung oder deine Grenze.',
      'Andere stellen dich in Frage. Du stehst besser da, als du denkst.',
      'Bleib bei deinem Standpunkt.',
    ),
    TarotRat(
      'Du rechtfertigst dich ständig.',
      'Der Druck ist zu groß geworden.',
      'Wähl einen Kampf aus und lass die anderen.',
    ),
  ),
  'wands_8': TarotDeutung(
    'Acht Stäbe fliegen schräg durch einen klaren Himmel über eine '
    'Landschaft mit Fluss.',
    TarotRat(
      'Nachrichten gehen schnell hin und her. Es kommt Tempo in die Sache.',
      'Plötzlich geht alles rasch voran.',
      'Antworte heute, nicht morgen.',
    ),
    TarotRat(
      'Eine Nachricht wurde falsch verstanden.',
      'Es stockt oder überschlägt sich.',
      'Lies deine Nachricht noch einmal, bevor du sie schickst.',
    ),
  ),
  'wands_9': TarotDeutung(
    'Ein Mann mit Verband um den Kopf hält sich an seinem Stab fest und '
    'blickt wachsam zur Seite. Acht weitere Stäbe stehen hinter ihm wie ein '
    'Zaun.',
    TarotRat(
      'Alte Verletzungen machen vorsichtig. Das ist verständlich.',
      'Du bist erschöpft, aber fast am Ziel.',
      'Halte noch durch, dann ruh dich aus.',
    ),
    TarotRat(
      'Misstrauen hält den anderen auf Abstand.',
      'Du rechnest nur noch mit Ärger.',
      'Bitte jemanden, eine Weile für dich aufzupassen.',
    ),
  ),
  'wands_10': TarotDeutung(
    'Ein Mann schleppt zehn Stäbe im Arm und geht gebeugt auf ein Dorf zu. '
    'Das Bündel nimmt ihm die Sicht.',
    TarotRat(
      'Einer trägt die ganze Last der Beziehung.',
      'Du hast zu viel übernommen.',
      'Leg ab, was nicht dir gehört.',
    ),
    TarotRat(
      'Du sagst nicht, wie schwer es ist.',
      'Es ist zu viel geworden. Jetzt hilft nur abgeben.',
      'Frag heute eine Person um Hilfe.',
    ),
  ),
  'wands_11': TarotDeutung(
    'Ein junger Mann in einem Gewand mit Salamandern steht in der Wüste und '
    'betrachtet die Blätter an seinem Stab.',
    TarotRat(
      'Ein Flirt oder eine freudige Nachricht.',
      'Du entdeckst etwas, das dich begeistert.',
      'Folge deiner Neugier.',
    ),
    TarotRat(
      'Viel Begeisterung, wenig Ausdauer.',
      'Die Idee braucht noch einen Plan.',
      'Schreib den ersten Schritt auf.',
    ),
  ),
  'wands_12': TarotDeutung(
    'Ein Ritter sitzt auf einem sich aufbäumenden Pferd in der Wüste. Auf '
    'seinem gelben Gewand sind Salamander, am Helm weht ein roter Federbusch.',
    TarotRat(
      'Leidenschaft und Abenteuer, aber noch keine Ruhe.',
      'Du treibst eine Sache mit viel Kraft voran.',
      'Nutz den Schwung, solange er da ist.',
    ),
    TarotRat(
      'Schnell entflammt, schnell verschwunden.',
      'Ungeduld führt zu Fehlern.',
      'Zähl bis zehn, bevor du losstürmst.',
    ),
  ),
  'wands_13': TarotDeutung(
    'Eine Königin sitzt auf einem Thron mit Löwen, in der Hand eine '
    'Sonnenblume. Vor ihren Füßen sitzt eine schwarze Katze.',
    TarotRat(
      'Herzlichkeit und Anziehung. Du darfst strahlen.',
      'Du steckst andere mit deiner Energie an.',
      'Trau dich, gesehen zu werden.',
    ),
    TarotRat(
      'Eifersucht macht eng.',
      'Du übernimmst zu viel, um gemocht zu werden.',
      'Tu etwas, das nur dir Freude macht.',
    ),
  ),
  'wands_14': TarotDeutung(
    'Ein König beugt sich auf seinem Thron nach vorn, als wolle er gleich '
    'aufstehen. Löwen und Salamander zieren Thron und Mantel, neben ihm '
    'sitzt ein kleiner Salamander.',
    TarotRat(
      'Jemand steht zu dir und zeigt es auch.',
      'Du kannst führen und andere begeistern.',
      'Geh voran und gib ein Beispiel.',
    ),
    TarotRat(
      'Einer will immer recht haben.',
      'Druck von oben oder zu hohe Erwartungen.',
      'Hör heute mehr zu, als du redest.',
    ),
  ),
  'cups_1': TarotDeutung(
    'Eine Hand hält einen Kelch, aus dem Wasserstrahlen in einen See mit '
    'Seerosen fallen. Eine Taube bringt eine runde Oblate.',
    TarotRat(
      'Ein neues Gefühl, ein offenes Herz.',
      'Eine Arbeit, die dir am Herzen liegt.',
      'Lass dich berühren.',
    ),
    TarotRat(
      'Du hältst deine Gefühle zurück.',
      'Dein Herz ist nicht bei der Sache.',
      'Schreib auf, was du gerade fühlst.',
    ),
  ),
  'cups_2': TarotDeutung(
    'Ein junger Mann und eine junge Frau halten einander zwei Kelche '
    'entgegen. Über ihnen schweben ein Stab mit zwei Schlangen und ein '
    'geflügelter Löwenkopf.',
    TarotRat(
      'Gegenseitige Zuneigung auf Augenhöhe.',
      'Eine gute Partnerschaft oder ein faires Abkommen.',
      'Geh auf den anderen zu.',
    ),
    TarotRat(
      'Einer liebt gerade mehr als der andere.',
      'Eine Zusammenarbeit ist aus dem Gleichgewicht.',
      'Sag, was du brauchst, und frag, was der andere braucht.',
    ),
  ),
  'cups_3': TarotDeutung(
    'Drei Frauen heben ihre Kelche und tanzen im Kreis. Um sie herum liegen '
    'Früchte und Kürbisse.',
    TarotRat(
      'Freunde, Feste und Lachen tun euch gut.',
      'Zusammen schafft ihr es, und es macht Spaß.',
      'Triff dich mit Menschen, die dir guttun.',
    ),
    TarotRat(
      'Jemand Drittes oder Gerede stört.',
      'Viel Gesellschaft, wenig Ergebnis.',
      'Such ein Gespräch zu zweit statt eine große Runde.',
    ),
  ),
  'cups_4': TarotDeutung(
    'Ein junger Mann sitzt mit verschränkten Armen unter einem Baum. Vor ihm '
    'stehen drei Kelche, eine Hand aus der Wolke reicht ihm einen vierten, '
    'doch er schaut nicht hin.',
    TarotRat(
      'Langeweile oder Sattheit. Etwas Gutes wird übersehen.',
      'Die Arbeit reizt dich nicht mehr. Schau, was dir noch angeboten wird.',
      'Heb den Blick.',
    ),
    TarotRat(
      'Du interessierst dich wieder.',
      'Du greifst nach einer Gelegenheit, die du erst abgelehnt hast.',
      'Sag heute einmal Ja statt Nein.',
    ),
  ),
  'cups_5': TarotDeutung(
    'Eine Gestalt im schwarzen Mantel blickt auf drei umgestürzte Kelche. '
    'Hinter ihr stehen zwei volle, und eine Brücke führt zu einer Burg.',
    TarotRat(
      'Trauer um etwas, das verloren ging. Sie darf sein.',
      'Ein Rückschlag schmerzt. Nicht alles ist verloren.',
      'Schau nach einer Weile auch hinter dich.',
    ),
    TarotRat(
      'Der Schmerz lässt nach, Nähe wird wieder möglich.',
      'Du findest dich mit einem Verlust ab und gehst weiter.',
      'Nimm mit, was noch steht.',
    ),
  ),
  'cups_6': TarotDeutung(
    'In einem alten Hof reicht ein Kind einem kleineren einen Kelch mit '
    'weißen Blumen. Weitere Kelche mit Blumen stehen davor.',
    TarotRat(
      'Eine alte Liebe, alte Freunde oder kindliche Freude melden sich.',
      'Etwas, das du früher gern gemacht hast, hilft dir jetzt.',
      'Mach jemandem ein kleines Geschenk.',
    ),
    TarotRat(
      'Du vergleichst das Heute mit einer schönen Erinnerung.',
      'So wie früher geht es nicht mehr.',
      'Nimm eine gute Erinnerung und mach etwas Neues daraus.',
    ),
  ),
  'cups_7': TarotDeutung(
    'Ein Mensch steht vor einer Wolke mit sieben Kelchen. Darin sind ein '
    'Kopf, eine verhüllte Gestalt, eine Schlange, eine Burg, Schmuck, ein '
    'Kranz und ein Drache.',
    TarotRat(
      'Viele Wünsche und Träume. Welcher davon ist echt?',
      'Viele Möglichkeiten auf einmal.',
      'Wähl eine aus und prüf sie.',
    ),
    TarotRat(
      'Du siehst den anderen so, wie er wirklich ist.',
      'Du legst dich endlich fest.',
      'Streich heute zwei Möglichkeiten von der Liste.',
    ),
  ),
  'cups_8': TarotDeutung(
    'Ein Mann im roten Mantel geht mit einem Stab in die Berge. Acht Kelche '
    'lässt er hinter sich stehen, darüber steht der Mond.',
    TarotRat(
      'Du gehst weg von etwas, das dich nicht erfüllt.',
      'Du suchst eine Aufgabe mit mehr Sinn.',
      'Geh, auch wenn du noch nicht weißt, wohin.',
    ),
    TarotRat(
      'Ihr geht und kommt immer wieder zurück.',
      'Du bleibst aus Gewohnheit.',
      'Frag dich, was dich wirklich hält.',
    ),
  ),
  'cups_9': TarotDeutung(
    'Ein zufriedener Mann sitzt mit verschränkten Armen auf einer Bank. '
    'Hinter ihm stehen neun Kelche auf einem geschwungenen Tisch mit blauem '
    'Tuch.',
    TarotRat(
      'Du bist zufrieden, allein oder zu zweit.',
      'Ein Wunsch geht in Erfüllung.',
      'Genieß, was du hast.',
    ),
    TarotRat(
      'Außen stimmt alles, innen fehlt etwas.',
      'Der Erfolg macht dich nicht so froh wie gedacht.',
      'Frag dich, was dich wirklich satt macht.',
    ),
  ),
  'cups_10': TarotDeutung(
    'Ein Paar steht Arm in Arm und schaut auf einen Regenbogen mit zehn '
    'Kelchen. Daneben tanzen zwei Kinder, im Hintergrund steht ein Haus.',
    TarotRat(
      'Geborgenheit und Glück in der Familie.',
      'Ein gutes Miteinander, in dem du gern arbeitest.',
      'Zeig, dass du dankbar bist.',
    ),
    TarotRat(
      'Das Bild von der perfekten Familie bekommt Risse.',
      'Die Arbeit nimmt der Familie Zeit weg.',
      'Macht heute etwas Schönes zusammen, auch wenn es klein ist.',
    ),
  ),
  'cups_11': TarotDeutung(
    'Ein junger Mann in geblümtem Gewand hält einen Kelch, aus dem ihn ein '
    'Fisch anschaut. Hinter ihm wellt sich das Meer.',
    TarotRat(
      'Eine zarte Botschaft oder ein schüchternes Gefühl.',
      'Ein überraschender Einfall.',
      'Nimm es spielerisch.',
    ),
    TarotRat(
      'Jemand ist schnell gekränkt.',
      'Du träumst und kommst nicht ins Tun.',
      'Sag das Gefühl in einem einfachen Satz.',
    ),
  ),
  'cups_12': TarotDeutung(
    'Ein Ritter reitet langsam auf einem hellen Pferd und trägt einen Kelch '
    'vor sich her. Sein Helm hat kleine Flügel.',
    TarotRat(
      'Eine Einladung, eine Liebeserklärung, viel Romantik.',
      'Ein Angebot, das dein Herz anspricht.',
      'Folge deinem Gefühl und halte die Augen offen.',
    ),
    TarotRat(
      'Schöne Worte ohne Taten.',
      'Ein Angebot klingt besser, als es ist.',
      'Warte ab, was jemand wirklich tut.',
    ),
  ),
  'cups_13': TarotDeutung(
    'Eine Königin sitzt am Meer und betrachtet einen kostbaren, '
    'geschlossenen Kelch. Ihr Thron ist mit Wasserkindern verziert.',
    TarotRat(
      'Tiefes Mitgefühl und Verständnis.',
      'Du merkst, was andere brauchen, ohne dass sie es sagen.',
      'Vertrau deinem Gefühl für Menschen.',
    ),
    TarotRat(
      'Du verlierst dich in den Gefühlen des anderen.',
      'Die Sorgen der anderen nimmst du mit nach Hause.',
      'Frag dich bei jedem Gefühl: Ist das meins?',
    ),
  ),
  'cups_14': TarotDeutung(
    'Ein König sitzt auf einem steinernen Thron mitten im bewegten Meer, den '
    'Kelch in der einen und ein Zepter in der anderen Hand.',
    TarotRat(
      'Reife Liebe, die auch Stürme aushält.',
      'Deine Ruhe hilft, wenn andere aufgeregt sind.',
      'Bleib gelassen und freundlich.',
    ),
    TarotRat(
      'Gefühle werden versteckt oder als Druck benutzt.',
      'Hinter der ruhigen Miene brodelt es.',
      'Sprich offen an, wie es dir geht.',
    ),
  ),
  'swords_1': TarotDeutung(
    'Eine Hand aus der Wolke hält ein aufrechtes Schwert, auf dessen Spitze '
    'eine Krone mit Zweigen steckt. Unten liegen kahle Berge.',
    TarotRat(
      'Ein klares Wort schafft Klarheit zwischen euch.',
      'Ein guter Gedanke löst das Problem.',
      'Sag die Wahrheit, und zwar freundlich.',
    ),
    TarotRat(
      'Worte verletzen gerade leicht.',
      'Zu viele Gedanken auf einmal.',
      'Schreib alles auf und sortier es.',
    ),
  ),
  'swords_2': TarotDeutung(
    'Eine Frau mit verbundenen Augen sitzt am Wasser und kreuzt zwei '
    'Schwerter vor der Brust. Am Himmel steht eine Mondsichel.',
    TarotRat(
      'Du willst dich nicht entscheiden oder nicht hinsehen.',
      'Zwei Wege wiegen gleich schwer.',
      'Nimm die Augenbinde ab und schau dir beide Seiten an.',
    ),
    TarotRat(
      'Die Wahrheit kommt heraus und macht es leichter.',
      'Eine neue Information gibt den Ausschlag.',
      'Entscheide heute wenigstens eine kleine Sache.',
    ),
  ),
  'swords_3': TarotDeutung(
    'Drei Schwerter durchbohren ein rotes Herz. Dahinter regnet es aus '
    'grauen Wolken.',
    TarotRat(
      'Kummer, Enttäuschung oder eine Trennung. Lass dich trösten.',
      'Eine Kritik oder Absage tut weh.',
      'Lass den Schmerz zu, er geht vorbei.',
    ),
    TarotRat(
      'Die Wunde beginnt zu heilen.',
      'Du kannst über die Kränkung wieder reden.',
      'Sei weiter sanft mit dir.',
    ),
  ),
  'swords_4': TarotDeutung(
    'Die Figur eines Ritters liegt mit gefalteten Händen auf einem Grab in '
    'der Kirche. Drei Schwerter hängen an der Wand, eines liegt darunter, '
    'oben leuchtet ein Fenster.',
    TarotRat(
      'Eine Pause tut euch gut. Sie ist kein Ende.',
      'Du brauchst Erholung, bevor es weitergeht.',
      'Ruh dich aus, ohne schlechtes Gewissen.',
    ),
    TarotRat(
      'Nach der Stille kommt wieder Nähe.',
      'Du kehrst zurück, vielleicht zu früh.',
      'Schlaf dich heute aus.',
    ),
  ),
  'swords_5': TarotDeutung(
    'Ein Mann sammelt Schwerter ein und schaut zurück. Zwei andere gehen mit '
    'hängenden Schultern zum Wasser, der Himmel ist zerrissen.',
    TarotRat(
      'Einer hat den Streit gewonnen und die Nähe verloren.',
      'Ein Sieg, der mehr kostet, als er bringt.',
      'Frag dich, ob du recht haben oder Frieden willst.',
    ),
    TarotRat(
      'Eine Versöhnung ist möglich.',
      'Alter Streit kann beigelegt werden.',
      'Mach den ersten Schritt.',
    ),
  ),
  'swords_6': TarotDeutung(
    'Ein Fährmann bringt eine verhüllte Frau und ein Kind über das Wasser. '
    'Sechs Schwerter stecken im Boot, vorn ist das Wasser ruhig.',
    TarotRat(
      'Ihr lasst eine schwere Zeit hinter euch.',
      'Du wechselst in ruhigeres Fahrwasser.',
      'Geh weiter, auch wenn du das Ufer noch nicht siehst.',
    ),
    TarotRat(
      'Altes Gepäck fährt mit.',
      'Der Wechsel verzögert sich.',
      'Klär eine offene Sache, bevor du ablegst.',
    ),
  ),
  'swords_7': TarotDeutung(
    'Ein Mann schleicht mit fünf Schwertern im Arm aus einem Zeltlager und '
    'schaut zurück. Zwei Schwerter bleiben stehen.',
    TarotRat(
      'Jemand ist nicht ganz ehrlich, vielleicht du selbst.',
      'Ein kluger Umweg oder ein unfairer Trick. Schau genau hin.',
      'Sei klug, aber bleib anständig.',
    ),
    TarotRat(
      'Ein Geständnis macht den Weg frei.',
      'Ein Trick fliegt auf.',
      'Sprich aus, was du verschwiegen hast.',
    ),
  ),
  'swords_8': TarotDeutung(
    'Eine Frau steht gefesselt und mit verbundenen Augen zwischen acht '
    'Schwertern. Die Füße sind frei, und vor ihr steht kein Schwert im Weg.',
    TarotRat(
      'Du fühlst dich gefangen, doch die Tür ist offener, als du glaubst.',
      'Du siehst keinen Ausweg, weil du die Augen zu hast.',
      'Such dir jemanden, der von außen draufschaut.',
    ),
    TarotRat(
      'Du befreist dich aus einer engen Lage.',
      'Du siehst wieder Möglichkeiten.',
      'Mach den leichtesten Schritt zuerst.',
    ),
  ),
  'swords_9': TarotDeutung(
    'Ein Mensch sitzt nachts aufrecht im Bett und hält die Hände vor das '
    'Gesicht. Neun Schwerter hängen an der dunklen Wand, auf der Decke sind '
    'Rosen und Sternzeichen.',
    TarotRat(
      'Sorgen um die Beziehung rauben dir den Schlaf.',
      'Grübeln über die Arbeit macht die Nacht lang.',
      'Sprich mit jemandem, bei Tag.',
    ),
    TarotRat(
      'Die schlimmste Nacht liegt hinter dir.',
      'Die Befürchtung war größer als die Sache.',
      'Such dir Hilfe, wenn die Sorgen nicht leiser werden.',
    ),
  ),
  'swords_10': TarotDeutung(
    'Ein Mann liegt am Boden, zehn Schwerter stecken in seinem Rücken. Der '
    'Himmel ist schwarz, doch am Horizont wird es hell.',
    TarotRat(
      'Etwas ist endgültig vorbei. Das tut weh und schafft Klarheit.',
      'Ein Tiefpunkt. Von hier an kann es wieder aufwärtsgehen.',
      'Lass es enden und steh danach langsam auf.',
    ),
    TarotRat(
      'Du kommst wieder auf die Beine.',
      'Nach dem Ende beginnt etwas Neues.',
      'Hol dir Unterstützung, du musst das nicht allein schaffen.',
    ),
  ),
  'swords_11': TarotDeutung(
    'Ein junger Mensch steht mit erhobenem Schwert auf einem windigen Hügel. '
    'Wolken ziehen, Vögel fliegen, er schaut wachsam zur Seite.',
    TarotRat(
      'Es wird viel gefragt und geprüft.',
      'Du lernst schnell und bist aufmerksam.',
      'Stell Fragen, auch die unbequemen.',
    ),
    TarotRat(
      'Gerede oder spitze Worte.',
      'Jemand schaut dir auf die Finger.',
      'Glaub nicht alles, was du hörst.',
    ),
  ),
  'swords_12': TarotDeutung(
    'Ein Ritter jagt mit erhobenem Schwert gegen den Wind. Wolken und Bäume '
    'sind vom Sturm zerzaust.',
    TarotRat(
      'Einer drängt, der andere kommt nicht mit.',
      'Du handelst schnell und entschlossen.',
      'Sag, was du willst, ohne zu verletzen.',
    ),
    TarotRat(
      'Ein Streit wird zu hitzig.',
      'Überstürzte Entscheidungen rächen sich.',
      'Schlaf eine Nacht, bevor du antwortest.',
    ),
  ),
  'swords_13': TarotDeutung(
    'Eine Königin sitzt im Profil auf ihrem Thron, das Schwert aufrecht, die '
    'linke Hand ausgestreckt. Hinter ihr türmen sich Wolken.',
    TarotRat(
      'Ehrlichkeit ist dir wichtiger als Schmeichelei.',
      'Du durchschaust die Lage.',
      'Zieh klare Grenzen.',
    ),
    TarotRat(
      'Alte Enttäuschung macht kühl.',
      'Kritik kommt härter an, als du meinst.',
      'Sag dasselbe noch einmal, nur wärmer.',
    ),
  ),
  'swords_14': TarotDeutung(
    'Ein König schaut uns gerade an und hält ein leicht geneigtes Schwert. '
    'Hinter ihm ziehen Wolken, seinen Thron zieren Schmetterlinge.',
    TarotRat(
      'Vernunft hilft, aber vergiss das Gefühl nicht.',
      'Ein sachliches Urteil bringt die Lösung.',
      'Entscheide nach den Tatsachen.',
    ),
    TarotRat(
      'Einer rechnet auf, statt zuzuhören.',
      'Macht wird kühl ausgespielt.',
      'Frag: Wie geht es dir damit?',
    ),
  ),
  'pentacles_1': TarotDeutung(
    'Eine Hand hält eine große Münze mit einem Fünfstern über einem Garten '
    'mit Lilien. Ein Bogen aus Blüten führt hinaus in die Landschaft.',
    TarotRat(
      'Etwas Beständiges kann beginnen.',
      'Ein neuer Auftrag, eine Stelle oder eine gute Geldsache.',
      'Pflanz den Samen und pfleg ihn.',
    ),
    TarotRat(
      'Es fehlt noch an festem Boden.',
      'Eine Gelegenheit passt nicht oder ist teurer als gedacht.',
      'Rechne nach, bevor du zusagst.',
    ),
  ),
  'pentacles_2': TarotDeutung(
    'Ein junger Mann mit hohem Hut jongliert zwei Münzen, die ein Band wie '
    'eine liegende Acht verbindet. Hinter ihm tanzen Schiffe auf hohen '
    'Wellen.',
    TarotRat(
      'Liebe und Alltag wollen unter einen Hut.',
      'Mehrere Aufgaben zugleich, mit Leichtigkeit machbar.',
      'Bleib beweglich.',
    ),
    TarotRat(
      'Für euch bleibt zu wenig Zeit.',
      'Zu viele Bälle in der Luft.',
      'Leg heute einen Ball ab.',
    ),
  ),
  'pentacles_3': TarotDeutung(
    'Ein Steinmetz arbeitet in einer Kirche, ein Mönch und ein Mensch mit '
    'dem Bauplan schauen zu. Im Bogen sind drei Münzen eingemeißelt.',
    TarotRat(
      'Ihr baut gemeinsam an etwas.',
      'Dein Können wird gebraucht und geschätzt.',
      'Arbeite mit anderen zusammen.',
    ),
    TarotRat(
      'Jeder werkelt für sich.',
      'Im Team fehlt die Absprache.',
      'Klärt, wer was macht.',
    ),
  ),
  'pentacles_4': TarotDeutung(
    'Ein gekrönter Mann umklammert eine Münze, eine trägt er auf dem Kopf, '
    'zwei hält er mit den Füßen fest. Hinter ihm liegt eine Stadt.',
    TarotRat(
      'Festhalten aus Angst vor Verlust.',
      'Dein Geld ist sicher, aber es bewegt sich nichts.',
      'Spare, aber werde nicht geizig mit dir.',
    ),
    TarotRat(
      'Du öffnest dich wieder.',
      'Du gibst zu viel aus, oder du gibst endlich etwas frei.',
      'Schenk heute etwas her.',
    ),
  ),
  'pentacles_5': TarotDeutung(
    'Zwei arme Menschen gehen im Schnee an einem erleuchteten Kirchenfenster '
    'vorbei. Einer geht an Krücken.',
    TarotRat(
      'Ihr fühlt euch allein, obwohl ihr euch habt.',
      'Das Geld ist knapp oder die Arbeit unsicher.',
      'Bitte um Hilfe, sie ist nah.',
    ),
    TarotRat(
      'Nach einer schweren Zeit rückt ihr wieder zusammen.',
      'Es geht langsam aufwärts.',
      'Nimm an, was man dir anbietet.',
    ),
  ),
  'pentacles_6': TarotDeutung(
    'Ein reicher Kaufmann hält eine Waage und gibt einem von zwei knienden '
    'Bittstellern Münzen.',
    TarotRat(
      'Geben und Nehmen sind im Fluss.',
      'Du bekommst Unterstützung oder kannst sie geben.',
      'Teile, was du übrig hast.',
    ),
    TarotRat(
      'Einer gibt, um etwas zu bekommen.',
      'Eine Hilfe hat einen Haken.',
      'Sprecht offen über Erwartungen.',
    ),
  ),
  'pentacles_7': TarotDeutung(
    'Ein Gärtner stützt sich auf seine Hacke und betrachtet einen Busch '
    'voller Münzen.',
    TarotRat(
      'Schau in Ruhe, was zwischen euch gewachsen ist.',
      'Die Ernte braucht noch etwas Zeit.',
      'Mach eine Pause und zieh Bilanz.',
    ),
    TarotRat(
      'Du fragst dich, ob sich die Mühe lohnt.',
      'Viel Arbeit, wenig Ertrag.',
      'Ändere eine Sache an deinem Vorgehen.',
    ),
  ),
  'pentacles_8': TarotDeutung(
    'Ein Handwerker sitzt auf einer Bank und schlägt sorgfältig einen Stern '
    'in eine Münze. Die fertigen hängen neben ihm am Pfosten.',
    TarotRat(
      'Liebe wächst durch kleine tägliche Mühe.',
      'Fleiß und Übung machen dich gut.',
      'Bleib dran, Stück für Stück.',
    ),
    TarotRat(
      'Der Alltag hat die Zärtlichkeit verdrängt.',
      'Du arbeitest viel und mit wenig Freude.',
      'Gut genug darf heute reichen.',
    ),
  ),
  'pentacles_9': TarotDeutung(
    'Eine vornehm gekleidete Frau steht in ihrem Weingarten. Auf ihrer Hand '
    'sitzt ein Falke, um sie herum wachsen Trauben und Münzen.',
    TarotRat(
      'Du bist dir selbst genug und trotzdem offen.',
      'Du erntest, was du dir aufgebaut hast.',
      'Genieß deine Unabhängigkeit.',
    ),
    TarotRat(
      'Alles ist da, nur Gesellschaft fehlt.',
      'Du lebst über deine Verhältnisse oder arbeitest nur noch.',
      'Lade jemanden ein.',
    ),
  ),
  'pentacles_10': TarotDeutung(
    'Ein alter Mann sitzt in einem bunten Mantel vor einem Torbogen, zwei '
    'Hunde sind bei ihm. Ein Paar und ein Kind stehen dabei, zehn Münzen '
    'sind wie der Lebensbaum angeordnet.',
    TarotRat(
      'Familie, Zuhause und eine Bindung auf lange Sicht.',
      'Etwas hat Bestand, auch für die nach dir.',
      'Denk in Jahren, nicht in Tagen.',
    ),
    TarotRat(
      'In der Familie geht es um Geld oder alte Erwartungen.',
      'Eine sichere Sache wackelt.',
      'Redet früh und offen über Geld.',
    ),
  ),
  'pentacles_11': TarotDeutung(
    'Ein junger Mann steht auf einer blühenden Wiese und betrachtet '
    'aufmerksam die Münze in seinen Händen.',
    TarotRat(
      'Ein ernsthaftes, noch schüchternes Interesse.',
      'Du lernst etwas, das du wirklich brauchen kannst.',
      'Fang praktisch an.',
    ),
    TarotRat(
      'Viel Gerede, wenig Verbindliches.',
      'Du schiebst das Lernen auf.',
      'Eine Viertelstunde heute genügt.',
    ),
  ),
  'pentacles_12': TarotDeutung(
    'Ein Ritter sitzt auf einem stehenden schwarzen Pferd und schaut über '
    'ein gepflügtes Feld. In der Hand hält er eine Münze.',
    TarotRat(
      'Nicht stürmisch, aber treu.',
      'Zuverlässig und Schritt für Schritt kommst du an.',
      'Mach einfach weiter.',
    ),
    TarotRat(
      'Ihr seid in Gewohnheiten stecken geblieben.',
      'Es geht kaum voran.',
      'Ändere heute eine Kleinigkeit.',
    ),
  ),
  'pentacles_13': TarotDeutung(
    'Eine Königin sitzt unter Rosenranken und hält eine Münze im Schoß. '
    'Rechts unten sitzt ein Hase.',
    TarotRat(
      'Geborgenheit, gutes Essen und Wärme.',
      'Du verbindest Arbeit und Zuhause gut.',
      'Sorge für dich und deine Umgebung.',
    ),
    TarotRat(
      'Du kümmerst dich um alle und vergisst dich.',
      'Zu viele Pflichten auf einmal.',
      'Mach es dir heute eine Stunde gemütlich.',
    ),
  ),
  'pentacles_14': TarotDeutung(
    'Ein König in einem Mantel voller Weintrauben sitzt in seinem Garten, '
    'dahinter steht eine Burg. Auf dem Thron sind Stierköpfe, auf seinem '
    'Knie steht eine Münze.',
    TarotRat(
      'Ein Mensch, auf den du bauen kannst.',
      'Du gehst klug mit Geld und Zeit um.',
      'Genieß, was du geschaffen hast, und teile es.',
    ),
    TarotRat(
      'Geld ersetzt keine Nähe.',
      'Besitz oder Arbeit nimmt zu viel Raum ein.',
      'Plan heute eine Stunde ohne Arbeit und ohne Geld.',
    ),
  ),
};
