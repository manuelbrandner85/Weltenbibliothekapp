// The guided journey to an earlier life. Written for this app, read aloud
// sentence by sentence. No step pushes anybody to see something.

import '../../services/energie/fruehere_leben_reise.dart';
import '../../widgets/wb/wb_ambient.dart';

const _bild = 'energie/fruehere_leben/kopf.webp';

const frueheresLebenReise = Reise(
  id: 'fruehere_leben',
  titel: 'Die lange Treppe',
  kurz: 'Eine ruhige Reise durch einen Garten, eine Treppe hinab und durch '
      'eine Tür in ein anderes Leben. Du entscheidest unterwegs, wohin du '
      'schaust und was du lieber auslässt.',
  bild: _bild,
  bildText: 'Alte Steintreppe, die zu einer Holztür hinabführt',
  klang: WBSound.wald,
  rueckweg: 'heim1',
  schritte: [
    ReiseSchritt(
        'a1',
        'Willkommen. Du musst jetzt nichts leisten. Leg die Hände locker ab. '
            'Wenn du magst, schließ die Augen.',
        pause: 10),
    ReiseSchritt(
        'a2',
        'Atme langsam ein. Und noch langsamer wieder aus. Lass deinen Atem '
            'einfach kommen und gehen, wie er möchte.',
        pause: 18),
    ReiseSchritt(
        'a3',
        'Deine Stirn wird weich. Dein Kiefer löst sich. Die Schultern sinken '
            'nach unten. Mit jedem Ausatmen gibst du ein wenig Gewicht ab.',
        pause: 15),
    ReiseSchritt(
        'a4',
        'Dein Bauch ist weich. Deine Beine sind schwer. Deine Füße sind warm. '
            'Der Boden trägt dich, ganz von selbst.',
        pause: 18),
    ReiseSchritt(
        'a5',
        'Merk dir: Du kannst jederzeit die Augen öffnen. Nichts, was du siehst, '
            'kann dir etwas tun. Du schaust nur zu, so weit oder so nah, wie du '
            'willst.',
        pause: 12),
    ReiseSchritt(
        'b1',
        'Stell dir einen Garten vor. Es ist früher Abend. Die Luft ist mild. '
            'Unter deinen Füßen liegt weiches Gras.',
        pause: 20),
    ReiseSchritt(
        'b2',
        'Sieh dich um. Vielleicht siehst du Bäume. Vielleicht riechst du '
            'Rosen oder feuchte Erde. Vielleicht weißt du nur, dass der Garten '
            'da ist. Das genügt.',
        pause: 20),
    ReiseSchritt(
        'b3',
        'Denk an einen Tag in diesem Leben, an dem du als Kind froh warst. Lass '
            'ihn kurz aufleuchten. Ein Licht, eine Stimme, ein Geruch.',
        pause: 25),
    ReiseSchritt(
        'b4',
        'Lass das Bild freundlich weiterziehen. Am Ende des Gartens beginnt '
            'eine alte Treppe aus Stein. Sie führt nach unten. Zehn Stufen, '
            'breit und sicher, mit einem Geländer.',
        pause: 12),
    ReiseSchritt(
        'c1',
        'Geh die erste Stufe. Zehn. Neun. Mit jeder Stufe wirst du ruhiger. '
            'Acht. Sieben. Der Garten ist noch da, hinter dir.',
        pause: 8),
    ReiseSchritt(
        'c2',
        'Sechs. Fünf. Es wird angenehm still. Vier. Drei. Dein Körper schläft '
            'fast, und du bist wach. Zwei. Eins.',
        pause: 12),
    ReiseSchritt(
        'c3',
        'Du stehst unten in einem hellen Gang. Hier ist es ruhig und sicher. '
            'Vor dir gibt es drei Wege. Welcher zieht dich an?',
        wahl: [
          ReiseWahl('Die schwere Holztür', 'tuer'),
          ReiseWahl('Das Boot auf dem stillen Wasser', 'boot'),
          ReiseWahl('Die Brücke im Nebel', 'bruecke'),
        ]),
    ReiseSchritt(
        'tuer',
        'Du legst die Hand auf die Holztür. Sie ist warm. Dahinter liegt ein '
            'Leben, das dir jetzt etwas zu sagen hat. Drück sie auf und tritt '
            'über die Schwelle.',
        pause: 15,
        weiter: 'd1'),
    ReiseSchritt(
        'boot',
        'Du steigst in das Boot und setzt dich. Es gleitet von allein über das '
            'dunkle Wasser. Am anderen Ufer liegt ein Leben, das dir jetzt etwas '
            'zu sagen hat. Das Boot stößt sanft an Land. Steig aus.',
        pause: 15,
        weiter: 'd1'),
    ReiseSchritt(
        'bruecke',
        'Du gehst über die Brücke. Der Nebel ist weich und hell. In der Mitte '
            'lässt du dein heutiges Alter zurück. Auf der anderen Seite liegt '
            'ein Leben, das dir jetzt etwas zu sagen hat. Der Nebel wird dünner.',
        pause: 15,
        weiter: 'd1'),
    ReiseSchritt(
        'd1',
        'Schau zuerst nach unten, auf deine Füße. Was tragen sie? Leder, Stoff, '
            'Holz? Oder sind sie nackt? Nimm das Erste, was kommt.',
        pause: 25),
    ReiseSchritt(
        'd2',
        'Lass den Blick nach oben wandern. Welche Kleidung trägst du? Wie sind '
            'deine Hände? Jung oder alt, glatt oder rau?',
        pause: 25),
    ReiseSchritt(
        'd3',
        'Bist du eine Frau, ein Mann, ein Kind? Du musst nicht überlegen. Lass '
            'die Antwort einfach auftauchen.',
        pause: 20),
    ReiseSchritt(
        'd4',
        'Jetzt sieh dich um. Ist es Tag oder Nacht? Bist du draußen oder in '
            'einem Raum? Was hörst du?',
        pause: 30),
    ReiseSchritt(
        'd5',
        'Falls gar nichts kommt, ist das völlig in Ordnung. Dann denk dir etwas '
            'aus. Auch was du erfindest, kommt von dir.',
        pause: 20),
    ReiseSchritt(
        'e1',
        'Geh jetzt dorthin, wo du in diesem Leben zu Hause bist. Lass deine '
            'Füße den Weg finden. Wie sieht es dort aus?',
        pause: 30),
    ReiseSchritt(
        'e2',
        'Vielleicht ist jemand da. Schau in die Augen dieses Menschen. Kommt '
            'dir etwas daran bekannt vor?',
        pause: 30),
    ReiseSchritt(
        'e3', 'Wohin möchtest du als Nächstes schauen? Du hast alle Zeit.',
        wahl: [
          ReiseWahl('Auf einen glücklichen Tag', 'glueck'),
          ReiseWahl('Auf meine Arbeit und mein Können', 'arbeit'),
          ReiseWahl('Auf eine Entscheidung', 'entscheidung'),
        ]),
    ReiseSchritt(
        'glueck',
        'Geh zu einem Tag, an dem dieser Mensch von Herzen glücklich war. Wo '
            'bist du? Wer ist bei dir? Spür das Glück in deiner Brust.',
        pause: 35,
        weiter: 'f1'),
    ReiseSchritt(
        'arbeit',
        'Geh zu einem Tag, an dem du tust, was du gut kannst. Was machen deine '
            'Hände? Wem dient es? Spür, wie selbstverständlich es geht.',
        pause: 35,
        weiter: 'f1'),
    ReiseSchritt(
        'entscheidung',
        'Geh zu einem Tag, an dem sich etwas entschieden hat. Zwischen was '
            'musstest du wählen? Schau zu wie bei einem Film. Du musst nichts '
            'ändern.',
        pause: 35,
        weiter: 'f1'),
    ReiseSchritt(
        'f1',
        'Atme ruhig. Lass das Bild stehen, solange es dir guttut. Dann lass es '
            'verblassen.',
        pause: 15),
    ReiseSchritt(
        'f2',
        'Dieses Leben ging einmal zu Ende. Du kannst aus der Ferne auf seinen '
            'letzten Tag blicken. Oder du lässt ihn aus. Beides ist gut.',
        wahl: [
          ReiseWahl('Von oben und in Ruhe hinschauen', 'abschied'),
          ReiseWahl('Den letzten Tag auslassen', 'rueckblick'),
        ]),
    ReiseSchritt(
        'abschied',
        'Du schwebst hoch über dem Ganzen, ruhig und sicher. Unter dir, ganz '
            'klein, liegt der letzte Tag. Es tut nichts mehr weh. Wer ist da? '
            'Was ist diesem Menschen am Ende wichtig?',
        pause: 30,
        weiter: 'rueckblick'),
    ReiseSchritt(
        'rueckblick',
        'Jetzt siehst du dieses Leben von Anfang bis Ende, wie eine Landschaft '
            'von einem Berg aus. Was hat dieser Mensch gelernt?',
        pause: 30),
    ReiseSchritt(
        'g1',
        'Der Mensch von damals sieht dich an, freundlich. Er hat eine '
            'Botschaft für dich. Vielleicht ein Satz, ein Bild, ein Gegenstand. '
            'Nimm an, was kommt.',
        pause: 35),
    ReiseSchritt(
        'g2',
        'Gibt es etwas, das du dort lassen möchtest? Eine alte Angst, eine '
            'Schuld, eine Last, die heute nicht mehr zu dir gehört? Leg sie ab. '
            'Dort ist Platz dafür.',
        pause: 30),
    ReiseSchritt(
        'g3', 'Bedanke dich. Verabschiede dich so, wie es für dich stimmt.',
        pause: 20),
    ReiseSchritt(
        'heim1',
        'Es ist Zeit zurückzugehen. Du drehst dich um und findest sofort den '
            'Weg. Alles, was du gesehen hast, bleibt an seinem Platz. Du nimmst '
            'nur mit, was dir guttut.',
        pause: 12),
    ReiseSchritt(
        'heim2',
        'Du stehst wieder an der Treppe. Eins. Zwei. Drei. Die Luft wird '
            'frischer. Vier. Fünf. Du spürst deinen Körper. Sechs. Sieben. '
            'Deine Hände werden wach.',
        pause: 8),
    ReiseSchritt(
        'heim3',
        'Acht. Neun. Du bist im Garten, in diesem Leben, an diesem Tag. Zehn. '
            'Du weißt deinen Namen. Du weißt, wo du liegst oder sitzt.',
        pause: 10),
    ReiseSchritt(
        'heim4',
        'Bewege die Finger. Bewege die Zehen. Atme tief ein und strecke dich. '
            'Öffne die Augen, wenn du so weit bist. Willkommen zurück.',
        pause: 6,
        ende: true),
  ],
);
