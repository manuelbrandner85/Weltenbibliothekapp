// Seven folders for the research tab of Vorhang. Same format as the Akten, so
// the search and the reading page find them on their own.

import '../akten/akten_modell.dart';

const vorhangMappen = AktenBereich(
  id: 'mappen',
  titel: 'Themenmappen',
  kurz: 'Angst, Gehorsam, Gruppen, Medien und mehr',
  einleitung:
      'Jede Mappe zeigt dir, wo dir etwas im Alltag begegnet, was dahintersteckt, welcher Versuch dazu gemacht wurde und wie du dich schützt.',
  foto: 'assets/images/tools/vorhang_lernen.webp',
  themen: [
    AktenThema(
      id: 'mappe_angst',
      titel: 'Angst als Werkzeug',
      zeit: 'Werbung, Politik, Betrug',
      kurz: 'Wer Angst hat, denkt kürzer und handelt schneller.',
      erzaehltTitel: 'So begegnet es dir',
      erzaehlt:
          'Das Telefon klingelt, und jemand sagt, dein Konto sei in Gefahr. Eine Überschrift kündigt den Zusammenbruch an. Ein Verkäufer erzählt vom Nachbarn, bei dem eingebrochen wurde. Danach kommt fast immer sofort die Lösung, und sie soll jetzt geschehen.',
      unterlagenTitel: 'Was dahintersteckt',
      unterlagen:
          'Angst ist nützlich, wenn eine Gefahr wirklich da ist. Forscher fanden: Eine Warnung hilft Menschen vor allem dann, wenn sie zugleich erfahren, was sie selbst tun können. Fehlt dieser Teil, schieben viele die Angst weg oder folgen dem, der am lautesten eine Rettung anbietet.',
      titelbild: AktenBild(
        datei: 'vorhang/gefuehl_schreck.webp',
        breite: 630,
        hoehe: 760,
        text:
            'Duchenne reizte 1862 Gesichtsmuskeln mit Strom. Zwölf von fünfzehn Menschen, denen Darwin dieses Bild zeigte, erkannten darin Schrecken.',
        herkunft:
            'Duchenne de Boulogne, abgedruckt bei Charles Darwin 1872, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Expression_of_the_Emotions_Plate_VII.png',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Ein Versuch dazu',
          'George Gerbner verglich ab den 1960er Jahren, wie viel Menschen fernsahen und wie gefährlich sie die Welt fanden. Wer viel Gewalt im Fernsehen sah, schätzte die eigene Gefahr oft höher ein. Er nannte das die „böse Welt“. Ob das Fernsehen die Ursache ist oder ob ängstliche Menschen mehr fernsehen, wird bis heute besprochen.',
          quellen: [
            AktenQuelle('Wikipedia, Mean world syndrome (englisch)',
                'https://en.wikipedia.org/wiki/Mean_world_syndrome'),
          ],
        ),
        AktenAbschnitt(
          'So schützt du dich',
          'Teil eine beunruhigende Nachricht in drei Fragen: Was genau ist passiert? Wie wahrscheinlich trifft es mich? Was kann ich heute selbst tun? Wenn auf die dritte Frage nur „kaufen“, „überweisen“ oder „weiterleiten“ kommt, warte bis morgen.',
        ),
      ],
      frage: 'Welche Angst bringt dich am schnellsten dazu, etwas zu tun?',
      quellen: [
        AktenQuelle('Wikipedia, Furchtappell (englisch)',
            'https://en.wikipedia.org/wiki/Fear_appeal'),
      ],
    ),
    AktenThema(
      id: 'mappe_dissonanz',
      titel: 'Wenn zwei Gedanken nicht zusammenpassen',
      zeit: 'Kognitive Dissonanz',
      kurz: 'Warum wir uns Dinge schönreden, die uns stören.',
      erzaehltTitel: 'So begegnet es dir',
      erzaehlt:
          'Du weißt, dass Rauchen schadet, und rauchst trotzdem. Du hast viel Geld für etwas bezahlt, das nicht funktioniert. Das fühlt sich unangenehm an. Also sagst du dir: „Mein Opa wurde auch neunzig“, oder: „Eigentlich ist es doch ganz gut.“',
      unterlagenTitel: 'Was dahintersteckt',
      unterlagen:
          'Der Psychologe Leon Festinger nannte dieses Unbehagen kognitive Dissonanz. Um es loszuwerden, ändern wir oft lieber unsere Meinung als unser Verhalten. Das nutzen auch andere aus: Wer dich erst zu einem kleinen Schritt bringt, kann darauf zählen, dass du ihn danach selbst verteidigst.',
      titelbild: AktenBild(
        datei: 'lektionen/v-29.webp',
        breite: 1216,
        hoehe: 1216,
        text: 'Frau vor dem Spiegel, gemalt von Frederick Carl Frieseke.',
        herkunft: 'Frederick Carl Frieseke, CC0',
        url:
            'https://commons.wikimedia.org/wiki/File:Woman_with_a_Mirror_(Femme_qui_se_mire)_MET_DP161210.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Ein Versuch dazu',
          '1959 ließen Festinger und James Carlsmith Studenten eine sehr langweilige Aufgabe machen. Danach sollten sie dem Nächsten erzählen, sie sei spannend. Die einen bekamen dafür einen Dollar, die anderen zwanzig. Später fanden die mit einem Dollar die Aufgabe selbst viel angenehmer. Zwanzig Dollar waren Grund genug zu schwindeln. Für einen Dollar brauchte es eine andere Erklärung.',
          quellen: [
            AktenQuelle('Wikipedia, Kognitive Dissonanz',
                'https://de.wikipedia.org/wiki/Kognitive_Dissonanz'),
          ],
        ),
        AktenAbschnitt(
          'Wenn die Welt nicht untergeht',
          'In den 1950er Jahren mischte sich Festinger mit Kollegen unter eine Gruppe, die eine große Flut erwartete. Die Flut kam nicht. Einige Anhänger gaben den Glauben nicht auf, sondern begannen erst recht, andere zu überzeugen.',
          quellen: [
            AktenQuelle('Wikipedia, Kognitive Dissonanz',
                'https://de.wikipedia.org/wiki/Kognitive_Dissonanz'),
          ],
        ),
        AktenAbschnitt(
          'So schützt du dich',
          'Frag dich: Würde ich heute wieder so entscheiden, wenn ich noch nichts bezahlt oder gesagt hätte? Was du schon gegeben hast, bekommst du durch Weitermachen nicht zurück.',
        ),
      ],
      frage:
          'Wo hast du zuletzt etwas verteidigt, das dir eigentlich nicht gefiel?',
    ),
    AktenThema(
      id: 'mappe_schuldumkehr',
      titel: 'Schuldumkehr',
      zeit: 'Familie, Beziehung, Arbeit, Politik',
      kurz: 'Erst leugnen, dann angreifen, am Ende selbst das Opfer sein.',
      erzaehltTitel: 'So begegnet es dir',
      erzaehlt:
          'Du sprichst ruhig etwas an, das dich verletzt hat. Die Antwort lautet: „Das stimmt nicht. Du bist doch die, die ständig streitet. Weißt du überhaupt, wie es mir damit geht?“ Nach zehn Minuten entschuldigst du dich, obwohl du etwas klären wolltest.',
      unterlagenTitel: 'Was dahintersteckt',
      unterlagen:
          'Die Psychologin Jennifer Freyd beschrieb diesen Ablauf 1997 und gab ihm einen Namen aus fünf englischen Anfangsbuchstaben: DARVO. Übersetzt heißt das leugnen, angreifen, Opfer und Täter vertauschen. Sie beobachtete das bei Menschen, denen Missbrauch vorgeworfen wurde. Den gleichen Ablauf gibt es auch im Kleinen.',
      titelbild: AktenBild(
        datei: 'lektionen/v-07.webp',
        breite: 718,
        hoehe: 894,
        text:
            'Ingrid Bergman spielte 1944 im Film „Gaslight“ eine Frau, der ihr Mann die eigene Wahrnehmung ausredet.',
        herkunft: 'MGM, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Ingrid_Bergman,_Gaslight_1944.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Woran du es erkennst',
          'Das Gespräch springt vom Geschehen zu deinem Charakter. Aus „Was ist passiert?“ wird „Was stimmt mit dir nicht?“. Am Ende redet niemand mehr über den Anfang. Nicht jeder, der sich verteidigt, macht das mit Absicht, und manchmal ist ein Vorwurf auch falsch. Entscheidend ist, ob ihr zur Sache zurückfindet.',
          quellen: [
            AktenQuelle(
                'Wikipedia, DARVO', 'https://de.wikipedia.org/wiki/DARVO'),
          ],
        ),
        AktenAbschnitt(
          'So schützt du dich',
          'Bleib bei einem Satz und wiederhole ihn: „Ich möchte über gestern Abend reden.“ Schreib auf, was geschehen ist, solange es frisch ist. Erzähl es einem Menschen, der nicht beteiligt ist. Wenn du Angst vor der Antwort hast oder dir jemand droht, hol dir Hilfe. Das Hilfetelefon „Gewalt gegen Frauen“ erreichst du unter 116 016, das Hilfetelefon „Gewalt an Männern“ unter 0800 123 99 00.',
          quellen: [
            AktenQuelle('Hilfetelefon Gewalt gegen Frauen',
                'https://www.hilfetelefon.de/'),
            AktenQuelle('Hilfetelefon Gewalt an Männern',
                'https://www.maennerhilfetelefon.de/'),
          ],
        ),
      ],
      frage:
          'Wann hast du dich zuletzt für etwas entschuldigt, das gar nicht deine Schuld war?',
    ),
    AktenThema(
      id: 'mappe_gehorsam',
      titel: 'Gehorsam',
      zeit: 'Schule, Arbeit, Militär, Verwaltung',
      kurz: 'Wie weit gehen wir, wenn jemand sagt, wir sollen weitermachen?',
      erzaehltTitel: 'So begegnet es dir',
      erzaehlt:
          'Viele sagen: „Ich hätte sofort aufgehört.“ Trotzdem führen Menschen überall auf der Welt Anweisungen aus, die ihnen falsch vorkommen. Sie sagen dann, jemand anderes trage die Verantwortung.',
      unterlagenTitel: 'Was dahintersteckt',
      unterlagen:
          'Stanley Milgram fragte das ab 1961 in einem Versuch in New Haven. Die Teilnehmer sollten einem Mann im Nebenraum immer stärkere Stromstöße geben. Die Stöße waren nicht echt, aber das wussten sie nicht. In der bekanntesten Fassung gingen 26 von 40 bis zum letzten Schalter.',
      titelbild: AktenBild(
        datei: 'lektionen/v-34.webp',
        breite: 500,
        hoehe: 781,
        text:
            'Mit dieser Anzeige suchte Milgram 1961 Teilnehmer: vier Dollar für eine Stunde Zeit.',
        herkunft: 'Olivier Hammam, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Milgram_Experiment_advertising.gif',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Was den Unterschied machte',
          'Als zwei andere „Lehrer“ sich weigerten, machten nur noch 4 von 40 bis zum Ende weiter. Als ein anderer die Schalter drückte und der Teilnehmer nur Fragen vorlas, blieben 37 von 40 dabei. Ein einziger Mensch, der Nein sagt, verändert also viel.',
          quellen: [
            AktenQuelle('Wikipedia, Milgram-Experiment (englisch)',
                'https://en.wikipedia.org/wiki/Milgram_experiment'),
          ],
        ),
        AktenAbschnitt(
          'Was daran kritisiert wird',
          'Milgram belog die Teilnehmer und setzte sie großem Druck aus. Einige zitterten und schwitzten. Manche glaubten wohl nicht, dass die Stöße echt waren. Heute wäre der Versuch so nicht erlaubt.',
          quellen: [
            AktenQuelle('Wikipedia, Milgram-Experiment',
                'https://de.wikipedia.org/wiki/Milgram-Experiment'),
          ],
        ),
        AktenAbschnitt(
          'So schützt du dich',
          'Frag nach, bevor du anfängst: Wer trägt die Verantwortung? Was passiert, wenn ich Nein sage? Leg dir selbst vorher eine Grenze fest. Beim ersten Schritt ist sie leichter zu ziehen als beim zwanzigsten. In der App kannst du den Versuch unter „Versuche zum Mitmachen“ selbst durchspielen.',
        ),
      ],
      frage: 'Bei welcher Anweisung würdest du heute noch einmal nachfragen?',
    ),
    AktenThema(
      id: 'mappe_gruppen',
      titel: 'Gruppen und Anführer',
      zeit: 'Vereine, Szenen, Sekten, Seminare',
      kurz: 'Wie aus einem warmen Willkommen ein enger Kreis wird.',
      erzaehltTitel: 'So begegnet es dir',
      erzaehlt:
          'Am Anfang sind alle ungewöhnlich freundlich. Du fühlst dich gesehen. Nach und nach gibt es eigene Wörter, eigene Regeln und Menschen, die man besser meidet. Wer zweifelt, gilt als schwach. Wer geht, verliert alle Freunde auf einmal.',
      unterlagenTitel: 'Was dahintersteckt',
      unterlagen:
          'Der Psychiater Robert Lifton beschrieb 1961 acht Merkmale solcher Gruppen. Dazu gehören abgeschirmte Kontakte, eine eigene Sprache, ständiges Beichten und eine Lehre, die man nicht anzweifeln darf. Je mehr du verlierst, wenn du gehst, desto mehr Macht hat eine Gruppe über dich.',
      titelbild: AktenBild(
        datei: 'lektionen/v-32.webp',
        breite: 814,
        hoehe: 1216,
        text:
            'Jim Jones, der Gründer des Peoples Temple, bei einer Ehrung im Jahr 1977.',
        herkunft: 'Nancy Wong, CC BY-SA 3.0',
        url: 'https://commons.wikimedia.org/wiki/File:Jim_Jones,_1977.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Ein Versuch dazu',
          '1954 teilten Muzafer und Carolyn Sherif Jungen in einem Ferienlager in zwei Gruppen. Schon bald waren fast alle Freundschaften in der eigenen Gruppe. Sobald es Preise zu gewinnen gab, wuchs die Feindschaft. Ruhe kehrte erst ein, als beide Gruppen etwas nur gemeinsam schaffen konnten.',
          quellen: [
            AktenQuelle('Wikipedia, Realistic conflict theory (englisch)',
                'https://en.wikipedia.org/wiki/Realistic_conflict_theory'),
          ],
        ),
        AktenAbschnitt(
          'So schützt du dich',
          'Stell drei Fragen: Darf ich hier Nein sagen? Darf ich Freunde außerhalb behalten? Könnte ich morgen gehen, ohne bestraft zu werden? Wenn du dreimal Ja sagen kannst, ist das ein gutes Zeichen. Mehr dazu und Beratungsstellen findest du in der Lektion „Enge Gruppen und Gurus“.',
        ),
      ],
      frage: 'In welcher Gruppe könntest du heute offen widersprechen?',
      quellen: [
        AktenQuelle(
            'Wikipedia, Thought Reform and the Psychology of Totalism (englisch)',
            'https://en.wikipedia.org/wiki/Thought_Reform_and_the_Psychology_of_Totalism'),
        AktenQuelle('Wikipedia, Love Bombing',
            'https://de.wikipedia.org/wiki/Love_Bombing'),
      ],
    ),
    AktenThema(
      id: 'mappe_medien',
      titel: 'Welche Nachricht kommt zu dir?',
      zeit: 'Zeitung, Fernsehen, Netzwerke',
      kurz: 'Jemand wählt aus, worüber wir reden.',
      erzaehltTitel: 'So begegnet es dir',
      erzaehlt:
          'Jeden Tag geschieht viel mehr, als in eine Sendung passt. Ein Thema steht wochenlang oben, ein anderes taucht nie auf. Viele fragen sich, wer das entscheidet und wem es nützt. Im Netz wählt zusätzlich ein Programm aus, was du siehst.',
      unterlagenTitel: 'Was dahintersteckt',
      unterlagen:
          'Schon 1963 schrieb Bernard Cohen sinngemäß: Medien bestimmen weniger, was wir denken, aber stark, worüber wir nachdenken. Maxwell McCombs und Donald Shaw verglichen 1968 in der Stadt Chapel Hill, was Medien berichteten und was Wähler wichtig fanden. Beides lag sehr nah beieinander.',
      titelbild: AktenBild(
        datei: 'lektionen/v-25.webp',
        breite: 856,
        hoehe: 1216,
        text:
            'Die Titelseite einer Zeitung zeigt, was an diesem Tag wichtig sein soll. Hier die Straits Times vom 10. August 1965.',
        herkunft: 'The Straits Times, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:ST10August1965.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Wiederholung macht Sätze wahrer',
          '1977 lasen Studenten mehrmals Listen mit wahren und falschen Sätzen. Sätze, die sie schon kannten, hielten sie eher für wahr. Das passiert auch, wenn man es weiß.',
          quellen: [
            AktenQuelle('Wikipedia, Wahrheitseffekt',
                'https://de.wikipedia.org/wiki/Wahrheitseffekt_und_Wahrheitsurteile'),
          ],
        ),
        AktenAbschnitt(
          'Falsches reist schneller',
          'Forscher werteten rund 126.000 Meldungen aus, die zwischen 2006 und 2017 auf Twitter geteilt wurden. Falsche Meldungen kamen weiter und schneller herum als wahre. Sie waren neuer und überraschender.',
          quellen: [
            AktenQuelle('Vosoughi, Roy und Aral, Science 2018 (englisch)',
                'https://doi.org/10.1126/science.aap9559'),
          ],
        ),
        AktenAbschnitt(
          'So schützt du dich',
          'Lies zu einer Sache zwei Quellen, die sich nicht mögen. Frag nicht nur, was gesagt wird, sondern auch, was fehlt. Schau nach, ob eine Meldung von heute ist. Und schalte an einem Tag in der Woche alle Meldungen aus. Du wirst das Wichtige trotzdem erfahren.',
        ),
      ],
      frage: 'Worüber wird gerade nicht gesprochen, obwohl es dir wichtig ist?',
      quellen: [
        AktenQuelle('Wikipedia, Agenda Setting',
            'https://de.wikipedia.org/wiki/Agenda_Setting'),
      ],
    ),
    AktenThema(
      id: 'mappe_rang',
      titel: 'Rangordnung',
      zeit: 'Tiere, Büro, Schulhof',
      kurz: 'Wer oben steht, wer unten, und was das mit uns macht.',
      erzaehltTitel: 'So begegnet es dir',
      erzaehlt:
          'Es heißt oft, Rangkämpfe lägen in unserer Natur. Wer oben sein wolle, müsse sich breit machen und dürfe nie als Erster wegschauen. Im Netz werden daraus Regeln für „Alphas“.',
      unterlagenTitel: 'Was dahintersteckt',
      unterlagen:
          'Das Wort Hackordnung stammt von Thorleif Schjelderup-Ebbe. Er beobachtete um 1920 Hühner und sah, welches Huhn welches hackt. Menschen sind keine Hühner. Bei uns entsteht Ansehen auch dadurch, dass jemand etwas gut kann, hilft oder gerecht ist.',
      titelbild: AktenBild(
        datei: 'lektionen/v-01.webp',
        breite: 871,
        hoehe: 1216,
        text:
            'Ludwig XIV. im Krönungsmantel, gemalt von Hyacinthe Rigaud und seiner Werkstatt. Jeder Zentimeter zeigt Rang.',
        herkunft: 'Hyacinthe Rigaud und Werkstatt, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Hyacinthe_Rigaud_-_Louis_XIV,_roi_de_France_(1638-1715)_-_Google_Art_Project.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Rang und Gesundheit',
          'Michael Marmot untersuchte in London viele tausend Beamte. Männer auf der untersten Stufe starben im gleichen Zeitraum etwa dreimal so oft wie Männer auf der obersten. Ein Teil lag an Rauchen und Armut, aber nicht alles. Wenig selbst bestimmen zu können, belastet den Körper.',
          quellen: [
            AktenQuelle('Wikipedia, Whitehall Study (englisch)',
                'https://en.wikipedia.org/wiki/Whitehall_Study'),
          ],
        ),
        AktenAbschnitt(
          'So schützt du dich',
          'Wenn sich jemand groß macht, musst du nicht größer werden. Sprich langsam, nenn die Sache und lass die Bühne stehen. Achte darauf, wie jemand mit Menschen umgeht, die ihm nichts nützen. Daran erkennst du mehr als an seiner Haltung.',
        ),
      ],
      frage:
          'Wem hörst du zu, weil er etwas kann, und wem nur, weil er laut ist?',
      quellen: [
        AktenQuelle('Wikipedia, Rangordnung',
            'https://de.wikipedia.org/wiki/Rangordnung_(Biologie)'),
      ],
    ),
  ],
);
