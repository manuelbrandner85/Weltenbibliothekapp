// Everyday scenes for "Durchschaut?" and the tricks in them.

/// One way to influence people.
class Trick {
  const Trick(this.name, this.explain, this.answers);

  final String name;
  final String explain;

  /// Three calm answers.
  final List<String> answers;
}

const tricks = {
  'lob': Trick(
    'Lob mit Absicht',
    'Erst kommt ein Lob, dann die Bitte. Nach einem Lob fällt ein Nein schwerer.',
    [
      'Danke, das freut mich. Diesmal schaffe ich es nicht.',
      'Danke. Ich helfe dir gern beim Anfang, den Rest machst du.',
      'Das klingt nett. Was genau brauchst du von mir?',
    ],
  ),
  'zeitdruck': Trick(
    'Zeitdruck',
    'Wer sich beeilen muss, denkt weniger nach und vergleicht nicht.',
    [
      'Ich entscheide morgen. Wenn es dann weg ist, ist das in Ordnung.',
      'Geben Sie mir das Angebot bitte schriftlich mit.',
      'Unter Zeitdruck sage ich immer erst einmal nein.',
    ],
  ),
  'schuld': Trick(
    'Schuldgefühl',
    'Alte Hilfe wird zur Rechnung. Du sollst zustimmen, um dich nicht schlecht zu fühlen.',
    [
      'Ich bin dir dankbar. Und heute geht es trotzdem nicht.',
      'Ich merke, dass du enttäuscht bist. Mein Nein bleibt.',
      'Lass uns über die Bitte reden, nicht über früher.',
    ],
  ),
  'gruppe': Trick(
    'Gruppendruck',
    'Niemand möchte allein dastehen. Dass viele etwas tun, macht es aber nicht richtig.',
    [
      'Macht ihr gern. Ich lasse es heute.',
      'Ich muss nicht dabei sein, um dazuzugehören.',
      'Ich überlege es mir in Ruhe und sage dir Bescheid.',
    ],
  ),
  'angst': Trick(
    'Angst machen',
    'Wer Angst hat, tut schnell, was verlangt wird. Banken und Polizei fragen nie am Telefon nach Geheimzahl oder Überweisungen.',
    [
      'Ich lege jetzt auf und rufe meine Bank selbst an.',
      'Zahlen und Passwörter gebe ich nicht weiter.',
      'Ich spreche erst mit jemandem, dem ich vertraue.',
    ],
  ),
  'amt': Trick(
    'Wichtig auftreten',
    'Ein Titel, eine Mappe oder ein ernster Ton wirken wie ein Beweis. Sie sind keiner.',
    [
      'Zeigen Sie mir bitte Ihren Ausweis. Ich rufe kurz beim Amt an.',
      'Bitte schicken Sie mir einen Brief, dann melde ich mich.',
      'Ohne Termin lasse ich niemanden herein.',
    ],
  ),
  'kleinebitte': Trick(
    'Erst klein, dann groß',
    'Wer einmal ja gesagt hat, sagt leichter noch einmal ja. Darum kommt die kleine Bitte zuerst.',
    [
      'Die Unterschrift gern. Spenden möchte ich heute nicht.',
      'Das ist jetzt eine andere Frage. Da sage ich nein.',
      'Ich schaue es mir zu Hause an und entscheide dann.',
    ],
  ),
  'geschenk': Trick(
    'Geschenk mit Erwartung',
    'Nach einem Geschenk möchten wir etwas zurückgeben. Das ist nett von uns, aber keine Pflicht.',
    [
      'Danke, sehr lecker. Heute kaufe ich nichts.',
      'Vielen Dank. Ich komme wieder, wenn ich etwas brauche.',
      'Ein Geschenk nehme ich gern, wenn nichts daran hängt.',
    ],
  ),
  'verdrehen': Trick(
    'Verdrehen',
    'Was du selbst erlebt hast, wird abgestritten. Passiert das oft, zweifelst du irgendwann an dir.',
    [
      'Ich habe es anders in Erinnerung, und dabei bleibe ich.',
      'Wir müssen uns darin nicht einig sein.',
      'Lass uns so etwas ab jetzt kurz aufschreiben.',
    ],
  ),
  'falschewahl': Trick(
    'Falsche Wahl',
    'Du bekommst zwei Möglichkeiten, und beide passen dem anderen. Die dritte wird nicht erwähnt.',
    [
      'Weder noch. Am Wochenende habe ich frei.',
      'Es gibt noch eine dritte Möglichkeit. Reden wir darüber?',
      'Bevor ich wähle: Muss es überhaupt sein?',
    ],
  ),
  'ehrlich': Trick(
    'Kein Trick',
    'Eine offene Bitte: Du erfährst alles, und ein Nein ist erlaubt. So geht es auch.',
    [
      'Ja, ich komme gern.',
      'Samstag geht nicht. Am Sonntag könnte ich zwei Stunden.',
      'Diesmal schaffe ich es nicht. Viel Erfolg beim Umzug!',
    ],
  ),
  'knapp': Trick(
    'Künstlich knapp',
    'Was selten wirkt, wollen wir mehr. Oft stimmt die Zahl gar nicht oder bleibt tagelang gleich.',
    [
      'Ich schaue erst, was es woanders kostet.',
      'Wenn es weg ist, finde ich etwas anderes.',
      'Ich schlafe eine Nacht darüber.',
    ],
  ),
  'weglassen': Trick(
    'Wichtiges weggelassen',
    'Alles Gesagte stimmt. Nur das Entscheidende fehlt, und niemand weist dich darauf hin.',
    [
      'Was kostet es insgesamt, mit allem?',
      'Gibt es etwas, das ich noch wissen sollte?',
      'Ich lese erst das Kleingedruckte.',
    ],
  ),
  'quelle': Trick(
    'Erfundene Quelle',
    'Eine Studie oder ein Bekannter wird genannt, aber ohne Namen. So kannst du nichts nachprüfen.',
    [
      'Schick mir die Studie, dann lese ich sie.',
      'Von wem genau weißt du das?',
      'Das kann sein. Ich schaue selbst nach.',
    ],
  ),
  'notlage': Trick(
    'Falsche Notlage',
    'Jemand gibt sich als Kind oder Enkel aus und braucht sofort Geld. Die Sorge ist echt, der Anrufer nicht.',
    [
      'Ich lege auf und rufe dich auf deiner alten Nummer an.',
      'Wie heißt unser Hund?',
      'Ich bespreche das erst mit deiner Schwester.',
    ],
  ),
  'falschestelle': Trick(
    'Falsche Bank oder Polizei',
    'Die echte Polizei holt kein Geld und keinen Schmuck ab. Die echte Bank fragt nie nach einer TAN.',
    [
      'Ich lege auf und wähle selbst die 110.',
      'Ich rufe meine Bank unter der Nummer auf meiner Karte an.',
      'Ich gebe niemandem Geld an der Tür.',
    ],
  ),
  'prominente': Trick(
    'Werbung mit falschen Prominenten',
    'Gesicht und Stimme eines bekannten Menschen sind nachgemacht. Er weiß nichts davon.',
    [
      'Ich suche das Video auf der echten Seite der Person.',
      'Ich prüfe erst, ob die Firma eine Erlaubnis hat.',
      'Wer mir schnellen Reichtum verspricht, will mein Geld.',
    ],
  ),
  'liebe': Trick(
    'Liebe gegen Geld',
    'Über Wochen entsteht Nähe, aber ein Treffen klappt nie. Dann fehlt plötzlich Geld.',
    [
      'Ich überweise niemandem Geld, den ich nie getroffen habe.',
      'Lass uns heute einen Videoanruf machen.',
      'Ich erzähle das erst einer Freundin.',
    ],
  ),
  'paket': Trick(
    'Falsche Paketnachricht',
    'Fast jeder wartet gerade auf ein Paket. Deshalb klicken so viele.',
    [
      'Ich schaue selbst in der App des Paketdienstes nach.',
      'Ich klicke keinen Link aus einer SMS an.',
      'Ich lösche die Nachricht.',
    ],
  ),
  'umkehr': Trick(
    'Schuld umdrehen',
    'Du sprichst etwas an, das dich verletzt hat. Am Ende entschuldigst du dich.',
    [
      'Darüber können wir auch reden. Erst aber über das, was ich gesagt habe.',
      'Ich bin nicht für deine Wut verantwortlich.',
      'Lass uns weiterreden, wenn wir beide ruhig sind.',
    ],
  ),
};

