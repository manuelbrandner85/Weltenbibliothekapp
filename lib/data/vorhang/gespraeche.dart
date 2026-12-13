// Conversations to play through: one sentence of the other person, three
// answers, and what most likely happens next.

class GespraechAntwort {
  const GespraechAntwort(this.sagen, this.folge, {this.klar = false});
  final String sagen;
  final String folge;

  /// Calm and clear, without hurting anybody.
  final bool klar;
}

class GespraechSchritt {
  const GespraechSchritt(this.satz, this.antworten);
  final String satz;
  final List<GespraechAntwort> antworten;
}

class Gespraech {
  const Gespraech(this.id, this.titel, this.lage, this.merke, this.schritte);
  final String id;
  final String titel;
  final String lage;
  final String merke;
  final List<GespraechSchritt> schritte;
}

const vorhangGespraeche = [
  Gespraech(
    'autohaus',
    'Im Autohaus',
    'Dir gefällt ein gebrauchter Wagen. Der Verkäufer merkt das.',
    'Wer dir keine Nacht Bedenkzeit gibt, hat meist einen Grund dafür.',
    [
      GespraechSchritt(
          '„Heute Nachmittag kommt noch ein anderer Interessent. Wollen wir das gleich festmachen?“',
          [
            GespraechAntwort('„Dann schnell, wo muss ich unterschreiben?“',
                'Du unterschreibst, ohne die Papiere gelesen zu haben. Ob es den anderen Käufer gibt, erfährst du nie.'),
            GespraechAntwort(
                '„Dann soll er ihn haben. Ich entscheide morgen.“',
                'Der Verkäufer wird freundlicher und bietet an, den Wagen bis morgen Mittag zurückzustellen.',
                klar: true),
            GespraechAntwort('„Das sagen Sie doch zu jedem!“',
                'Vielleicht stimmt das sogar. Aber jetzt redet ihr über ihn und nicht mehr über den Wagen.'),
          ]),
      GespraechSchritt(
          '„Ich habe extra mit dem Chef über den Preis gesprochen. Das mache ich nicht für jeden.“',
          [
            GespraechAntwort(
                '„Danke. Ich schaue mir trotzdem erst andere Angebote an.“',
                'Du hast dich bedankt und schuldest ihm nichts. Der Preis bleibt derselbe.',
                klar: true),
            GespraechAntwort('„Oh, dann kann ich jetzt schlecht Nein sagen.“',
                'Genau darauf zielt der Satz. Aus einem Gefallen wird eine Rechnung.'),
            GespraechAntwort('„Den Chef gibt es doch gar nicht.“',
                'Das kannst du nicht wissen. Er ist beleidigt, und du stehst schlechter da.'),
          ]),
      GespraechSchritt(
          '„Darf ich Ihnen wenigstens die Winterreifen schenken, wenn Sie heute unterschreiben?“',
          [
            GespraechAntwort('„Kostenlose Reifen? Dann nehme ich ihn.“',
                'Du kaufst für viel Geld ein Auto, um Reifen geschenkt zu bekommen.'),
            GespraechAntwort(
                '„Schreiben Sie mir Preis und Reifen bitte auf. Ich melde mich.“',
                'Du gehst mit einem Zettel nach Hause und kannst in Ruhe vergleichen.',
                klar: true),
            GespraechAntwort('„Behalten Sie Ihre Reifen.“',
                'Das tut kurz gut. Vielleicht war das Angebot aber gar nicht schlecht.'),
          ]),
    ],
  ),
  Gespraech(
    'bank',
    'Ein Anruf von der Bank',
    'Auf dem Display steht die Nummer deiner Bank.',
    'Eine Nummer auf dem Display kann gefälscht sein. Auflegen und selbst anrufen ist immer erlaubt.',
    [
      GespraechSchritt(
          '„Hier ist die Sicherheitsabteilung. Jemand räumt gerade Ihr Konto leer!“',
          [
            GespraechAntwort('„Was soll ich tun?“',
                'Jetzt führt der Anrufer das Gespräch. Er lässt dir keine Pause mehr.'),
            GespraechAntwort('„Ich lege auf und rufe meine Bank selbst an.“',
                'Deine echte Bank weiß von nichts. Dein Geld ist da, wo es hingehört.',
                klar: true),
            GespraechAntwort('„Welche Bank denn?“',
                'Gute Frage. Viele Anrufer kennen die Antwort aber und reden einfach weiter.'),
          ]),
      GespraechSchritt(
          '„Wenn Sie auflegen, ist das Geld weg. Bestätigen Sie nur die Meldung auf Ihrem Handy.“',
          [
            GespraechAntwort('„Gut, ich tippe auf Bestätigen.“',
                'Damit hast du eine Überweisung freigegeben. Ruf jetzt sofort deine Bank oder die 116 116 an und lass alles sperren.'),
            GespraechAntwort(
                '„Ich gebe nichts frei, was ich nicht selbst begonnen habe.“',
                'Der Anrufer wird laut oder legt auf. Beides zeigt dir, dass du richtig lagst.',
                klar: true),
            GespraechAntwort('„Lesen Sie mir erst meinen Kontostand vor.“',
                'Manche Betrüger haben solche Daten schon gestohlen. Ein richtiger Betrag beweist nichts.'),
          ]),
    ],
  ),
  Gespraech(
    'kueche',
    'Am Küchentisch',
    'Du möchtest über gestern Abend sprechen. Es hat dich verletzt.',
    'Bleib bei dem, was geschehen ist. Du musst nicht gleichzeitig dein ganzes Leben verteidigen.',
    [
      GespraechSchritt('„Das habe ich nie gesagt. Du bildest dir das ein.“', [
        GespraechAntwort('„Vielleicht irre ich mich wirklich.“',
            'Einmal ist das freundlich. Wenn du das jede Woche sagst, traust du dir bald selbst nicht mehr.'),
        GespraechAntwort(
            '„Ich habe es so erlebt. Wir müssen uns nicht einig sein.“',
            'Deine Erinnerung bleibt deine. Der andere kann seine erzählen.',
            klar: true),
        GespraechAntwort('„Du lügst immer!“',
            'Aus einem Abend wird „immer“. Jetzt streitet ihr über alles auf einmal.'),
      ]),
      GespraechSchritt(
          '„Weißt du eigentlich, wie es mir mit deinen Vorwürfen geht? Ich leide hier, nicht du.“',
          [
            GespraechAntwort('„Entschuldige, ich wollte dir nicht wehtun.“',
                'Du wolltest etwas klären und bittest jetzt um Verzeihung. Der gestrige Abend ist verschwunden.'),
            GespraechAntwort(
                '„Darüber sprechen wir gern auch. Erst möchte ich über gestern reden.“',
                'Beides bekommt Platz, aber nacheinander. Wenn der andere will, geht das.',
                klar: true),
            GespraechAntwort('„Mit dir kann man nicht reden.“',
                'Du gehst wütend aus dem Zimmer. Beim nächsten Mal beginnt ihr wieder bei null.'),
          ]),
      GespraechSchritt(
          '„Deine Schwester findet übrigens auch, dass du übertreibst.“', [
        GespraechAntwort('„Wirklich? Was hat sie gesagt?“',
            'Schon sprecht ihr über jemanden, der nicht im Raum ist.'),
        GespraechAntwort(
            '„Dann rede ich selbst mit ihr. Jetzt geht es um uns zwei.“',
            'Du lässt dich nicht gegen eine unsichtbare Mehrheit stellen.',
            klar: true),
        GespraechAntwort('„Meine Schwester hat keine Ahnung.“',
            'Jetzt hast du auch noch Streit mit deiner Schwester, obwohl sie vielleicht gar nichts gesagt hat.'),
      ]),
    ],
  ),
  Gespraech(
    'chef',
    'Kurz vor Feierabend',
    'Deine Vorgesetzte steht mit einem Stapel Papier am Tisch.',
    'Ein Nein mit einem Gegenvorschlag ist kein Streit.',
    [
      GespraechSchritt(
          '„Nur auf dich kann ich mich verlassen. Das muss heute noch fertig werden.“',
          [
            GespraechAntwort('„Natürlich, ich bleibe.“',
                'Sie ist froh. Nächste Woche liegt der Stapel wieder bei dir.'),
            GespraechAntwort(
                '„Danke. Heute geht es nicht, morgen um acht fange ich damit an.“',
                'Das Lob bleibt stehen, dein Abend auch. Meistens reicht morgen.',
                klar: true),
            GespraechAntwort('„Warum immer ich?“',
                'Sie hört einen Vorwurf und erklärt dir, wie viel sie selbst zu tun hat.'),
          ]),
      GespraechSchritt('„Die anderen bleiben auch alle länger.“', [
        GespraechAntwort('„Dann bleibe ich natürlich auch.“',
            'Vielleicht denken die anderen gerade dasselbe über dich.'),
        GespraechAntwort(
            '„Das entscheidet jeder selbst. Was davon ist wirklich bis morgen nötig?“',
            'Von zwölf Seiten werden zwei, und die sind in zehn Minuten fertig.',
            klar: true),
        GespraechAntwort('„Die anderen sind mir egal.“',
            'Das stimmt nicht und bleibt lange im Gedächtnis.'),
      ]),
    ],
  ),
  Gespraech(
    'gruppe',
    'So herzliche Menschen',
    'Nach einem Vortrag umarmen dich fünf Fremde. Sie möchten dich am Wochenende wiedersehen.',
    'Gute Gemeinschaft wird nicht kleiner, wenn du langsam machst.',
    [
      GespraechSchritt(
          '„Wir spüren, dass du etwas ganz Besonderes bist. Komm mit aufs Wochenende!“',
          [
            GespraechAntwort('„So etwas hat mir noch nie jemand gesagt. Ja!“',
                'Es wird ein schönes Wochenende. Am Sonntag sollst du gleich den teuren Kurs buchen.'),
            GespraechAntwort(
                '„Das freut mich. Schickt mir bitte Programm, Preis und wer dahintersteht.“',
                'Eine offene Gruppe schickt dir das sofort. Eine andere fragt, warum du so misstrauisch bist.',
                klar: true),
            GespraechAntwort('„Seid ihr eine Sekte?“',
                'Das sagt niemand von sich. Frag lieber nach Dingen, die man prüfen kann.'),
          ]),
      GespraechSchritt(
          '„Erzähl deiner Familie lieber noch nichts. Sie würden es nicht verstehen.“',
          [
            GespraechAntwort('„Da habt ihr recht, sie sind so engstirnig.“',
                'Damit fehlen dir genau die Menschen, die dir später helfen könnten.'),
            GespraechAntwort(
                '„Ich erzähle zu Hause alles. So halte ich es immer.“',
                'Jetzt siehst du, wie sie mit deinem Nein umgehen. Das sagt dir mehr als der ganze Vortrag.',
                klar: true),
            GespraechAntwort(
                '„Ich sage nichts, aber ich komme auch nicht mit.“',
                'Du bist in Sicherheit. Ein Geheimnis trägst du trotzdem mit dir herum.'),
          ]),
    ],
  ),
  Gespraech(
    'geldtipp',
    'Der todsichere Tipp',
    'Ein Bekannter hat eine Geldanlage entdeckt und zeigt dir sein Handy.',
    'Wenn etwas ganz sicher sein und sehr viel bringen soll, stimmt eines davon nicht.',
    [
      GespraechSchritt(
          '„Schau, aus 250 Euro wurden in zwei Wochen 900. Ein bekannter Moderator macht auch mit.“',
          [
            GespraechAntwort('„Dann fange ich mit 250 an.“',
                'Auf dem Bildschirm wächst die Zahl. Zum Auszahlen sollst du erst Gebühren schicken.'),
            GespraechAntwort(
                '„Hast du dir schon einmal etwas auszahlen lassen?“',
                'Es wird still. Auf dem Handy ist nur eine Zahl, kein Geld.',
                klar: true),
            GespraechAntwort('„Du bist ja naiv.“',
                'Er verteidigt den Tipp jetzt erst recht. Dabei braucht er vielleicht deine Hilfe.'),
          ]),
      GespraechSchritt('„Wer zögert, bleibt arm. Sei doch einmal mutig!“', [
        GespraechAntwort('„Stimmt, ich bin immer zu vorsichtig.“',
            'Aus einer Geldfrage wurde eine Frage nach deinem Charakter.'),
        GespraechAntwort(
            '„Ich prüfe erst, ob die Firma eine Erlaubnis hat.“',
            'In Deutschland kannst du das bei der Finanzaufsicht BaFin nachsehen. Vor vielen solcher Angebote warnt sie dort.',
            klar: true),
        GespraechAntwort('„Ich habe kein Geld.“',
            'Das beendet das Gespräch für heute. Nächste Woche fragt er wieder.'),
      ]),
    ],
  ),
];