/// The trick that fits a technique of the detector, null without one.
Trick? trickFuer(String technik) =>
    tricks[const {
          'knappheit': 'knapp',
          'sozial': 'gruppe',
          'autoritaet': 'amt',
          'schmeichelei': 'lob',
          'geldanlage': 'prominente',
          'nachgemacht': 'notlage',
        }[technik] ??
        technik];

class TrickScene {
  const TrickScene(
      this.title, this.picture, this.text, this.trick, this.wrong, this.folgen,
      {this.ki});

  final String title;

  /// File name in assets/live/ without "scene_" and ".webp"; empty with [ki].
  final String picture;

  /// Generated picture below pages_extra/ instead of [picture].
  final String? ki;
  final String text;

  /// Key in [tricks]; [wrong] are the other choices.
  final String trick;
  final List<String> wrong;

  /// For each choice, how the scene would have gone on.
  final Map<String, String> folgen;

  String get asset => 'assets/live/scene_$picture.webp';

  /// The right answer stands at a different place in each scene.
  List<String> get choices =>
      [...wrong]..insert(title.length % (wrong.length + 1), trick);
}

const trickScenes = [
  TrickScene(
    'Im Büro',
    'lob',
    '„Du kannst das so viel besser als ich. Machst du meinen Bericht auch noch?“',
    'lob',
    ['zeitdruck', 'ehrlich'],
    {
      'lob':
          'Du freust dich kurz über das Lob und sagst trotzdem Nein. Der Kollege schreibt seinen Bericht selbst.',
      'zeitdruck':
          'Von Eile war keine Rede. Du fragst nach der Frist, er sagt „bis Freitag“, und schon hast du halb zugesagt.',
      'ehrlich':
          'Du schreibst den Bericht am Abend. Nächste Woche liegt der nächste auf deinem Tisch, mit noch mehr Lob.',
    },
  ),
  TrickScene(
    'Im Autohaus',
    'zeitdruck',
    '„Der Preis gilt nur noch heute. Morgen ist der Wagen weg.“',
    'zeitdruck',
    ['geschenk', 'amt'],
    {
      'zeitdruck':
          'Du gehst nach Hause und vergleichst. Am nächsten Tag steht der Wagen noch da, und der Preis gilt immer noch.',
      'geschenk':
          'Geschenkt hat dir niemand etwas. Du suchst nach dem Haken am Preis und übersiehst, dass man dir die Zeit nimmt.',
      'amt':
          'Der Verkäufer trägt zwar ein gutes Hemd, aber das war nicht der Punkt. Du unterschreibst noch am selben Abend.',
    },
  ),
  TrickScene(
    'Am Küchentisch',
    'schuld',
    '„Nach allem, was ich für dich getan habe, sagst du jetzt nein?“',
    'schuld',
    ['lob', 'verdrehen'],
    {
      'schuld':
          'Du sagst Danke für früher und bleibst heute bei deinem Nein. Es ist kurz still, dann geht das Gespräch weiter.',
      'lob':
          'Gelobt hat sie vor allem sich selbst. Du wartest auf die Bitte und merkst nicht, dass sie längst gestellt ist.',
      'verdrehen':
          'Dass sie dir geholfen hat, stimmt ja. Wenn du es abstreitest, streitet ihr über früher statt über heute.',
    },
  ),
  TrickScene(
    'In der Kneipe',
    'gruppe',
    '„Alle machen mit. Nur du nicht.“',
    'gruppe',
    ['angst', 'kleinebitte'],
    {
      'gruppe':
          'Du lachst und bleibst bei deinem Wasser. Nach fünf Minuten redet niemand mehr darüber.',
      'angst':
          'Gedroht hat dir keiner. Du fühlst dich trotzdem unwohl und machst am Ende mit, damit es aufhört.',
      'kleinebitte':
          'Es ging nicht um eine Kleinigkeit, sondern um Zugehörigkeit. Du suchst nach dem zweiten Schritt und sitzt schon im ersten.',
    },
  ),
  TrickScene(
    'Ein Anruf',
    'angst',
    '„Hier ist Ihre Bank. Ihr Konto wird gerade leer geräumt. Lesen Sie mir schnell Ihre Geheimzahl vor!“',
    'angst',
    ['ehrlich', 'lob'],
    {
      'angst':
          'Du legst auf und rufst deine Bank selbst an. Dort weiß niemand etwas von einem leeren Konto.',
      'ehrlich':
          'Du liest die Zahl vor. Zehn Minuten später ist das Konto wirklich leer.',
      'lob':
          'Von Lob war nichts zu hören. Du bleibst am Telefon und hörst weiter zu. Genau das braucht der Anrufer.',
    },
  ),
  TrickScene(
    'An der Wohnungstür',
    'amt',
    '„Guten Tag, ich bin vom Amt. Ich muss kurz in Ihre Wohnung.“',
    'amt',
    ['schuld', 'ehrlich'],
    {
      'amt':
          'Du lässt die Kette vor und rufst beim Amt an. Als du wieder zur Tür kommst, ist der Mann weg.',
      'schuld':
          'Ein schlechtes Gewissen hat er dir nicht gemacht. Du überlegst noch, was du falsch gemacht hast, und da steht er schon im Flur.',
      'ehrlich':
          'Du lässt ihn herein. Während er in der Küche die Heizung ansieht, ist ein Zweiter im Schlafzimmer.',
    },
  ),
  TrickScene(
    'In der Fußgängerzone',
    'kleinebitte',
    '„Nur eine Unterschrift für den Tierschutz. Danke! Und jetzt noch 10 Euro im Monat?“',
    'kleinebitte',
    ['angst', 'amt'],
    {
      'kleinebitte':
          'Du unterschreibst gern und sagst bei den 10 Euro Nein. Beides passt zusammen.',
      'angst':
          'Angst hat dir niemand gemacht. Es war nett, und gerade deshalb sagst du fast noch einmal Ja.',
      'amt':
          'Die Weste und das Klemmbrett sehen wichtig aus. Entscheidend war aber, dass du schon einmal Ja gesagt hattest.',
    },
  ),
  TrickScene(
    'Auf dem Markt',
    'geschenk',
    '„Probieren Sie, das schenke ich Ihnen. Und, wie viel darf ich abschneiden?“',
    'geschenk',
    ['gruppe', 'zeitdruck'],
    {
      'geschenk':
          'Du bedankst dich und gehst weiter. Der Händler lächelt, das passiert ihm hundertmal am Tag.',
      'gruppe':
          'Andere Leute standen gar nicht dabei. Du nimmst 300 Gramm, weil du ja schon gekostet hast.',
      'zeitdruck':
          'Gehetzt hat er dich nicht. Er hat dir nur keine Pause gelassen zwischen dem Geschenk und der Frage.',
    },
  ),
  TrickScene(
    'Auf dem Sofa',
    'verdrehen',
    '„Das habe ich nie gesagt. Du bildest dir das ein.“',
    'verdrehen',
    ['gruppe', 'geschenk'],
    {
      'verdrehen':
          'Du bleibst bei deiner Erinnerung und streitest nicht weiter. Am Abend schreibst du dir den Satz auf.',
      'gruppe':
          'Es waren nur zwei Menschen im Raum. Du fragst herum, ob andere das auch so sehen, und wirst immer unsicherer.',
      'geschenk':
          'Bekommen hast du nichts. Verloren hast du ein Stück Vertrauen in dein eigenes Gedächtnis.',
    },
  ),
  TrickScene(
    'Beim Chef',
    'falschewahl',
    '„Möchten Sie lieber Samstag oder Sonntag arbeiten?“',
    'falschewahl',
    ['schuld', 'lob'],
    {
      'falschewahl':
          'Du fragst, ob es auch Montag früh geht. Der Chef überlegt kurz und sagt, das reicht auch.',
      'schuld':
          'An dein Gewissen hat er nicht appelliert. Du nimmst den Samstag und bist froh, dass es nicht der Sonntag ist.',
      'lob':
          'Ein Lob war nicht dabei. Während du darauf wartest, hat er dich für Sonntag eingetragen.',
    },
  ),
  TrickScene(
    'Beim Umzug',
    'umzug',
    '„Ich ziehe am Samstag um. Hilfst du mir? Wenn es nicht passt, ist das kein Problem.“',
    'ehrlich',
    ['schuld', 'gruppe'],
    {
      'ehrlich':
          'Du sagst, was geht. Vielleicht trägst du zwei Stunden Kisten und isst danach Pizza auf dem Boden.',
      'schuld':
          'Du vermutest einen Vorwurf, wo keiner ist. Deine Freundin wundert sich, warum du so kühl antwortest.',
      'gruppe':
          'Wer sonst noch kommt, hat sie nicht gesagt. Du suchst einen Trick und lässt jemanden allein, der offen gefragt hat.',
    },
  ),
  TrickScene(
    'Im Internet',
    'knapp',
    '„Nur noch 1 Zimmer frei! 14 Personen sehen sich dieses Hotel gerade an.“',
    'knapp',
    ['ehrlich', 'kleinebitte'],
    {
      'knapp':
          'Du schaust am nächsten Tag noch einmal nach. Da steht wieder: nur noch 1 Zimmer frei.',
      'ehrlich':
          'Du buchst sofort. Eine Stunde später findest du dasselbe Hotel auf einer anderen Seite günstiger.',
      'kleinebitte':
          'Einen ersten kleinen Schritt gab es nicht. Es ging gleich um alles, und zwar schnell.',
    },
  ),
  TrickScene(
    'Hallo Mama',
    '',
    '„Hallo Mama, mein Handy ist kaputt, das ist meine neue Nummer. Ich muss heute noch eine Rechnung bezahlen. Kannst du mir das auslegen?“',
    'notlage',
    ['ehrlich', 'lob'],
    {
      'notlage':
          'Du rufst die alte Nummer an. Deine Tochter geht ran, ihr Handy ist völlig in Ordnung.',
      'ehrlich':
          'Du überweist 1.800 Euro. Am nächsten Morgen kommt noch eine Rechnung, diesmal über 2.400.',
      'lob':
          'Nette Worte waren nicht dabei. Du antwortest höflich, und der Fremde weiß jetzt, dass die Nummer stimmt.',
    },
    ki: 'vorhang/szene_hallo_mama.webp',
  ),
  TrickScene(
    'Der Wachtmeister am Telefon',
    '',
    '„Hier spricht die Kriminalpolizei. In Ihrer Straße wurde eingebrochen. Ein Kollege holt gleich Ihren Schmuck ab, damit er sicher ist.“',
    'falschestelle',
    ['gruppe', 'ehrlich'],
    {
      'falschestelle':
          'Du legst auf und wählst selbst die 110. Die echte Polizei bedankt sich und schickt einen Streifenwagen.',
      'gruppe':
          'Was die Nachbarn tun, hat er gar nicht gesagt. Während du bei ihnen klingelst, steht der Bote schon unten.',
      'ehrlich':
          'Du gibst dem höflichen jungen Mann die Schatulle. Den Schmuck siehst du nicht wieder.',
    },
    ki: 'vorhang/szene_wachtmeister.webp',
  ),
  TrickScene(
    'Die Paket-SMS',
    '',
    '„Ihr Paket konnte nicht zugestellt werden. Bitte zahlen Sie 1,99 Euro Zollgebühr über diesen Link.“',
    'paket',
    ['knapp', 'ehrlich'],
    {
      'paket':
          'Du öffnest die App des Paketdienstes. Dort steht, dass dein Paket morgen kommt, ohne Gebühr.',
      'knapp':
          'Knapp ist hier nichts. Du denkst, 1,99 Euro sind nicht der Rede wert, und tippst deine Kartennummer ein.',
      'ehrlich':
          'Du zahlst die 1,99 Euro. In derselben Nacht werden von deiner Karte 640 Euro abgebucht.',
    },
    ki: 'vorhang/szene_paket.webp',
  ),
  TrickScene(
    'Der Moderator im Video',
    '',
    'Ein bekannter Moderator sagt in einem Video: „Mit dieser Plattform wird jeder in drei Monaten reich. Die Banken wollen das verbieten.“',
    'prominente',
    ['zeitdruck', 'ehrlich'],
    {
      'prominente':
          'Du suchst seinen Namen und findest seine eigene Warnung: Das Video ist gefälscht.',
      'zeitdruck':
          'Eine Frist nennt er nicht. Du nimmst dir Zeit, zahlst nach einer Woche aber doch 250 Euro ein, weil du ihn seit Jahren kennst.',
      'ehrlich':
          'Du zahlst 250 Euro ein und siehst auf dem Bildschirm schöne Gewinne. Auszahlen lassen sie sich nie.',
    },
    ki: 'vorhang/szene_moderator.webp',
  ),
  TrickScene(
    'Die Nachricht aus der Ferne',
    '',
    '„Ich liebe dich seit dem ersten Tag. Ich komme nächste Woche zu dir. Nur für das Visum fehlen mir noch 900 Euro.“',
    'liebe',
    ['lob', 'ehrlich'],
    {
      'liebe':
          'Du bittest um einen Videoanruf. Erst ist die Kamera kaputt, dann kommt keine Antwort mehr.',
      'lob':
          'Schöne Worte sind es, das stimmt. Du freust dich weniger darüber und überweist trotzdem, denn die Reise scheint ja echt.',
      'ehrlich':
          'Du schickst die 900 Euro. Nächste Woche braucht er Geld für das Krankenhaus.',
    },
    ki: 'vorhang/szene_ferne.webp',
  ),
  TrickScene(
    'Der Streit am Abend',
    '',
    '„Dass ich geschrien habe, liegt nur an dir. Du bringst mich immer so weit.“',
    'umkehr',
    ['verdrehen', 'ehrlich'],
    {
      'umkehr':
          'Du entschuldigst dich nicht. Du sagst: „Ich will darüber reden, aber ohne Schreien.“ Dann gehst du kurz an die Luft.',
      'verdrehen':
          'Bestritten hat er das Schreien ja nicht. Wenn du beweisen willst, dass es laut war, rennst du offene Türen ein.',
      'ehrlich':
          'Du entschuldigst dich. Beim nächsten Mal überlegst du vorher, was du besser nicht sagst.',
    },
    ki: 'vorhang/szene_streit.webp',
  ),
  TrickScene(
    'Das günstige Handy',
    '',
    '„Dieses Handy bekommen Sie heute für 1 Euro!“',
    'weglassen',
    ['geschenk', 'ehrlich'],
    {
      'weglassen':
          'Du fragst nach den Gesamtkosten. Der Verkäufer rechnet: 24 Monate zu 49,99 Euro, zusammen fast 1.200 Euro.',
      'geschenk':
          'Nah dran, aber niemand schenkt dir etwas. Du suchst eine Gegenleistung im Gespräch, dabei steht sie im Vertrag.',
      'ehrlich':
          'Du freust dich über das Handy für 1 Euro. Nach der dritten Rechnung liest du den Vertrag.',
    },
    ki: 'vorhang/szene_handyladen.webp',
  ),
  TrickScene(
    'Beim Grillen',
    '',
    '„Es gibt eine Studie, die beweist das ganz klar. Aber die findest du nirgends, die wurde gelöscht.“',
    'quelle',
    ['angst', 'gruppe'],
    {
      'quelle':
          'Du fragst nach Namen und Jahr. Niemand weiß sie, und das Gespräch wendet sich den Würstchen zu.',
      'angst':
          'Bedroht fühlst du dich nicht, eher neugierig. Zu Hause erzählst du es weiter, mit den Worten: „Es gibt da eine Studie.“',
      'gruppe':
          'Dass alle es glauben, hat keiner gesagt. Du nickst trotzdem, denn nachprüfen kannst du es nicht.',
    },
    ki: 'vorhang/szene_grillen.webp',
  ),
  TrickScene(
    'Die Nachbarin',
    '',
    '„Ich fahre zwei Wochen weg. Könntest du die Blumen gießen? Ich frage sonst auch meine Schwester.“',
    'ehrlich',
    ['schuld', 'falschewahl'],
    {
      'ehrlich':
          'Du sagst Ja oder Nein, beides ist in Ordnung. Sie hat dir ja gesagt, dass es eine andere Lösung gibt.',
      'schuld':
          'Du hörst einen Vorwurf, den sie nicht gemacht hat. Du gießt widerwillig und ärgerst dich zwei Wochen lang.',
      'falschewahl':
          'Mit der Schwester wollte sie dir den Druck nehmen. Du dachtest, sie will dich in eine Ecke stellen.',
    },
    ki: 'vorhang/szene_nachbarin.webp',
  ),
  TrickScene(
    'Das Probeabo',
    '',
    '„Testen Sie 7 Tage kostenlos! Wir brauchen nur kurz Ihre Kreditkarte.“',
    'kleinebitte',
    ['ehrlich', 'angst'],
    {
      'kleinebitte':
          'Du lässt es. Oder du stellst dir gleich einen Wecker für den sechsten Tag.',
      'ehrlich':
          'Du vergisst den siebten Tag. Im nächsten Monat werden 39,90 Euro abgebucht, im übernächsten auch.',
      'angst':
          'Gedroht wird hier nicht. Gefährlich ist eher, dass es so harmlos klingt.',
    },
    ki: 'vorhang/szene_probeabo.webp',
  ),
  TrickScene(
    'Die Elterngruppe',
    '',
    '„Alle Eltern zahlen 50 Euro für das Abschiedsgeschenk. Nur von euch fehlt noch etwas.“',
    'gruppe',
    ['zeitdruck', 'ehrlich'],
    {
      'gruppe':
          'Du schreibst, dass ihr 10 Euro gebt. Zwei andere Eltern melden sich und sind erleichtert.',
      'zeitdruck':
          'Ein Datum stand nicht dabei. Du überweist trotzdem noch am Abend, weil dir der Satz „Nur von euch“ nachgeht.',
      'ehrlich':
          'Du zahlst 50 Euro. Später hörst du, dass die Hälfte der Eltern noch gar nicht geantwortet hatte.',
    },
    ki: 'vorhang/szene_elterngruppe.webp',
  ),
  TrickScene(
    'Der Techniker',
    '',
    '„Guten Tag, hier ist Microsoft. Ihr Computer hat einen Virus. Laden Sie bitte dieses Programm herunter, damit ich ihn entfernen kann.“',
    'falschestelle',
    ['ehrlich', 'geschenk'],
    {
      'falschestelle':
          'Du legst auf. Dein Computer ist gesund, und das bleibt er auch.',
      'ehrlich':
          'Du lädst das Programm. Der Mann sieht jetzt deinen Bildschirm und bittet dich, kurz dein Konto zu öffnen.',
      'geschenk':
          'Umsonst war sein Angebot, das stimmt. Teuer wird es erst, wenn er auf deinem Computer ist.',
    },
    ki: 'vorhang/szene_techniker.webp',
  ),
  TrickScene(
    'Die Ausrede',
    '',
    '„Ja, ich habe dein Auto zerkratzt. Aber dass du mich jetzt so ansiehst, finde ich viel schlimmer.“',
    'umkehr',
    ['lob', 'knapp'],
    {
      'umkehr':
          'Du sagst: „Über meinen Blick reden wir später. Wer zahlt den Kratzer?“ Er räuspert sich und holt die Versicherungskarte.',
      'lob':
          'Ein Lob war das nicht, eher das Gegenteil. Du überlegst, ob du zu streng geschaut hast, und der Kratzer ist vergessen.',
      'knapp':
          'Um etwas Seltenes ging es nicht. Du wartest auf einen Haken und merkst nicht, dass ihr längst über dich redet.',
    },
    ki: 'vorhang/szene_kratzer.webp',
  ),
  TrickScene(
    'Im Fitnessstudio',
    '',
    '„Vertrag für ein Jahr oder für zwei? Bei zwei Jahren sparen Sie am meisten.“',
    'falschewahl',
    ['quelle', 'ehrlich'],
    {
      'falschewahl':
          'Du fragst nach einer Monatskarte. Die gibt es, sie steht nur nicht auf dem Tisch.',
      'quelle':
          'Eine Quelle brauchst du hier nicht. Die Rechnung stimmt sogar, nur fehlt die dritte Möglichkeit.',
      'ehrlich':
          'Du nimmst zwei Jahre und sparst. Ab März gehst du nicht mehr hin und zahlst bis zum übernächsten Winter.',
    },
    ki: 'vorhang/szene_fitness.webp',
  ),
  TrickScene(
    'Der Arzttermin',
    '',
    '„Die Behandlung zahlt Ihre Kasse nicht. Sie kostet 80 Euro. Sie können sich das in Ruhe überlegen, und eine zweite Meinung ist auch gut.“',
    'ehrlich',
    ['amt', 'zeitdruck'],
    {
      'ehrlich':
          'Du fragst nach, schläfst eine Nacht darüber und entscheidest dann. So soll es sein.',
      'amt':
          'Der weiße Kittel macht Eindruck. Aber sie hat dir Preis, Zeit und eine zweite Meinung angeboten. Mehr Offenheit geht kaum.',
      'zeitdruck':
          'Du sagst Nein, weil du dich gedrängt fühlst. Dabei hat sie ausdrücklich gesagt, dass es nicht eilt.',
    },
    ki: 'vorhang/szene_arzt.webp',
  ),
  TrickScene(
    'Die Sammelkarte',
    '',
    '„Noch ein Stempel, dann ist der zehnte Kaffee gratis!“',
    'geschenk',
    ['weglassen', 'angst'],
    {
      'geschenk':
          'Du nimmst die Karte mit, trinkst aber nur Kaffee, wenn du Lust darauf hast.',
      'weglassen':
          'Verschwiegen hat man dir nichts, alles steht auf der Karte. Du suchst das Kleingedruckte und kaufst dabei den neunten Kaffee.',
      'angst':
          'Angst macht die Karte nicht. Aber ein bisschen weh tut es, neun Stempel verfallen zu lassen. Darauf ist sie gebaut.',
    },
    ki: 'vorhang/szene_kaffee.webp',
  ),
  TrickScene(
    'Das leere Regal',
    '',
    'Auf dem Schild steht: „Nur noch wenige Stücke!“ Durch die offene Tür siehst du im Lager einen ganzen Stapel davon.',
    'knapp',
    ['ehrlich', 'umkehr'],
    {
      'knapp':
          'Du hast den Stapel gesehen und lächelst. Übermorgen ist es vermutlich noch günstiger.',
      'ehrlich':
          'Du greifst zu, bevor es weg ist. In der nächsten Woche liegt es im Sonderangebot.',
      'umkehr':
          'Schuld gibt dir hier keiner. Wenn du so suchst, übersiehst du den Stapel im Lager.',
    },
    ki: 'vorhang/szene_regal.webp',
  ),
  TrickScene(
    'Die Stimme der Tochter',
    '',
    'Am Telefon weint jemand, es klingt wie deine Tochter: „Papa, ich hatte einen Unfall!“ Dann sagt eine fremde Stimme: „Wir brauchen eine Kaution.“',
    'notlage',
    ['amt', 'ehrlich'],
    {
      'notlage':
          'Du legst auf, auch wenn es schwerfällt, und rufst deine Tochter an. Sie sitzt im Bus und versteht kein Wort.',
      'amt':
          'Wichtig getan hat die fremde Stimme schon. Doch gewirkt hat das Weinen. Du holst Geld von der Bank und triffst einen Boten.',
      'ehrlich':
          'Du übergibst das Geld. Eine Stunde später ruft deine Tochter an und fragt, was es zum Abendessen gibt.',
    },
    ki: 'vorhang/szene_stimme.webp',
  ),
];

/// One question per day, the same for everybody.
const dayQuestions = [
  'Welcher Ort in der Natur tut dir gut?',
  'Was hast du heute zum ersten Mal bemerkt?',
  'Welches Geräusch beruhigt dich?',
  'Was würdest du gern noch lernen?',
  'Wann warst du zuletzt richtig erstaunt?',
  'Welcher Geruch erinnert dich an früher?',
  'Wofür bist du heute dankbar?',
  'Was machst du, wenn du abschalten möchtest?',
  'Welches Tier beobachtest du am liebsten?',
  'Was hat dir jemand beigebracht, das du nie vergisst?',
  'Wo hast du zuletzt einen Sternenhimmel gesehen?',
  'Was gibt dir morgens Schwung?',
  'Welche Jahreszeit passt zu dir, und warum?',
  'Was möchtest du öfter tun?',
  'Welche kleine Sache hat dich heute gefreut?',
  'Was war dein schönster Spaziergang?',
  'Welche Frage beschäftigt dich gerade?',
  'Was würdest du einem Kind über die Welt erzählen?',
  'Wann fühlst du dich ganz wach?',
  'Was brauchst du heute weniger?',
  'Was brauchst du heute mehr?',
];

String dayQuestion(DateTime day) => dayQuestions[
    DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay %
        dayQuestions.length];
